param(
  [string]$VaultRoot = "\\100.100.4.60\CAK3D_Creations",
  [string]$ZipPath = "C:\Users\CAK3D\Downloads\d7ad1c05-cb3d-4ba5-8c7c-e00e808bd37c.zip",
  [string]$Date = (Get-Date -Format "yyyy-MM-dd")
)

$rawRoot = Join-Path $VaultRoot "LLM Wiki\raw"
$grokInbox = Join-Path $rawRoot "ai-memory-imports\Grok\Inbox"
$conversationRoot = Join-Path $rawRoot "ai-conversations"
$dataImportRoot = Join-Path $VaultRoot "LLM Wiki\data\imports"
$wikiMemoryRoot = Join-Path $VaultRoot "LLM Wiki\wiki\ai-memory"

function Convert-ToSlug {
  param([string]$Text)

  $slug = $Text.ToLowerInvariant()
  $slug = $slug -replace '&', ' and '
  $slug = $slug -replace '[^a-z0-9]+', '-'
  $slug = $slug.Trim('-')
  if (-not $slug) { $slug = "untitled-grok-conversation" }
  if ($slug.Length -gt 80) { $slug = $slug.Substring(0, 80).Trim('-') }
  return $slug
}

function Get-MonthName {
  param([DateTime]$DateTime)
  return $DateTime.ToString("MMMM").ToLowerInvariant()
}

function Get-WeekdayName {
  param([DateTime]$DateTime)
  return $DateTime.ToString("dddd").ToLowerInvariant()
}

function Get-ResponseTime {
  param($Response)

  if ($Response.response.create_time -and $Response.response.create_time.'$date' -and $Response.response.create_time.'$date'.'$numberLong') {
    $ms = [Int64]$Response.response.create_time.'$date'.'$numberLong'
    return [DateTimeOffset]::FromUnixTimeMilliseconds($ms).UtcDateTime
  }

  return $null
}

function Get-RelativePath {
  param([string]$Path, [string]$Base)
  if ($Path.StartsWith($Base)) { return $Path.Substring($Base.Length).TrimStart("\") }
  return $Path
}

if (-not (Test-Path -LiteralPath $ZipPath)) {
  throw "ZIP not found: $ZipPath"
}

New-Item -ItemType Directory -Force -Path $grokInbox | Out-Null
New-Item -ItemType Directory -Force -Path $conversationRoot | Out-Null
New-Item -ItemType Directory -Force -Path $dataImportRoot | Out-Null
New-Item -ItemType Directory -Force -Path $wikiMemoryRoot | Out-Null

$zipFile = Get-Item -LiteralPath $ZipPath
$zipId = [System.IO.Path]::GetFileNameWithoutExtension($zipFile.Name)
$storedZip = Join-Path $grokInbox "grok-export-$Date-$zipId.zip"
if (-not (Test-Path -LiteralPath $storedZip)) {
  Copy-Item -LiteralPath $ZipPath -Destination $storedZip
}

Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = [System.IO.Compression.ZipFile]::OpenRead($ZipPath)
try {
  $backendEntry = $archive.Entries |
    Where-Object { $_.FullName -like "*prod-grok-backend.json" } |
    Select-Object -First 1

  if (-not $backendEntry) {
    throw "Could not find prod-grok-backend.json inside $ZipPath"
  }

  $reader = New-Object System.IO.StreamReader($backendEntry.Open())
  $json = $reader.ReadToEnd()
  $reader.Close()
  $data = $json | ConvertFrom-Json
} finally {
  $archive.Dispose()
}

$manifestRows = New-Object System.Collections.Generic.List[object]
$created = 0
$skipped = 0

foreach ($item in $data.conversations) {
  $conversation = $item.conversation
  $responses = @($item.responses)
  $id = [string]$conversation.id
  $shortId = $id.Substring(0, [Math]::Min(8, $id.Length))
  $title = [string]$conversation.title
  if (-not $title) { $title = "Untitled Grok Conversation" }

  $createdAt = [DateTime]::Parse($conversation.create_time).ToUniversalTime()
  $year = $createdAt.ToString("yyyy")
  $month = Get-MonthName -DateTime $createdAt
  $weekday = Get-WeekdayName -DateTime $createdAt
  $stamp = $createdAt.ToString("yyMMdd-HHmm")
  $slug = Convert-ToSlug -Text $title

  $targetDir = Join-Path $conversationRoot "$year\$month\$weekday\grok"
  New-Item -ItemType Directory -Force -Path $targetDir | Out-Null
  $targetPath = Join-Path $targetDir "$stamp-grok-$slug-$shortId.md"

  if (Test-Path -LiteralPath $targetPath) {
    $skipped++
  } else {
    $lines = New-Object System.Collections.Generic.List[string]
    $lines.Add("---")
    $lines.Add("type: ai-conversation-raw")
    $lines.Add("status: raw-converted")
    $lines.Add("tags:")
    $lines.Add("  - ai")
    $lines.Add("  - grok")
    $lines.Add("  - ai-conversation")
    $lines.Add("  - color/ai-mid")
    $lines.Add("aliases:")
    $lines.Add("  - $title")
    $lines.Add("created: $($createdAt.ToString('yyyy-MM-dd'))")
    $lines.Add("last_updated: $Date")
    $lines.Add("sources:")
    $lines.Add("  - LLM Wiki/raw/ai-memory-imports/Grok/Inbox/$(Split-Path -Leaf $storedZip)")
    $lines.Add("source_count: 1")
    $lines.Add("confidence: high")
    $lines.Add("graph_group: ai-conversations")
    $lines.Add("conversation_id: $id")
    $lines.Add("agent: grok")
    $lines.Add("---")
    $lines.Add("")
    $lines.Add("# $title")
    $lines.Add("")
    $lines.Add("**Summary**: Raw converted Grok conversation exported from the user's Grok data archive.")
    $lines.Add("")
    $lines.Add("**Sources**: LLM Wiki/raw/ai-memory-imports/Grok/Inbox/$(Split-Path -Leaf $storedZip)")
    $lines.Add("")
    $lines.Add("**Last updated**: $Date")
    $lines.Add("")
    $lines.Add("---")
    $lines.Add("")
    $lines.Add("## Metadata")
    $lines.Add("")
    $lines.Add("- Conversation ID: $id")
    $lines.Add("- Created: $($conversation.create_time)")
    $lines.Add("- Modified: $($conversation.modify_time)")
    $lines.Add("- Response count: $($responses.Count)")
    $lines.Add("- Starred: $($conversation.starred)")
    $lines.Add("- Temporary: $($conversation.temporary)")
    $lines.Add("")
    $lines.Add("## Conversation")
    $lines.Add("")

    $n = 1
    foreach ($responseItem in $responses) {
      $response = $responseItem.response
      $sender = [string]$response.sender
      if (-not $sender) { $sender = "message" }
      $messageTime = Get-ResponseTime -Response $responseItem
      $message = [string]$response.message
      $message = $message -replace '```', "'''"

      $lines.Add("### $n. $sender")
      $lines.Add("")
      if ($messageTime) { $lines.Add("Time: $($messageTime.ToString('o'))") }
      if ($response.model) { $lines.Add("Model: $($response.model)") }
      $lines.Add("")
      $lines.Add('```text')
      $lines.Add($message)
      $lines.Add('```')
      $lines.Add("")

      if ($response.web_search_results) {
        $lines.Add("#### Web Search Results")
        $lines.Add("")
        foreach ($result in $response.web_search_results) {
          if ($result.url) {
            $resultTitle = [string]$result.title
            if (-not $resultTitle) { $resultTitle = $result.url }
            $lines.Add("- [$resultTitle]($($result.url))")
          }
        }
        $lines.Add("")
      }

      $n++
    }

    $lines.Add("## Related Pages")
    $lines.Add("")
    $lines.Add("- [[AI Conversations]]")
    $lines.Add("- [[AI Memory]]")
    $lines.Add("- [[Grok]]")

    Set-Content -LiteralPath $targetPath -Value $lines -Encoding UTF8
    $created++
  }

  $manifestRows.Add([pscustomobject]@{
    conversation_id = $id
    title = $title
    created_utc = $createdAt.ToString("o")
    responses = $responses.Count
    raw_markdown = (Get-RelativePath -Path $targetPath -Base $VaultRoot)
  })
}

$manifestPath = Join-Path $dataImportRoot "grok-import-manifest-$Date.csv"
$manifestRows | Export-Csv -LiteralPath $manifestPath -NoTypeInformation -Encoding UTF8

$summaryPath = Join-Path $wikiMemoryRoot "grok-conversation-export-$Date.md"
$summaryLines = New-Object System.Collections.Generic.List[string]
$summaryLines.Add("---")
$summaryLines.Add("type: source-summary")
$summaryLines.Add("status: current")
$summaryLines.Add("tags:")
$summaryLines.Add("  - ai")
$summaryLines.Add("  - grok")
$summaryLines.Add("  - ai-memory")
$summaryLines.Add("  - color/ai-dark")
$summaryLines.Add("aliases:")
$summaryLines.Add("  - Grok Conversation Export $Date")
$summaryLines.Add("created: $Date")
$summaryLines.Add("last_updated: $Date")
$summaryLines.Add("sources:")
$summaryLines.Add("  - LLM Wiki/raw/ai-memory-imports/Grok/Inbox/$(Split-Path -Leaf $storedZip)")
$summaryLines.Add("source_count: 1")
$summaryLines.Add("confidence: high")
$summaryLines.Add("graph_group: ai-memory")
$summaryLines.Add("---")
$summaryLines.Add("")
$summaryLines.Add("# Grok Conversation Export $Date")
$summaryLines.Add("")
$summaryLines.Add("**Summary**: Source summary for the Grok ZIP import converted into titled conversation markdown pages.")
$summaryLines.Add("")
$summaryLines.Add("**Sources**: LLM Wiki/raw/ai-memory-imports/Grok/Inbox/$(Split-Path -Leaf $storedZip)")
$summaryLines.Add("")
$summaryLines.Add("**Last updated**: $Date")
$summaryLines.Add("")
$summaryLines.Add("---")
$summaryLines.Add("")
$summaryLines.Add("## Import Results")
$summaryLines.Add("")
$summaryLines.Add("- Source ZIP: $(Split-Path -Leaf $storedZip)")
$summaryLines.Add("- Conversations in export: $($data.conversations.Count)")
$summaryLines.Add("- Conversation pages created: $created")
$summaryLines.Add("- Conversation pages skipped because they already existed: $skipped")
$summaryLines.Add("- Manifest: LLM Wiki/data/imports/$(Split-Path -Leaf $manifestPath)")
$summaryLines.Add("")
$summaryLines.Add("## Recent Conversations")
$summaryLines.Add("")
foreach ($row in ($manifestRows | Sort-Object created_utc -Descending | Select-Object -First 25)) {
  $summaryLines.Add("- $($row.created_utc.Substring(0,10)) - $($row.title)")
}
$summaryLines.Add("")
$summaryLines.Add("## Notes")
$summaryLines.Add("")
$summaryLines.Add("- The ZIP contains many asset files named `content`; those were not imported as standalone notes.")
$summaryLines.Add("- The conversation source of truth is `prod-grok-backend.json` inside the ZIP.")
$summaryLines.Add("- Individual converted pages live under the date lattice in `LLM Wiki/raw/ai-conversations/YYYY/month/weekday/grok/`.")
$summaryLines.Add("")
$summaryLines.Add("## Related Pages")
$summaryLines.Add("")
$summaryLines.Add("- [[AI Conversations]]")
$summaryLines.Add("- [[AI Memory]]")
$summaryLines.Add("- [[Grok]]")

Set-Content -LiteralPath $summaryPath -Value $summaryLines -Encoding UTF8

[pscustomobject]@{
  StoredZip = $storedZip
  Conversations = $data.conversations.Count
  Created = $created
  Skipped = $skipped
  Manifest = $manifestPath
  Summary = $summaryPath
} | ConvertTo-Json
