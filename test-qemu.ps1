$ErrorActionPreference = "Stop"
Write-Host "[NetbookOS] Launching QEMU test via WSL2..." -ForegroundColor Cyan
wsl -d Ubuntu -- bash -c "sed -i 's/\r$//' /mnt/d/NetbookOS/scripts/test-qemu.sh && bash /mnt/d/NetbookOS/scripts/test-qemu.sh"
exit $LASTEXITCODE
