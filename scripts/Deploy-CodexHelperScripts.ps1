#Requires -Version 7.5
<#
.SYNOPSIS
Check or deploy Antigravity desktop helper scripts to D:\Codex\.codex\scripts.
#>
[CmdletBinding()]
param(
    [ValidateSet('Check', 'Apply')][string]$Mode = 'Check',
    [string]$SourceRoot = (Split-Path -Parent $PSScriptRoot),
    [string]$TargetRoot = 'D:\Codex\.codex\scripts',
    [string]$EvidenceRoot = 'D:\agents\run-evidence\antigravity-codex-helpers'
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$utf8 = [Text.UTF8Encoding]::new($false)
[Console]::OutputEncoding = $utf8

$allowlist = @(
    'lib/AntigravityProcessIdentity.ps1',
    'lib/ProcessProxyReader.ps1',
    'Open-DesktopShortcut.ps1'
)

function Get-Sha256Hex([string]$Path) {
    [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData([IO.File]::ReadAllBytes($Path)))
}

$records = @(foreach ($rel in $allowlist) {
    $src = Join-Path $SourceRoot $rel
    $dst = Join-Path $TargetRoot $rel
    if (-not (Test-Path -LiteralPath $src -PathType Leaf)) { throw "Missing source: $src" }
    $srcHash = Get-Sha256Hex $src
    $exists = Test-Path -LiteralPath $dst -PathType Leaf
    $dstHash = if ($exists) { Get-Sha256Hex $dst } else { $null }
    [pscustomobject]@{
        relative = $rel
        sourceSha256 = $srcHash
        beforeSha256 = $dstHash
        afterSha256 = $dstHash
        status = if ($srcHash -ceq $dstHash) { 'matched' } elseif ($exists) { 'different' } else { 'missing' }
        written = $false
    }
})

$changed = @($records | Where-Object status -ne 'matched')
if ($Mode -eq 'Check') {
    $out = [ordered]@{
        schemaVersion = 1
        mode = 'Check'
        status = if ($changed.Count -eq 0) { 'in-sync' } else { 'drift' }
        changedFiles = $changed.Count
        files = $records
    }
    $out | ConvertTo-Json -Depth 6 -Compress
    exit $(if ($changed.Count -eq 0) { 0 } else { 1 })
}

$runDir = Join-Path $EvidenceRoot ('deploy-' + [datetime]::UtcNow.ToString('yyyyMMddTHHmmssZ') + '-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
[void][IO.Directory]::CreateDirectory($runDir)
$written = 0
foreach ($rec in $changed) {
    $src = Join-Path $SourceRoot $rec.relative
    $dst = Join-Path $TargetRoot $rec.relative
    $parent = Split-Path -Parent $dst
    [void][IO.Directory]::CreateDirectory($parent)
    if (Test-Path -LiteralPath $dst -PathType Leaf) {
        $bak = Join-Path (Join-Path $runDir 'backup') $rec.relative
        [void][IO.Directory]::CreateDirectory((Split-Path -Parent $bak))
        [IO.File]::Copy($dst, $bak, $false)
    }
    $tmp = "$dst.$PID.tmp"
    [IO.File]::Copy($src, $tmp, $true)
    if (Test-Path -LiteralPath $dst -PathType Leaf) { [IO.File]::Replace($tmp, $dst, [NullString]::Value) }
    else { [IO.File]::Move($tmp, $dst, $false) }
    $rec.afterSha256 = Get-Sha256Hex $dst
    if ($rec.afterSha256 -cne $rec.sourceSha256) { throw "Readback hash mismatch: $($rec.relative)" }
    $rec.status = 'matched'
    $rec.written = $true
    $written++
}

$manifest = [ordered]@{
    schemaVersion = 1
    mode = 'Apply'
    status = 'deployed'
    writtenFiles = $written
    evidenceDirectory = $runDir
    files = $records
}
[IO.File]::WriteAllText((Join-Path $runDir 'manifest.json'), ($manifest | ConvertTo-Json -Depth 6), $utf8)
$manifest | ConvertTo-Json -Depth 6 -Compress
exit 0
