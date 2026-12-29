[CmdletBinding()]
param(
    [ValidateSet('claude', 'codex', 'kiro', 'antigravity')]
    [string[]]$Tool = @('claude', 'codex', 'kiro', 'antigravity')
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$source = Join-Path $PSScriptRoot 'steering.md'
$claudeHome = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $env:USERPROFILE '.claude' }
$codexHome = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $env:USERPROFILE '.codex' }
$destinations = @{
    claude      = Join-Path $claudeHome 'CLAUDE.md'
    codex       = Join-Path $codexHome 'AGENTS.md'
    kiro        = Join-Path $env:USERPROFILE '.kiro\steering\agent-steering.md'
    antigravity = Join-Path $env:USERPROFILE '.gemini\config\AGENTS.md'
}

foreach ($name in $Tool) {
    $destination = $destinations[$name]
    if (Test-Path -LiteralPath $destination) {
        if ((Get-FileHash -LiteralPath $source).Hash -eq (Get-FileHash -LiteralPath $destination).Hash) {
            Write-Output "${name}: up to date"
            continue
        }
        $backup = '{0}.{1:yyyyMMddHHmmssfff}.bak' -f $destination, (Get-Date)
        Copy-Item -LiteralPath $destination -Destination $backup
        Write-Output "${name}: backed up to $backup"
    }

    New-Item -ItemType Directory -Force -Path (Split-Path $destination) | Out-Null
    Copy-Item -LiteralPath $source -Destination $destination
    Write-Output "${name}: installed $destination"
}
