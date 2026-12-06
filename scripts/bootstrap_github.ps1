#Requires -Version 5.1
<#
.SYNOPSIS
    Creates TARAWA GitHub labels and issues from .github/tarawa-issues.json.

.DESCRIPTION
    - Verifies GitHub CLI authentication.
    - Creates/updates labels.
    - Creates issues in topological order and appends real dependency numbers.
    - Skips issues that already exist with the same title (safe to re-run).

.PARAMETER Repo
    Repository in owner/name form. Defaults to the current origin repository.

.PARAMETER WhatIf
    Preview only; creates nothing.

.PARAMETER SkipLabels
    Skip label creation.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\scripts\bootstrap_github.ps1 -WhatIf

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\scripts\bootstrap_github.ps1 -Repo user-hasan/tarawa
#>
[CmdletBinding()]
param(
    [string]$Repo = "",
    [switch]$WhatIf,
    [switch]$SkipLabels
)

$ErrorActionPreference = 'Stop'

function Invoke-Gh {
    param([string[]]$Arguments)
    $output = & gh @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "Command failed: gh $($Arguments -join ' ')`n$output"
    }
    return $output
}

# ---------------------------------------------------------------------------
# 0. Prerequisites
# ---------------------------------------------------------------------------
$manifestPath = Join-Path (Split-Path -Parent $PSScriptRoot) '.github\tarawa-issues.json'
if (-not (Test-Path -LiteralPath $manifestPath)) {
    throw "Manifest not found: $manifestPath"
}

$manifest = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
if (-not $manifest.issues -or $manifest.issues.Count -eq 0) {
    throw "Manifest contains no issues."
}

& gh auth status 2>$null | Out-Null
if ($LASTEXITCODE -ne 0) {
    throw "GitHub CLI is not authenticated. Run: gh auth login"
}

if (-not $Repo) {
    $gitDir = Join-Path (Get-Location) '.git'
    if (Test-Path -LiteralPath $gitDir) {
        $previousEap = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        $probe = & gh repo view --json nameWithOwner --jq .nameWithOwner 2>$null
        $probeExit = $LASTEXITCODE
        $ErrorActionPreference = $previousEap
        if ($probeExit -eq 0 -and $probe) {
            $Repo = ([string]$probe).Trim()
        }
        else {
            $Repo = ""
        }
    }
    else {
        $Repo = ""
    }
}

if (-not $Repo -and -not $WhatIf) {
    throw "No GitHub repository specified. Pass -Repo owner/name or run inside a repository with an origin remote."
}

if ($Repo -and -not $WhatIf) {
    Invoke-Gh -Arguments @('repo', 'view', $Repo, '--json', 'nameWithOwner') | Out-Null
}

Write-Host ""
Write-Host "TARAWA - GitHub Bootstrap" -ForegroundColor Green
Write-Host "Repository: $(if ($Repo) { $Repo } else { '(not set - preview only)' })"
Write-Host "Tasks: $($manifest.issues.Count)"
if ($WhatIf) { Write-Host "Mode: WhatIf (preview only)" -ForegroundColor Yellow }
Write-Host ""

# ---------------------------------------------------------------------------
# 1. Labels
# ---------------------------------------------------------------------------
if (-not $SkipLabels) {
    Write-Host "== Labels ==" -ForegroundColor Cyan
    foreach ($label in $manifest.labels) {
        if ($WhatIf) {
            Write-Host "  [WhatIf] label: $($label.name) ($($label.color))"
            continue
        }
        Invoke-Gh -Arguments @(
            'label', 'create', $label.name,
            '--color', $label.color,
            '--description', $label.description,
            '--force'
        ) | Out-Null
        Write-Host "  OK $($label.name)"
    }
    Write-Host ""
}

# ---------------------------------------------------------------------------
# 2. Existing issues
# ---------------------------------------------------------------------------
$existingByTitle = @{}
if ($Repo -and -not $WhatIf) {
    $rawExisting = Invoke-Gh -Arguments @(
        'issue', 'list', '--repo', $Repo,
        '--state', 'all', '--limit', '1000',
        '--json', 'number,title'
    )
    if ($rawExisting) {
        $existing = $rawExisting | ConvertFrom-Json
        foreach ($item in $existing) {
            $existingByTitle[$item.title] = [int]$item.number
        }
    }
}

# ---------------------------------------------------------------------------
# 3. Create issues in order
# ---------------------------------------------------------------------------
$idToNumber = @{}
$results = New-Object System.Collections.Generic.List[object]

Write-Host "== Issues ==" -ForegroundColor Cyan
foreach ($issue in $manifest.issues) {
    $issueId = [string]$issue.id
    $title = [string]$issue.title

    $dependencyLines = @()
    foreach ($depId in $issue.dependsOn) {
        if ($idToNumber.ContainsKey([string]$depId)) {
            $dependencyLines += "- #$($idToNumber[[string]$depId]) ($depId)"
        }
        else {
            $dependencyLines += "- $depId (created later)"
        }
    }

    $body = [string]$issue.body
    if ($dependencyLines.Count -gt 0) {
        $body += "`n`n---`n### Dependencies`n" + ($dependencyLines -join "`n")
    }

    if ($existingByTitle.ContainsKey($title)) {
        $number = [int]$existingByTitle[$title]
        $idToNumber[$issueId] = $number
        $url = "https://github.com/$Repo/issues/$number"
        Write-Host "  SKIP (exists): $issueId -> #$number"
        $results.Add([pscustomobject]@{ ID = $issueId; Number = $number; Title = $title; URL = $url; Status = 'exists' })
        continue
    }

    if ($WhatIf) {
        Write-Host "  [WhatIf] issue: $issueId - $title"
        $results.Add([pscustomobject]@{ ID = $issueId; Number = ''; Title = $title; URL = ''; Status = 'preview' })
        continue
    }

    $tempFile = Join-Path $env:TEMP ("tarawa-issue-" + $issueId + ".md")
    try {
        $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
        [System.IO.File]::WriteAllText($tempFile, $body, $utf8NoBom)

        $ghArgs = @('issue', 'create', '--repo', $Repo, '--title', $title, '--body-file', $tempFile)
        foreach ($labelName in $issue.labels) {
            $ghArgs += '--label'
            $ghArgs += [string]$labelName
        }

        $url = (Invoke-Gh -Arguments $ghArgs).Trim()
        $number = [int](($url -split '/')[-1])
        $idToNumber[$issueId] = $number
        Write-Host "  OK $issueId -> #$number"
        $results.Add([pscustomobject]@{ ID = $issueId; Number = $number; Title = $title; URL = $url; Status = 'created' })
    }
    finally {
        if (Test-Path -LiteralPath $tempFile) {
            Remove-Item -LiteralPath $tempFile -Force -ErrorAction SilentlyContinue
        }
    }
}

# ---------------------------------------------------------------------------
# 4. Summary
# ---------------------------------------------------------------------------
Write-Host ""
Write-Host "== Summary ==" -ForegroundColor Green
$results | Format-Table -AutoSize ID, Number, Status, Title

if (-not $WhatIf -and $Repo) {
    $outPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'docs\frontend\GITHUB_ISSUES_CREATED.tsv'
    $results | Where-Object { $_.URL } | ForEach-Object { "$($_.ID)`t$($_.URL)" } |
        Set-Content -LiteralPath $outPath -Encoding UTF8
    Write-Host "Saved issue URLs to docs/frontend/GITHUB_ISSUES_CREATED.tsv"
}

exit 0
