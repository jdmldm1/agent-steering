Describe 'install.ps1' {
    BeforeAll {
        $repo = Split-Path $PSScriptRoot
        $script:installer = Join-Path $repo 'install.ps1'
        $script:expected = (Get-FileHash (Join-Path $repo 'steering.md')).Hash
        $script:saved = @{}
        foreach ($name in 'USERPROFILE', 'CLAUDE_CONFIG_DIR', 'CODEX_HOME') {
            $script:saved[$name] = [Environment]::GetEnvironmentVariable($name)
        }
    }

    BeforeEach {
        $env:USERPROFILE = Join-Path $TestDrive ([guid]::NewGuid())
        $env:CLAUDE_CONFIG_DIR = $null
        $env:CODEX_HOME = $null
    }

    AfterAll {
        foreach ($name in $script:saved.Keys) {
            [Environment]::SetEnvironmentVariable($name, $script:saved[$name])
        }
    }

    It 'installs for every tool by default' {
        & $script:installer
        foreach ($path in '.claude\CLAUDE.md', '.codex\AGENTS.md', '.kiro\steering\agent-steering.md', '.gemini\config\AGENTS.md') {
            (Get-FileHash (Join-Path $env:USERPROFILE $path)).Hash | Should -Be $script:expected
        }
    }

    It 'installs only the selected tool' {
        & $script:installer -Tool codex
        (Get-ChildItem $env:USERPROFILE -Force).Name | Should -Be '.codex'
    }

    It 'backs up different content once' {
        $target = Join-Path $env:USERPROFILE '.claude\CLAUDE.md'
        New-Item -Force -Path $target -Value 'original' | Out-Null
        & $script:installer -Tool claude
        & $script:installer -Tool claude | Should -Be 'claude: up to date'
        $backup = @(Get-ChildItem "$target.*.bak")
        $backup.Count | Should -Be 1
        Get-Content $backup[0].FullName | Should -Be 'original'
    }

    It 'honours configuration directory overrides' {
        $env:CLAUDE_CONFIG_DIR = Join-Path $env:USERPROFILE 'custom-claude'
        $env:CODEX_HOME = Join-Path $env:USERPROFILE 'custom-codex'
        & $script:installer -Tool claude, codex
        Join-Path $env:CLAUDE_CONFIG_DIR 'CLAUDE.md' | Should -Exist
        Join-Path $env:CODEX_HOME 'AGENTS.md' | Should -Exist
    }

    It 'rejects an unknown tool' {
        { & $script:installer -Tool unknown } | Should -Throw
        $env:USERPROFILE | Should -Not -Exist
    }
}
