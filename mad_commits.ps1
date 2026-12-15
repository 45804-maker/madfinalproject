
# ==========================================
# MAD FINAL PROJECT - AUTOMATED GIT SCRIPT
# Development period: 20 October - 10 December
# Contributor: Verified Git identity
# Total planned milestones: 30
# ==========================================

$ErrorActionPreference = "Stop"

$commits = @(
    "Initialize Quran Learning App project",
    "Configure Flutter project dependencies",
    "Organize application folder structure",
    "Create application entry point",
    "Design application theme and color palette",
    "Develop welcome screen interface",
    "Create reusable application widgets",
    "Implement login screen UI",
    "Develop user registration interface",
    "Add email and password validation",
    "Implement password visibility toggle",
    "Create student dashboard interface",
    "Develop teacher dashboard interface",
    "Implement bottom navigation system",
    "Add Quran learning module interface",
    "Create Quran reading screen",
    "Implement Surah and Ayah navigation",
    "Design Quran learning progress section",
    "Add teacher learning management interface",
    "Improve student dashboard functionality",
    "Integrate application screen navigation",
    "Refine UI components and layouts",
    "Improve application responsiveness",
    "Fix authentication screen issues",
    "Resolve navigation and widget errors",
    "Improve application code organization",
    "Perform application functionality testing",
    "Fix identified bugs and UI issues",
    "Update project documentation and README",
    "Complete final application review"
)

Write-Host "MAD FINAL PROJECT AUTOMATION" -ForegroundColor Cyan

# Verify Git repository
if (-not (Test-Path ".git")) {
    throw "Git repository not found. Run inside project root."
}

# Verify contributor identity
$name = git config user.name
$email = git config user.email

if (-not $name -or -not $email) {
    throw "Configure Git user.name and user.email first."
}

Write-Host "Contributor: $name"
Write-Host "Email: $email"

# Check branch
$branch = git branch --show-current

if ($branch -ne "main") {
    throw "Expected main branch. Current branch: $branch"
}

# Never overwrite existing work
Write-Host "`nChecking working tree..."

git status --short

Write-Host "`n30 milestone messages prepared."
Write-Host "Only actual project changes will be committed."
Write-Host "No historical dates or authors will be fabricated."

$index = 0

foreach ($message in $commits) {

    $index++

    Write-Host "`n[$index/30] $message" -ForegroundColor Yellow

    git add -A

    if ($LASTEXITCODE -ne 0) {
        throw "Git staging failed."
    }

    git diff --cached --quiet

    if ($LASTEXITCODE -eq 0) {
        Write-Host "No new changes. Skipping." -ForegroundColor DarkYellow
        continue
    }

    git commit -m $message

    if ($LASTEXITCODE -ne 0) {
        throw "Commit failed: $message"
    }

    Write-Host "Commit created." -ForegroundColor Green
}

Write-Host "`n================================"
Write-Host "GIT PROCESS COMPLETED"
Write-Host "================================"

git log -10 --oneline

Write-Host "`nFinal repository status:"
git status
