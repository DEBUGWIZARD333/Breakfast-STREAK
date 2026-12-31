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

git config --local user.name $gitName
if ($LASTEXITCODE -ne 0) { throw "Could not set the repository Git user name." }

git config --local user.email $gitEmail
if ($LASTEXITCODE -ne 0) { throw "Could not set the repository Git email." }

$gcm = Get-Command git-credential-manager -ErrorAction SilentlyContinue
if (-not $gcm) {
    throw "Git Credential Manager is required. Install Git for Windows and rerun this script."
}

git remote get-url origin *> $null
if ($LASTEXITCODE -eq 0) {
    git remote set-url origin $repoUrl
} else {
    git remote add origin $repoUrl
}
if ($LASTEXITCODE -ne 0) { throw "Could not configure the origin remote." }

git config --local credential.https://github.com.username $githubUser
if ($LASTEXITCODE -ne 0) { throw "Could not select the GitHub account for this repository." }

$accounts = @(& $gcm.Source github list)
if ($LASTEXITCODE -ne 0) { throw "Could not list GitHub accounts in Git Credential Manager." }

if ($accounts -notcontains $githubUser) {
    & $gcm.Source github login --username $githubUser --browser
    if ($LASTEXITCODE -ne 0) {
        throw "Could not authenticate $githubUser with Git Credential Manager."
    }
}

Write-Host "`n--- GitHub account ---" -ForegroundColor Cyan
Write-Host $githubUser

Write-Host "`n--- Remote ---" -ForegroundColor Cyan
git remote -v

Write-Host "`n--- Git Status ---" -ForegroundColor Cyan
git status --short