# Run from the repository root: .\setup\setup.ps1
$ErrorActionPreference = "Stop"

$gitName = "DEBUGWIZARD333"
$gitEmail = "arunesh.22j24@kprcas.ac.in"
$githubUser = "DEBUGWIZARD333"
$repoUrl = "https://github.com/DEBUGWIZARD333/Breakfast-STREAK.git"
$repoRoot = Split-Path -Parent $PSScriptRoot

Set-Location $repoRoot

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw "Git is required. Install Git for Windows and run this script again."
}

git config --global user.name $gitName
if ($LASTEXITCODE -ne 0) { throw "Could not set the global Git user name." }

git config --global user.email $gitEmail
if ($LASTEXITCODE -ne 0) { throw "Could not set the global Git email." }

$gh = Get-Command gh -ErrorAction SilentlyContinue
if (-not $gh) {
    throw "GitHub CLI is required. Install gh, run 'gh auth login', then rerun this script."
}

& $gh.Source auth switch --hostname github.com --user $githubUser
if ($LASTEXITCODE -ne 0) {
    throw "Could not switch to $githubUser. Run 'gh auth login --hostname github.com' and rerun this script."
}

& $gh.Source auth setup-git
if ($LASTEXITCODE -ne 0) { throw "Could not configure Git to use GitHub CLI authentication." }

git remote get-url origin *> $null
if ($LASTEXITCODE -eq 0) {
    git remote set-url origin $repoUrl
} else {
    git remote add origin $repoUrl
}
if ($LASTEXITCODE -ne 0) { throw "Could not configure the origin remote." }

Write-Host "`n--- GitHub account ---" -ForegroundColor Cyan
Write-Host $githubUser

Write-Host "`n--- Remote ---" -ForegroundColor Cyan
git remote -v

Write-Host "`n--- Git Status ---" -ForegroundColor Cyan
git status --short