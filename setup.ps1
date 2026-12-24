# VisionClaude: Windows server setup (Windows counterpart of setup.sh, without the iPhone build).
$ErrorActionPreference = 'Stop'
$repo = $PSScriptRoot
$channel = Join-Path $repo 'ClaudeVision\channel'
$session = Join-Path $repo 'session'
$env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
$bun = (Get-Command bun).Source
[void](Get-Command claude)

Push-Location $channel
try { & $bun install --frozen-lockfile; if ($LASTEXITCODE -ne 0) { throw 'bun install failed' } } finally { Pop-Location }

New-Item -ItemType Directory -Force (Join-Path $session '.claude') | Out-Null
$utf8 = New-Object System.Text.UTF8Encoding $false
$mcp = @{ mcpServers = @{ visionclaude = @{ command = $bun.Replace('\','/'); args = @('run', (Join-Path $channel 'server.ts').Replace('\','/')) } } }
[IO.File]::WriteAllText((Join-Path $session '.mcp.json'), ($mcp | ConvertTo-Json -Depth 6), $utf8)
# Only VisionClaude's own reply tools are pre-approved.
$settings = @{
  enabledMcpjsonServers = @('visionclaude')
  permissions = @{ allow = @('mcp__visionclaude__reply', 'mcp__visionclaude__edit_message', 'Read(~/.claude/channels/visionclaude/**)') }
}
[IO.File]::WriteAllText((Join-Path $session '.claude\settings.local.json'), ($settings | ConvertTo-Json -Depth 6), $utf8)
$guide = Join-Path $session 'CLAUDE.md'
if (-not (Test-Path $guide)) { Copy-Item (Join-Path $repo 'ClaudeVision\session-template\CLAUDE.md') $guide }
Write-Host 'Server ready. Start it with start.ps1'
