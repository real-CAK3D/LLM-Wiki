param(
  [string]$VaultRoot = "\\100.100.4.60\CAK3D_Creations",
  [string]$CodexRoot = "$env:USERPROFILE\.codex",
  [string]$Date = (Get-Date -Format "yyyy-MM-dd"),
  [int]$KeepDumps = 4,
  [switch]$Full
)

$rawRoot = Join-Path $VaultRoot "LLM Wiki\raw"
$automationRoot = Join-Path $VaultRoot "LLM Wiki\data\automation"
$checkpointPath = Join-Path $automationRoot "codex-memory-dump-checkpoint.json"
$outPath = Join-Path $rawRoot "codex-conversation-history-export-$Date.md"
if (Test-Path -LiteralPath $outPath) {
  $stamp = Get-Date -Format "HHmmss"
  $outPath = Join-Path $rawRoot "codex-conversation-history-export-$Date-$stamp.md"
}
$sessionRoots = @(
  Join-Path $CodexRoot "sessions",
  Join-Path $CodexRoot "archived_sessions"
)

function Get-Checkpoint {
  if (-not (Test-Path -LiteralPath $checkpointPath)) {
    return $null
  }

  try {
    return Get-Content -LiteralPath $checkpointPath -Raw | ConvertFrom-Json -ErrorAction Stop
  } catch {
    return $null
  }
}

function Convert-JsonlSessionToMarkdown {
  param([System.IO.FileInfo]$File)

  $sessionId = [System.IO.Path]::GetFileNameWithoutExtension($File.Name)
  if ($sessionId -match '([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})') {
    $sessionId = $Matches[1]
  }

  $messages = New-Object System.Collections.Generic.List[object]
  $started = $null
  $cwd = $null

  Get-Content -LiteralPath $File.FullName | ForEach-Object {
    if (-not $_) { return }
    try {
      $obj = $_ | ConvertFrom-Json -ErrorAction Stop
      $messages.Add($obj)
      if (-not $started -and $obj.timestamp) { $started = $obj.timestamp }
      if (-not $cwd -and $obj.cwd) { $cwd = $obj.cwd }
      if (-not $cwd -and $obj.payload -and $obj.payload.cwd) { $cwd = $obj.payload.cwd }
    } catch {
      $messages.Add([pscustomobject]@{ type = "unparsed"; text = $_ })
    }
  }

  if (-not $started) { $started = $File.LastWriteTimeUtc.ToString("o") }
  if (-not $cwd) { $cwd = "unknown" }

  $section = New-Object System.Collections.Generic.List[string]
  $section.Add("")
  $section.Add("## Session: $sessionId")
  $section.Add("")
  $section.Add("Started: $started")
  $section.Add("Working directory: $cwd")
  $section.Add("Source file: $($File.FullName)")
  $section.Add("Messages exported: $($messages.Count)")
  $section.Add("")

  $n = 1
  foreach ($msg in $messages) {
    $role = "message"
    if ($msg.type) { $role = $msg.type }
    if ($msg.role) { $role = $msg.role }
    if ($msg.payload -and $msg.payload.type) { $role = $msg.payload.type }
    if ($msg.payload -and $msg.payload.role) { $role = $msg.payload.role }

    $text = $null
    if ($msg.text) { $text = $msg.text }
    elseif ($msg.message) { $text = $msg.message }
    elseif ($msg.payload -and $msg.payload.text) { $text = $msg.payload.text }
    elseif ($msg.payload -and $msg.payload.message) { $text = $msg.payload.message }
    elseif ($msg.payload) { $text = ($msg.payload | ConvertTo-Json -Depth 12) }
    else { $text = ($msg | ConvertTo-Json -Depth 12) }

    $text = [string]$text
    $text = $text -replace '```', "'''"

    $section.Add("### $n. $role")
    $section.Add("")
    $section.Add('```text')
    $section.Add($text)
    $section.Add('```')
    $section.Add("")
    $n++
  }

  return $section
}

New-Item -ItemType Directory -Force -Path $rawRoot | Out-Null
New-Item -ItemType Directory -Force -Path $automationRoot | Out-Null

$files = foreach ($root in $sessionRoots) {
  if (Test-Path -LiteralPath $root) {
    Get-ChildItem -LiteralPath $root -Recurse -File -Filter "*.jsonl"
  }
}

$checkpoint = Get-Checkpoint
$sinceUtc = $null
if (-not $Full -and $checkpoint -and $checkpoint.last_exported_session_write_utc) {
  try {
    $sinceUtc = [DateTime]::Parse($checkpoint.last_exported_session_write_utc).ToUniversalTime()
  } catch {
    $sinceUtc = $null
  }
}

if ($sinceUtc) {
  $files = $files | Where-Object { $_.LastWriteTimeUtc -gt $sinceUtc }
}

$files = $files | Sort-Object LastWriteTimeUtc, FullName

$lines = New-Object System.Collections.Generic.List[string]
$lines.Add("# Codex Conversation History Export")
$lines.Add("")
$lines.Add("Created: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss zzz')")
$lines.Add("Source roots: $($sessionRoots -join '; ')")
$lines.Add("Sessions exported: $($files.Count)")
$lines.Add("Export mode: $(if ($Full) { 'full' } elseif ($sinceUtc) { 'incremental' } else { 'initial-full' })")
if ($sinceUtc) { $lines.Add("Checkpoint since UTC: $($sinceUtc.ToString('o'))") }
$lines.Add("")
$lines.Add("Note: This is a read-only export of conversation/session text. Original Codex session files were not modified.")

foreach ($file in $files) {
  $section = Convert-JsonlSessionToMarkdown -File $file
  foreach ($line in $section) { $lines.Add($line) }
}

Set-Content -LiteralPath $outPath -Value $lines -Encoding UTF8

$maxWriteUtc = $null
if ($files.Count -gt 0) {
  $maxWriteUtc = ($files | Sort-Object LastWriteTimeUtc -Descending | Select-Object -First 1).LastWriteTimeUtc
} elseif ($sinceUtc) {
  $maxWriteUtc = $sinceUtc
}

$checkpointData = [ordered]@{
  last_run_utc = (Get-Date).ToUniversalTime().ToString("o")
  last_output = $outPath
  last_export_mode = $(if ($Full) { "full" } elseif ($sinceUtc) { "incremental" } else { "initial-full" })
  last_exported_session_write_utc = $(if ($maxWriteUtc) { $maxWriteUtc.ToString("o") } else { $null })
  sessions_exported = $files.Count
  keep_dumps = $KeepDumps
}
$checkpointData | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $checkpointPath -Encoding UTF8

if ($KeepDumps -gt 0) {
  $prunable = Get-ChildItem -LiteralPath $rawRoot -File -Filter "codex-conversation-history-export-*.md" |
    Sort-Object LastWriteTimeUtc -Descending |
    Select-Object -Skip $KeepDumps

  if ($prunable) {
    $checkpointData.prunable_generated_exports = @($prunable | ForEach-Object { $_.FullName })
    $checkpointData | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $checkpointPath -Encoding UTF8
  }
}

Write-Output $outPath
