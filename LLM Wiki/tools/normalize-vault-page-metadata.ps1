param(
  [string]$VaultRoot = "\\100.100.4.60\CAK3D_Creations",
  [string]$Date = (Get-Date -Format "yyyy-MM-dd")
)

$targets = @(
  "AI",
  "Automation",
  "Development",
  "Knowledge",
  "Sales",
  "Terminal",
  "Websites",
  "LLM Wiki\wiki",
  "LLM Wiki\data"
)

$categoryRules = @(
  @{ Pattern = '^Knowledge\\AI\\Hermes Agent\\Agents\\'; Type = 'agent-profile'; Group = 'ai'; Tags = @('ai','hermes','agent','color/ai-mid') },
  @{ Pattern = '^Knowledge\\AI\\Hermes Agent\\Chronic Management\\Backups\\'; Type = 'archive'; Group = 'archive'; Tags = @('archive','backup','hermes','color/archive-light') },
  @{ Pattern = '^Knowledge\\AI\\Hermes Agent\\Chronic Management\\'; Type = 'chronic-maintenance'; Group = 'ai'; Tags = @('ai','hermes','chronic','maintenance','color/ai-dark') },
  @{ Pattern = '^Knowledge\\AI\\Hermes Agent\\Conversation Timeline\\Sessions\\'; Type = 'ai-conversation'; Group = 'ai-conversations'; Tags = @('ai','hermes','ai-conversation','calendar','color/ai-light') },
  @{ Pattern = '^Knowledge\\AI\\Hermes Agent\\Conversation Timeline\\'; Type = 'timeline'; Group = 'calendar'; Tags = @('ai','hermes','timeline','calendar','color/calendar-mid') },
  @{ Pattern = '^Knowledge\\AI\\Hermes Agent\\Infrastructure\\'; Type = 'infrastructure'; Group = 'infrastructure'; Tags = @('infrastructure','device','network','color/networks-mid') },
  @{ Pattern = '^Knowledge\\AI\\Hermes Agent\\Memory Dumps\\'; Type = 'memory-dump'; Group = 'ai-memory'; Tags = @('ai','hermes','memory-dump','color/ai-light') },
  @{ Pattern = '^Knowledge\\AI\\Hermes Agent\\Memory Imports\\'; Type = 'memory-import'; Group = 'ai-memory'; Tags = @('ai','memory-import','color/ai-light') },
  @{ Pattern = '^Knowledge\\AI\\Hermes Agent\\'; Type = 'ai-system'; Group = 'ai'; Tags = @('ai','hermes','color/ai-mid') },
  @{ Pattern = '^Knowledge\\AI\\'; Type = 'ai-reference'; Group = 'ai'; Tags = @('ai','knowledge','color/ai-mid') },
  @{ Pattern = '^Knowledge\\Devices\\'; Type = 'device-reference'; Group = 'devices'; Tags = @('device','current-reference','color/devices-mid') },
  @{ Pattern = '^Knowledge\\VMs\\'; Type = 'vm-reference'; Group = 'vms'; Tags = @('vm','current-reference','color/vms-mid') },
  @{ Pattern = '^Knowledge\\Networks\\'; Type = 'network-reference'; Group = 'networks'; Tags = @('network','current-reference','color/networks-mid') },
  @{ Pattern = '^Knowledge\\Terminal\\'; Type = 'terminal-reference'; Group = 'terminal'; Tags = @('terminal','ssh','color/terminal-mid') },
  @{ Pattern = '^Knowledge\\_Archive\\'; Type = 'archive'; Group = 'archive'; Tags = @('archive','historical','color/archive-mid') },
  @{ Pattern = '^Terminal\\Profiles\\'; Type = 'terminal-profile'; Group = 'terminal'; Tags = @('terminal','ssh','color/terminal-mid') },
  @{ Pattern = '^Terminal\\Commands\\'; Type = 'command-reference'; Group = 'terminal'; Tags = @('terminal','command','color/terminal-light') },
  @{ Pattern = '^Terminal\\'; Type = 'terminal-hub'; Group = 'terminal'; Tags = @('terminal','moc','color/terminal-dark') },
  @{ Pattern = '^AI\\Agents\\'; Type = 'agent-profile'; Group = 'ai'; Tags = @('ai','agent','color/ai-mid') },
  @{ Pattern = '^AI\\'; Type = 'ai-hub'; Group = 'ai'; Tags = @('ai','moc','color/ai-dark') },
  @{ Pattern = '^Automation\\'; Type = 'automation-hub'; Group = 'automation'; Tags = @('automation','color/automation-mid') },
  @{ Pattern = '^Development\\'; Type = 'development'; Group = 'development'; Tags = @('development','project','color/development-mid') },
  @{ Pattern = '^Websites\\'; Type = 'website'; Group = 'websites'; Tags = @('website','websites','color/websites-mid') },
  @{ Pattern = '^Sales\\'; Type = 'sales'; Group = 'sales'; Tags = @('sales','color/sales-mid') },
  @{ Pattern = '^LLM Wiki\\wiki\\ai-memory\\'; Type = 'source-summary'; Group = 'ai-memory'; Tags = @('ai','ai-memory','color/ai-dark') },
  @{ Pattern = '^LLM Wiki\\wiki\\agents\\'; Type = 'agent-profile'; Group = 'ai'; Tags = @('ai','agent','color/ai-mid') },
  @{ Pattern = '^LLM Wiki\\wiki\\calendar\\'; Type = 'calendar-hub'; Group = 'calendar'; Tags = @('calendar','color/calendar-mid') },
  @{ Pattern = '^LLM Wiki\\wiki\\devices\\'; Type = 'device'; Group = 'devices'; Tags = @('device','color/devices-mid') },
  @{ Pattern = '^LLM Wiki\\wiki\\mocs\\'; Type = 'moc'; Group = 'moc'; Tags = @('moc','color/moc-dark') },
  @{ Pattern = '^LLM Wiki\\wiki\\networks\\'; Type = 'network'; Group = 'networks'; Tags = @('network','color/networks-mid') },
  @{ Pattern = '^LLM Wiki\\wiki\\projects\\'; Type = 'project'; Group = 'projects'; Tags = @('project','color/projects-mid') },
  @{ Pattern = '^LLM Wiki\\wiki\\terminal-profiles\\'; Type = 'terminal-profile'; Group = 'terminal'; Tags = @('terminal','ssh','color/terminal-mid') },
  @{ Pattern = '^LLM Wiki\\wiki\\vms\\'; Type = 'vm'; Group = 'vms'; Tags = @('vm','color/vms-mid') },
  @{ Pattern = '^LLM Wiki\\data\\audit\\'; Type = 'audit'; Group = 'audit'; Tags = @('audit','lint','color/audit-mid') },
  @{ Pattern = '^LLM Wiki\\data\\automation\\'; Type = 'automation'; Group = 'automation'; Tags = @('automation','color/automation-mid') },
  @{ Pattern = '^LLM Wiki\\data\\'; Type = 'data'; Group = 'data'; Tags = @('data','llm-wiki','color/data-mid') }
)

function Get-RelativePath {
  param([string]$Path)
  if ($Path.StartsWith($VaultRoot)) {
    return $Path.Substring($VaultRoot.Length).TrimStart("\")
  }
  return $Path
}

function Get-Rule {
  param([string]$RelativePath)
  foreach ($rule in $categoryRules) {
    if ($RelativePath -match $rule.Pattern) { return $rule }
  }
  return @{ Type = 'note'; Group = 'uncategorized'; Tags = @('needs-routing','color/uncategorized') }
}

function Get-Title {
  param([string]$Text, [string]$Path)
  if ($Text -match '(?m)^#\s+(.+?)\s*$') { return $Matches[1].Trim() }
  return [System.IO.Path]::GetFileNameWithoutExtension($Path)
}

function Format-Frontmatter {
  param($Rule, [string]$Title, [string]$Date)

  $lines = New-Object System.Collections.Generic.List[string]
  $lines.Add("---")
  $lines.Add("type: $($Rule.Type)")
  $lines.Add("status: current")
  $lines.Add("tags:")
  foreach ($tag in $Rule.Tags) { $lines.Add("  - $tag") }
  $lines.Add("aliases:")
  $lines.Add("  - $Title")
  $lines.Add("created: $Date")
  $lines.Add("last_updated: $Date")
  $lines.Add("sources: []")
  $lines.Add("source_count: 0")
  $lines.Add("confidence: medium")
  $lines.Add("graph_group: $($Rule.Group)")
  $lines.Add("---")
  $lines.Add("")
  return ($lines -join [Environment]::NewLine)
}

function Add-MissingTags {
  param([string]$Text, [string[]]$Tags)

  if ($Text -notmatch '(?s)^---\r?\n(.*?)\r?\n---') { return $Text }
  $fm = $Matches[1]
  $newFm = $fm
  $changed = $false

  if ($newFm -notmatch '(?m)^tags:\s*$') {
    $newFm = $newFm + [Environment]::NewLine + "tags:"
    $changed = $true
  }

  foreach ($tag in $Tags) {
    if ($newFm -notmatch "(?m)^\s*-\s*$([regex]::Escape($tag))\s*$") {
      $newFm = $newFm -replace '(?m)^tags:\s*$', ("tags:" + [Environment]::NewLine + "  - $tag")
      $changed = $true
    }
  }

  if (-not $changed) { return $Text }
  return $Text -replace '(?s)^---\r?\n(.*?)\r?\n---', ("---" + [Environment]::NewLine + $newFm + [Environment]::NewLine + "---")
}

function Ensure-FrontmatterFields {
  param([string]$Text, $Rule, [string]$Date)

  if ($Text -notmatch '(?s)^---\r?\n(.*?)\r?\n---') { return $Text }

  $fm = $Matches[1]
  $newFm = $fm
  $changed = $false

  if ($newFm -notmatch '(?m)^type:\s*\S+') {
    $newFm = "type: $($Rule.Type)" + [Environment]::NewLine + $newFm
    $changed = $true
  }

  if ($newFm -notmatch '(?m)^status:\s*\S+') {
    $newFm = $newFm -replace '(?m)^type:\s*(.+?)\s*$', ("type: `$1" + [Environment]::NewLine + "status: current")
    if ($newFm -notmatch '(?m)^status:\s*\S+') {
      $newFm = "status: current" + [Environment]::NewLine + $newFm
    }
    $changed = $true
  }

  if ($newFm -notmatch '(?m)^last_updated:\s*\S+') {
    $newFm = $newFm + [Environment]::NewLine + "last_updated: $Date"
    $changed = $true
  }

  if ($newFm -notmatch '(?m)^graph_group:\s*\S+') {
    $newFm = $newFm + [Environment]::NewLine + "graph_group: $($Rule.Group)"
    $changed = $true
  }

  if (-not $changed) { return $Text }
  return $Text -replace '(?s)^---\r?\n(.*?)\r?\n---', ("---" + [Environment]::NewLine + $newFm + [Environment]::NewLine + "---")
}

$changedFiles = New-Object System.Collections.Generic.List[object]

foreach ($target in $targets) {
  $root = Join-Path $VaultRoot $target
  if (-not (Test-Path -LiteralPath $root)) { continue }

  Get-ChildItem -LiteralPath $root -Recurse -File -Filter "*.md" |
    Where-Object {
      $_.FullName -notmatch '\\LLM Wiki\\raw\\' -and
      $_.FullName -notmatch '\\LLM Wiki\\data\\migration\\knowledge-raw-copy-manifest\.csv$'
    } |
    ForEach-Object {
      $file = $_
      $relative = Get-RelativePath -Path $file.FullName
      $rule = Get-Rule -RelativePath $relative
      $text = Get-Content -LiteralPath $file.FullName -Raw
      $title = Get-Title -Text $text -Path $file.FullName
      $newText = $text
      $mode = $null

      if ($text -notmatch '(?s)^---\r?\n.*?\r?\n---') {
        $newText = (Format-Frontmatter -Rule $rule -Title $title -Date $Date) + $text
        $mode = "added-frontmatter"
      } else {
        $tagged = Add-MissingTags -Text $text -Tags $rule.Tags
        $fielded = Ensure-FrontmatterFields -Text $tagged -Rule $rule -Date $Date
        if ($fielded -ne $text) {
          $newText = $fielded
          $mode = "added-tags"
        }
      }

      if ($mode) {
        Set-Content -LiteralPath $file.FullName -Value $newText -Encoding UTF8
        $changedFiles.Add([pscustomobject]@{
          path = $relative
          mode = $mode
          graph_group = $rule.Group
          type = $rule.Type
        })
      }
    }
}

$outDir = Join-Path $VaultRoot "LLM Wiki\data\organization"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null
$manifest = Join-Path $outDir "metadata-normalization-$Date.csv"
$changedFiles | Export-Csv -LiteralPath $manifest -NoTypeInformation -Encoding UTF8

[pscustomobject]@{
  changed = $changedFiles.Count
  manifest = $manifest
} | ConvertTo-Json
