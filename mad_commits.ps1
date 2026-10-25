
$commits = @(
    "Initial project setup and repository configuration",
    "Add project structure and organize source files",
    "Configure dependencies and development environment",
    "Create initial application entry point",
    "Design initial application architecture",
    "Create application theme and color scheme",
    "Develop main dashboard interface",
    "Implement reusable UI components",
    "Design navigation and screen layouts",
    "Improve responsive layout and visual consistency",
    "Add icons images and interface assets",
    "Refine application typography and spacing",
    "Implement user authentication interface",
    "Add form validation and error handling",
    "Implement main application functionality",
    "Connect screens with navigation routes",
    "Implement data handling and state management",
    "Add user interaction and button functionality",
    "Improve application workflow and usability",
    "Integrate application modules and components",
    "Improve data flow between application screens",
    "Enhance user interface interactions",
    "Optimize application performance",
    "Improve error handling and validation",
    "Fix navigation and interface issues",
    "Update application styling and layouts",
    "Improve overall application usability",
    "Perform application functionality testing",
    "Fix identified application bugs",
    "Resolve UI alignment and layout issues",
    "Test application navigation and user workflows",
    "Improve application stability and reliability",
    "Optimize application code and structure",
    "Perform final integration testing",
    "Complete final UI and functionality improvements",
    "Update project documentation and README",
    "Prepare application for final submission",
    "Perform final project review and cleanup",
    "Finalize MAD project and submission files"
)

Write-Host "`nMAD FINAL PROJECT - COMMIT ASSISTANT" -ForegroundColor Cyan
Write-Host "Total milestones: $($commits.Count)" -ForegroundColor Green

if (-not (Test-Path ".git")) {
    Write-Host "ERROR: Run this script inside your Git repository." -ForegroundColor Red
    exit
}

git status

for ($i = 0; $i -lt $commits.Count; $i++) {

    $number = $i + 1

    Write-Host "`n------------------------------------" -ForegroundColor Cyan
    Write-Host "COMMIT $number / $($commits.Count)" -ForegroundColor Yellow
    Write-Host $commits[$i] -ForegroundColor White
    Write-Host "------------------------------------" -ForegroundColor Cyan

    Write-Host "Make the corresponding REAL project changes now."
    $choice = Read-Host "Press Y when changes are ready, or S to skip, Q to quit"

    if ($choice -eq "Q") {
        break
    }

    if ($choice -ne "Y") {
        Write-Host "Milestone skipped." -ForegroundColor DarkYellow
        continue
    }

    git add -A

    git diff --cached --quiet

    if ($LASTEXITCODE -eq 0) {
        Write-Host "No staged changes found. Skipping commit." -ForegroundColor DarkYellow
        continue
    }

    git commit -m $commits[$i]

    if ($LASTEXITCODE -eq 0) {
        Write-Host "Commit created successfully!" -ForegroundColor Green
    }
    else {
        Write-Host "Commit failed. Check Git output." -ForegroundColor Red
    }
}

Write-Host "`nDevelopment milestone session completed." -ForegroundColor Green
git log -5 --oneline
