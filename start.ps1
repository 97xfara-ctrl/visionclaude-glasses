# Start Claude Code with the VisionClaude channel. Windows counterpart of start.sh.
$session = Join-Path $PSScriptRoot 'session'
if (-not (Test-Path (Join-Path $session '.mcp.json'))) { Write-Host 'Run setup.ps1 first.'; exit 1 }
$env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
# Keep the PC from idle-sleeping while this runs (like caffeinate on a Mac).
Add-Type -Namespace VC -Name Power -MemberDefinition '[DllImport("kernel32.dll")] public static extern uint SetThreadExecutionState(uint flags);'
[void][VC.Power]::SetThreadExecutionState([uint32]2147483649)
Push-Location $session
try { & claude --dangerously-load-development-channels 'server:visionclaude' @args }
finally { Pop-Location; [void][VC.Power]::SetThreadExecutionState([uint32]2147483648) }
