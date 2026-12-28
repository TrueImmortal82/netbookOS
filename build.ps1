param(
    [switch]$SetupDeps
)

$ErrorActionPreference = "Stop"

Write-Host "[NetbookOS] Starting build in WSL2 (Ubuntu)..." -ForegroundColor Cyan

if ($SetupDeps) {
    Write-Host "[NetbookOS] Installing WSL2 build dependencies..." -ForegroundColor Yellow
    wsl -d Ubuntu -u root -- bash -c "sed -i 's/\r$//' /mnt/d/NetbookOS/scripts/setup-wsl-deps.sh && bash /mnt/d/NetbookOS/scripts/setup-wsl-deps.sh"
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

wsl -d Ubuntu -u root -- bash -c "sed -i 's/\r$//' /mnt/d/NetbookOS/scripts/build-iso.sh && bash /mnt/d/NetbookOS/scripts/build-iso.sh"
exit $LASTEXITCODE
