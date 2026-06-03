param(
  [string]$VaultRoot = "\\100.100.4.60\CAK3D_Creations",
  [string]$Date = (Get-Date -Format "yyyy-MM-dd")
)

$wikiRoot = Join-Path $VaultRoot "LLM Wiki\wiki"
$dataRoot = Join-Path $VaultRoot "LLM Wiki\data"
$auditRoot = Join-Path $dataRoot "audit"
$reportPath = Join-Path $auditRoot "wiki-lint-$Date.md"

$scanRoots = @(
  (Join-Path $VaultRoot "LLM Wiki\wiki"),
  (Join-Path $VaultRoot "LLM Wiki\data"),
  (Join-Path $VaultRoot "AI"),
  (Join-Path $VaultRoot "Automation"),
  (Join-Path $VaultRoot "Development"),
  (Join-Path $VaultRoot "Knowledge"),
  (Join-Path $VaultRoot "Sales"),
  (Join-Path $VaultRoot "Terminal"),
  (Join-Path $VaultRoot "Websites")
)

function Get-RelativePath {
  param([string]$Path)

  if ($Path.StartsWith($VaultRoot)) {
    return $Path.Substring($VaultRoot.Length).TrimStart("\")
  }

  return $Path
}

function Normalize-Name {
  param([string]$Name)

  return ($Name.ToLowerInvariant() -replace '[^a-z0-9]+', '-').Trim('-')
}

function Read-Page {
  param([System.IO.FileInfo]$File)

  $text = Get-Content -LiteralPath $File.FullName -Raw
  $frontmatter = $null
  $hasFrontmatter = $false
  $status = $null
  $type = $null
  $graphGroup = $null
  $tags = @()
  $sources = @()

  if ($text -match '(?s)^---\r?\n(.*?)\r?\n---') {
    $hasFrontmatter = $true
    $frontmatter = $Matches[1]
    foreach ($line in ($frontmatter -split "\r?\n")) {
      if ($line -match '^\s*status:\s*(.+?)\s*$') { $status = $Matches[1].Trim() }
      if ($line -match '^\s*type:\s*(.+?)\s*$') { $type = $Matches[1].Trim() }
      if ($line -match '^\s*graph_group:\s*(.+?)\s*$') { $graphGroup = $Matches[1].Trim() }
      if ($line -match '^\s*-\s+(.+?)\s*$') {
        $value = $Matches[1].Trim()
        if ($frontmatter -match '(?m)^tags:\s*(\r?\n\s*-\s+.+)+') { $tags += $value }
        if ($frontmatter -match '(?m)^sources:\s*(\r?\n\s*-\s+.+)+') { $sources += $value }
      }
    }
  }

  $title = [System.IO.Path]::GetFileNameWithoutExtension($File.Name)
  if ($text -match '(?m)^#\s+(.+?)\s*$') {
    $title = $Matches[1].Trim()
  }

  $links = @()
  foreach ($match in [regex]::Matches($text, '\[\[([^\]]+)\]\]')) {
    $target = $match.Groups[1].Value
    $target = ($target -split '\|')[0]
    $target = ($target -split '#')[0]
    $target = $target.Trim()
    if ($target) { $links += $target }
  }

  return [pscustomobject]@{
    File = $File
    RelativePath = Get-RelativePath -Path $File.FullName
    Title = $title
    NormalizedTitle = Normalize-Name -Name $title
    Stem = [System.IO.Path]::GetFileNameWithoutExtension($File.Name)
    NormalizedStem = Normalize-Name -Name ([System.IO.Path]::GetFileNameWithoutExtension($File.Name))
    Text = $text
    HasFrontmatter = $hasFrontmatter
    Status = $status
    Type = $type
    GraphGroup = $graphGroup
    Tags = $tags
    Sources = $sources
    Links = $links
  }
}

New-Item -ItemType Directory -Force -Path $auditRoot | Out-Null

$files = foreach ($root in $scanRoots) {
  if (Test-Path -LiteralPath $root) {
    Get-ChildItem -LiteralPath $root -Recurse -File -Filter "*.md" |
      Where-Object { $_.FullName -notmatch '\\LLM Wiki\\raw\\' }
  }
}

$pages = $files | Sort-Object FullName | ForEach-Object { Read-Page -File $_ }

$pageByStem = @{}
$pageByNormalizedStem = @{}
foreach ($page in $pages) {
  if (-not $pageByStem.ContainsKey($page.Stem.ToLowerInvariant())) {
    $pageByStem[$page.Stem.ToLowerInvariant()] = @()
  }
  $pageByStem[$page.Stem.ToLowerInvariant()] += $page

  if (-not $pageByNormalizedStem.ContainsKey($page.NormalizedStem)) {
    $pageByNormalizedStem[$page.NormalizedStem] = @()
  }
  $pageByNormalizedStem[$page.NormalizedStem] += $page
}

$missingFrontmatter = $pages | Where-Object { -not $_.HasFrontmatter }
$missingRequired = $pages | Where-Object {
  $_.HasFrontmatter -and (-not $_.Status -or -not $_.Type)
}

$duplicateTitles = $pages |
  Group-Object NormalizedTitle |
  Where-Object { $_.Count -gt 1 } |
  Sort-Object Count -Descending

$duplicateStems = $pages |
  Group-Object NormalizedStem |
  Where-Object { $_.Count -gt 1 } |
  Sort-Object Count -Descending

$brokenLinks = New-Object System.Collections.Generic.List[object]
$inbound = @{}
foreach ($page in $pages) { $inbound[$page.RelativePath] = 0 }

foreach ($page in $pages) {
  foreach ($link in ($page.Links | Sort-Object -Unique)) {
    $resolved = $false
    $linkStem = [System.IO.Path]::GetFileNameWithoutExtension($link)
    $linkStemLower = $linkStem.ToLowerInvariant()
    $linkNorm = Normalize-Name -Name $linkStem

    if ($pageByStem.ContainsKey($linkStemLower)) {
      foreach ($target in $pageByStem[$linkStemLower]) {
        $inbound[$target.RelativePath]++
      }
      $resolved = $true
    } elseif ($pageByNormalizedStem.ContainsKey($linkNorm)) {
      foreach ($target in $pageByNormalizedStem[$linkNorm]) {
        $inbound[$target.RelativePath]++
      }
      $resolved = $true
    } else {
      $candidate = Join-Path $VaultRoot "$link.md"
      if (Test-Path -LiteralPath $candidate) { $resolved = $true }
    }

    if (-not $resolved) {
      $brokenLinks.Add([pscustomobject]@{
        Page = $page.RelativePath
        Link = $link
      })
    }
  }
}

$orphanPages = $pages | Where-Object {
  $inbound[$_.RelativePath] -eq 0 -and
  $_.RelativePath -notmatch 'LLM Wiki\\wiki\\(index|log)\.md$' -and
  $_.RelativePath -notmatch '\\mocs\\' -and
  $_.RelativePath -notmatch 'Terminal\\Terminal\.md$'
}

$verificationWarnings = $pages | Where-Object {
  ($_.Status -match 'needs-verification|draft|stale|historical') -or
  ($_.Text -match 'needs verification|needs-verification|verify current|verification queue|not yet verified')
}

$sourceWarnings = $pages | Where-Object {
  $_.HasFrontmatter -and
  $_.RelativePath -match '^LLM Wiki\\wiki\\' -and
  $_.RelativePath -notmatch '\\mocs\\' -and
  $_.Sources.Count -eq 0 -and
  $_.Text -notmatch '\*\*Sources\*\*:\s+None'
}

$archiveCandidates = @()
foreach ($group in $duplicateTitles) {
  $archiveCandidates += $group.Group
}
foreach ($page in $pages) {
  if ($page.Status -match 'historical|archived|obsolete|duplicate') {
    $archiveCandidates += $page
  }
}
$archiveCandidates = $archiveCandidates | Sort-Object RelativePath -Unique

$routingCandidates = $pages | Where-Object {
  (
    $_.GraphGroup -eq 'uncategorized' -or
    $_.Tags -contains 'needs-routing' -or
    $_.Type -eq 'note'
  ) -and
  $_.Type -notmatch '^(index|log|moc|routing-queue|source-summary|lint-report|audit-workflow|taxonomy)$'
}

$graphGroupCounts = $pages |
  Group-Object GraphGroup |
  Sort-Object Count -Descending

$routingQueuePath = Join-Path $dataRoot "organization\unused-categories-and-routing-queue.md"

$lines = New-Object System.Collections.Generic.List[string]
$lines.Add("---")
$lines.Add("type: lint-report")
$lines.Add("status: current")
$lines.Add("tags:")
$lines.Add("  - audit")
$lines.Add("  - lint")
$lines.Add("  - llm-wiki")
$lines.Add("  - color/orange")
$lines.Add("aliases:")
$lines.Add("  - Wiki Lint $Date")
$lines.Add("created: $Date")
$lines.Add("last_updated: $Date")
$lines.Add("sources: []")
$lines.Add("source_count: 0")
$lines.Add("confidence: high")
$lines.Add("graph_group: audit")
$lines.Add("---")
$lines.Add("")
$lines.Add("# Wiki Lint $Date")
$lines.Add("")
$lines.Add("**Summary**: Automated audit report for managed vault pages, links, duplicates, and archive candidates.")
$lines.Add("")
$lines.Add("**Sources**: None.")
$lines.Add("")
$lines.Add("**Last updated**: $Date")
$lines.Add("")
$lines.Add("---")
$lines.Add("")
$lines.Add("## Counts")
$lines.Add("")
$lines.Add("- Pages scanned: $($pages.Count)")
$lines.Add("- Missing frontmatter: $($missingFrontmatter.Count)")
$lines.Add("- Missing required frontmatter fields: $($missingRequired.Count)")
$lines.Add("- Broken wiki-links: $($brokenLinks.Count)")
$lines.Add("- Duplicate title groups: $($duplicateTitles.Count)")
$lines.Add("- Duplicate filename-stem groups: $($duplicateStems.Count)")
$lines.Add("- Orphan candidates: $($orphanPages.Count)")
$lines.Add("- Verification/current-state warnings: $($verificationWarnings.Count)")
$lines.Add("- Source warnings: $($sourceWarnings.Count)")
$lines.Add("- Archive candidates: $($archiveCandidates.Count)")
$lines.Add("- Routing candidates: $($routingCandidates.Count)")
$lines.Add("")

function Add-Section {
  param(
    [string]$Title,
    [object[]]$Items,
    [scriptblock]$FormatItem,
    [int]$Limit = 60
  )

  $lines.Add("## $Title")
  $lines.Add("")
  if (-not $Items -or $Items.Count -eq 0) {
    $lines.Add("- No findings.")
    $lines.Add("")
    return
  }

  foreach ($item in ($Items | Select-Object -First $Limit)) {
    $lines.Add((& $FormatItem $item))
  }
  if ($Items.Count -gt $Limit) {
    $lines.Add("- Additional findings omitted from this report: $($Items.Count - $Limit)")
  }
  $lines.Add("")
}

Add-Section -Title "Missing Frontmatter" -Items $missingFrontmatter -FormatItem {
  param($item) "- $($item.RelativePath)"
}

Add-Section -Title "Missing Required Frontmatter Fields" -Items $missingRequired -FormatItem {
  param($item) "- $($item.RelativePath) - status/type missing or blank"
}

Add-Section -Title "Broken Wiki-Links" -Items $brokenLinks -FormatItem {
  param($item) "- $($item.Page) links to unresolved [[$($item.Link)]]"
}

Add-Section -Title "Duplicate Titles" -Items $duplicateTitles -FormatItem {
  param($item) "- $($item.Name) appears in: $((($item.Group | ForEach-Object { $_.RelativePath }) -join '; '))"
}

Add-Section -Title "Duplicate Filename Stems" -Items $duplicateStems -FormatItem {
  param($item) "- $($item.Name) appears in: $((($item.Group | ForEach-Object { $_.RelativePath }) -join '; '))"
}

Add-Section -Title "Orphan Candidates" -Items $orphanPages -FormatItem {
  param($item) "- $($item.RelativePath)"
}

Add-Section -Title "Verification And Current-State Warnings" -Items $verificationWarnings -FormatItem {
  param($item) "- $($item.RelativePath) - status: $($item.Status)"
}

Add-Section -Title "Source Warnings" -Items $sourceWarnings -FormatItem {
  param($item) "- $($item.RelativePath) - managed wiki page has no frontmatter sources"
}

Add-Section -Title "Archive Candidates" -Items $archiveCandidates -FormatItem {
  param($item) "- $($item.RelativePath) - review before moving to archive or marking historical"
}

Add-Section -Title "Routing Candidates" -Items $routingCandidates -FormatItem {
  param($item) "- $($item.RelativePath) - type: $($item.Type); graph group: $($item.GraphGroup)"
}

Add-Section -Title "Graph Group Counts" -Items $graphGroupCounts -FormatItem {
  param($item) "- $($item.Name): $($item.Count)"
}

$lines.Add("## Suggested Next Actions")
$lines.Add("")
$lines.Add("1. Fix broken wiki-links first because they weaken graph navigation.")
$lines.Add("2. Resolve duplicate title/stem groups by linking duplicates, merging, or marking older pages historical.")
$lines.Add("3. Connect orphan candidates to the nearest MOC hub.")
$lines.Add("4. Review needs-verification pages before treating them as current operational truth.")
$lines.Add("5. Re-run this script after fixes.")

Set-Content -LiteralPath $reportPath -Value $lines -Encoding UTF8

if (Test-Path -LiteralPath $routingQueuePath) {
  $queue = New-Object System.Collections.Generic.List[string]
  $queue.Add("---")
  $queue.Add("type: routing-queue")
  $queue.Add("status: current")
  $queue.Add("tags:")
  $queue.Add("  - organization")
  $queue.Add("  - audit")
  $queue.Add("  - needs-routing")
  $queue.Add("  - color/audit-mid")
  $queue.Add("aliases:")
  $queue.Add("  - Unused Categories And Routing Queue")
  $queue.Add("created: 2026-06-02")
  $queue.Add("last_updated: $Date")
  $queue.Add("sources:")
  $queue.Add("  - LLM Wiki/data/audit/wiki-lint-$Date.md")
  $queue.Add("source_count: 1")
  $queue.Add("confidence: medium")
  $queue.Add("graph_group: organization")
  $queue.Add("---")
  $queue.Add("")
  $queue.Add("# Unused Categories And Routing Queue")
  $queue.Add("")
  $queue.Add("**Summary**: Holding note for folders, tags, categories, and pages that do not yet have a clear home.")
  $queue.Add("")
  $queue.Add("**Sources**: [[Wiki Lint $Date]]")
  $queue.Add("")
  $queue.Add("**Last updated**: $Date")
  $queue.Add("")
  $queue.Add("---")
  $queue.Add("")
  $queue.Add("## Current Known Root Categories")
  $queue.Add("")
  $queue.Add("- [[AI]]")
  $queue.Add("- [[Automation]]")
  $queue.Add("- [[Development]]")
  $queue.Add("- [[Knowledge]]")
  $queue.Add("- [[LLM Wiki]]")
  $queue.Add("- [[Sales]]")
  $queue.Add("- [[Terminal]]")
  $queue.Add("- [[Websites]]")
  $queue.Add("")
  $queue.Add("## Needs Routing")
  $queue.Add("")
  if ($routingCandidates.Count -eq 0) {
    $queue.Add("- No routing candidates found in the latest audit.")
  } else {
    foreach ($item in ($routingCandidates | Select-Object -First 80)) {
      $queue.Add("- $($item.RelativePath) - type: $($item.Type); graph group: $($item.GraphGroup)")
    }
    if ($routingCandidates.Count -gt 80) {
      $queue.Add("- Additional routing candidates omitted: $($routingCandidates.Count - 80)")
    }
  }
  $queue.Add("")
  $queue.Add("## Related Pages")
  $queue.Add("")
  $queue.Add("- [[Category Taxonomy]]")
  $queue.Add("- [[Wiki Lint Workflow]]")
  $queue.Add("- [[Fact Check Workflow]]")
  Set-Content -LiteralPath $routingQueuePath -Value $queue -Encoding UTF8
}

Write-Output $reportPath
