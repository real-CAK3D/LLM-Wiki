param(
  [string]$VaultRoot = "\\100.100.4.60\CAK3D_Creations"
)

$graphPath = Join-Path $VaultRoot ".obsidian\graph.json"

function New-ColorGroup {
  param([string]$Query, [int]$Rgb)
  return [pscustomobject]@{
    query = $Query
    color = [pscustomobject]@{
      a = 1
      rgb = $Rgb
    }
  }
}

$groups = @(
  New-ColorGroup 'tag:#color/ai-dark OR path:"AI" OR path:"LLM Wiki/wiki/mocs/AI"' 0x1D4ED8
  New-ColorGroup 'tag:#color/ai-mid OR tag:#ai OR tag:#codex OR tag:#grok OR tag:#hermes' 0x3B82F6
  New-ColorGroup 'tag:#color/ai-light OR path:"LLM Wiki/raw/ai-conversations" OR path:"Knowledge/AI/Hermes Agent/Conversation Timeline/Sessions"' 0x93C5FD
  New-ColorGroup 'tag:#color/automation-dark' 0x166534
  New-ColorGroup 'tag:#color/automation-mid OR tag:#automation OR path:"Automation" OR path:"LLM Wiki/data/automation"' 0x22C55E
  New-ColorGroup 'tag:#color/automation-light' 0xBBF7D0
  New-ColorGroup 'tag:#color/devices-dark' 0x991B1B
  New-ColorGroup 'tag:#color/devices-mid OR tag:#device OR tag:#devices OR path:"LLM Wiki/wiki/devices" OR path:"Knowledge/Devices"' 0xEF4444
  New-ColorGroup 'tag:#color/devices-light' 0xFCA5A5
  New-ColorGroup 'tag:#color/networks-dark' 0x0E7490
  New-ColorGroup 'tag:#color/networks-mid OR tag:#network OR tag:#networks OR tag:#tailscale OR path:"LLM Wiki/wiki/networks" OR path:"Knowledge/Networks"' 0x06B6D4
  New-ColorGroup 'tag:#color/networks-light' 0xA5F3FC
  New-ColorGroup 'tag:#color/vms-dark' 0x6D28D9
  New-ColorGroup 'tag:#color/vms-mid OR tag:#vm OR tag:#vms OR tag:#oracle-cloud OR path:"LLM Wiki/wiki/vms" OR path:"Knowledge/VMs"' 0x8B5CF6
  New-ColorGroup 'tag:#color/vms-light' 0xC4B5FD
  New-ColorGroup 'tag:#color/terminal-dark' 0x0F766E
  New-ColorGroup 'tag:#color/terminal-mid OR tag:#terminal OR tag:#ssh OR path:"Terminal" OR path:"LLM Wiki/wiki/terminal-profiles"' 0x14B8A6
  New-ColorGroup 'tag:#color/terminal-light' 0x99F6E4
  New-ColorGroup 'tag:#color/projects-dark' 0xBE185D
  New-ColorGroup 'tag:#color/projects-mid OR tag:#project OR tag:#projects OR path:"LLM Wiki/wiki/projects"' 0xEC4899
  New-ColorGroup 'tag:#color/projects-light' 0xFBCFE8
  New-ColorGroup 'tag:#color/calendar-dark' 0xA16207
  New-ColorGroup 'tag:#color/calendar-mid OR tag:#calendar OR tag:#year OR tag:#month OR tag:#weekday OR path:"LLM Wiki/wiki/calendar" OR path:"Knowledge/AI/Hermes Agent/Conversation Timeline"' 0xEAB308
  New-ColorGroup 'tag:#color/calendar-light' 0xFEF08A
  New-ColorGroup 'tag:#color/security-dark' 0x7F1D1D
  New-ColorGroup 'tag:#color/security-mid OR tag:#security OR tag:#credentials OR tag:#sensitive OR path:"LLM Wiki/data/credentials"' 0xDC2626
  New-ColorGroup 'tag:#color/security-light' 0xFECACA
  New-ColorGroup 'tag:#color/development-dark' 0x1E3A8A
  New-ColorGroup 'tag:#color/development-mid OR tag:#development OR path:"Development"' 0x2563EB
  New-ColorGroup 'tag:#color/development-light' 0xBFDBFE
  New-ColorGroup 'tag:#color/websites-dark' 0x155E75
  New-ColorGroup 'tag:#color/websites-mid OR tag:#website OR tag:#websites OR path:"Websites"' 0x0891B2
  New-ColorGroup 'tag:#color/websites-light' 0xCFFAFE
  New-ColorGroup 'tag:#color/sales-dark' 0x9A3412
  New-ColorGroup 'tag:#color/sales-mid OR tag:#sales OR path:"Sales"' 0xF97316
  New-ColorGroup 'tag:#color/sales-light' 0xFED7AA
  New-ColorGroup 'tag:#color/archive-dark' 0x374151
  New-ColorGroup 'tag:#color/archive-mid OR tag:#archive OR path:"Knowledge/_Archive"' 0x6B7280
  New-ColorGroup 'tag:#color/archive-light OR path:"Knowledge/AI/Hermes Agent/Chronic Management/Backups"' 0x9CA3AF
  New-ColorGroup 'tag:#color/moc-dark OR tag:#moc OR path:"LLM Wiki/wiki/mocs"' 0xF5F5F5
  New-ColorGroup 'tag:#color/audit-mid OR tag:#audit OR tag:#lint OR path:"LLM Wiki/data/audit"' 0xF59E0B
  New-ColorGroup 'tag:#color/data-mid OR path:"LLM Wiki/data"' 0x64748B
  New-ColorGroup 'tag:#needs-routing OR tag:#color/uncategorized' 0xFFFFFF
  New-ColorGroup 'path:"LLM Wiki/raw"' 0x4B5563
  New-ColorGroup 'path:"Knowledge/AI/Hermes Agent/Agents"' 0x3B82F6
  New-ColorGroup 'path:"Knowledge/AI/Hermes Agent/Chronic Management"' 0x16A34A
  New-ColorGroup 'path:"Knowledge/AI/Hermes Agent/Infrastructure"' 0x06B6D4
  New-ColorGroup 'path:"Knowledge/AI/Hermes Agent/Memory Dumps"' 0x93C5FD
  New-ColorGroup 'path:"Knowledge/AI/Hermes Agent/Memory Imports"' 0x60A5FA
  New-ColorGroup 'path:"Knowledge/AI"' 0x3B82F6
  New-ColorGroup 'path:"Knowledge/Devices"' 0xEF4444
  New-ColorGroup 'path:"Knowledge/Networks"' 0x06B6D4
  New-ColorGroup 'path:"Knowledge/VMs"' 0x8B5CF6
  New-ColorGroup 'path:"Knowledge"' 0x8B5CF6
  New-ColorGroup 'path:"LLM Wiki/wiki/agents" OR path:"LLM Wiki/wiki/ai" OR path:"LLM Wiki/wiki/ai-memory"' 0x3B82F6
  New-ColorGroup 'path:"LLM Wiki/wiki/ai-conversations"' 0x93C5FD
  New-ColorGroup 'path:"LLM Wiki/wiki/calendar"' 0xEAB308
  New-ColorGroup 'path:"LLM Wiki/wiki/credentials"' 0xDC2626
  New-ColorGroup 'path:"LLM Wiki/wiki/devices"' 0xEF4444
  New-ColorGroup 'path:"LLM Wiki/wiki/environments" OR path:"LLM Wiki/wiki/vms"' 0x8B5CF6
  New-ColorGroup 'path:"LLM Wiki/wiki/future" OR path:"LLM Wiki/wiki/projects"' 0xEC4899
  New-ColorGroup 'path:"LLM Wiki/wiki/mocs"' 0xF5F5F5
  New-ColorGroup 'path:"LLM Wiki/wiki/networks"' 0x06B6D4
  New-ColorGroup 'path:"LLM Wiki/wiki/terminal-profiles"' 0x14B8A6
  New-ColorGroup 'path:"LLM Wiki/wiki/to-do"' 0xF97316
  New-ColorGroup 'path:"LLM Wiki/data/audit"' 0xF59E0B
  New-ColorGroup 'path:"LLM Wiki/data/automation"' 0x22C55E
  New-ColorGroup 'path:"LLM Wiki/data/credentials"' 0xDC2626
  New-ColorGroup 'path:"LLM Wiki/data/current-state"' 0x22C55E
  New-ColorGroup 'path:"LLM Wiki/data/imports" OR path:"LLM Wiki/data/memory-dumps"' 0x60A5FA
  New-ColorGroup 'path:"LLM Wiki/data/migration"' 0xF97316
  New-ColorGroup 'path:"LLM Wiki/data/organization"' 0xF5F5F5
  New-ColorGroup 'path:"LLM Wiki/data/plugin-integration"' 0x14B8A6
  New-ColorGroup 'path:"LLM Wiki/templates"' 0xF5F5F5
  New-ColorGroup 'path:"LLM Wiki/tools"' 0xEAB308
)

$graph = [ordered]@{
  "collapse-filter" = $false
  search = '-path:"LLM Wiki/raw/ai-conversations"'
  showTags = $true
  showAttachments = $true
  hideUnresolved = $true
  showOrphans = $false
  "collapse-color-groups" = $false
  colorGroups = @($groups)
  "collapse-display" = $true
  showArrow = $false
  textFadeMultiplier = 0
  nodeSizeMultiplier = 1.15
  lineSizeMultiplier = 0.45
  "collapse-forces" = $true
  centerStrength = 0.55
  repelStrength = 14
  linkStrength = 0.85
  linkDistance = 240
  scale = 0.36
  close = $false
}

$graph | ConvertTo-Json -Depth 20 | Set-Content -LiteralPath $graphPath -Encoding UTF8

[pscustomobject]@{
  graph = $graphPath
  color_groups = $groups.Count
} | ConvertTo-Json
