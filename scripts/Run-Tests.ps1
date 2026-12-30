#Requires -Version 7.5
<#
.SYNOPSIS
Run all offline regression tests for antigravity-addons.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$utf8 = [Text.UTF8Encoding]::new($false)
[Console]::OutputEncoding = $utf8
$repoRoot = Split-Path -Parent $PSScriptRoot

$node = (Get-Command node.exe -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
$pwsh = Join-Path $PSHOME 'pwsh.exe'

Write-Host '[1/2] Running antigravity-addons.test.mjs ...'
& $node (Join-Path $repoRoot 'antigravity-addons\antigravity-addons.test.mjs')
if ($LASTEXITCODE -ne 0) { throw "antigravity-addons.test.mjs failed (exit=$LASTEXITCODE)" }

Write-Host '[2/2] Running tests/Test-AntigravityDesktopContracts.ps1 ...'
& $pwsh -NoProfile -NonInteractive -File (Join-Path $repoRoot 'tests\Test-AntigravityDesktopContracts.ps1')
if ($LASTEXITCODE -ne 0) { throw "Test-AntigravityDesktopContracts.ps1 failed (exit=$LASTEXITCODE)" }

Write-Host 'ALL ANTIGRAVITY-ADDONS TESTS PASSED'
