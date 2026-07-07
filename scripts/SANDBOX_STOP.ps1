# SANDBOX_STOP.ps1 — 停止沙箱 Mihomo 进程
# 用法: powershell -ExecutionPolicy Bypass -File SANDBOX_STOP.ps1

param(
    [string]$WorkDir = "..\sandbox"
)

Push-Location (Resolve-Path $WorkDir)

if (Test-Path "sandbox-pid.txt") {
    $pid = Get-Content "sandbox-pid.txt"
    Write-Host "Stopping Mihomo sandbox (PID: $pid)..."
    
    try {
        Stop-Process -Id $pid -Force -ErrorAction Stop
        Write-Host "[OK] Process stopped"
    } catch {
        Write-Host "[WARN] Process may already be stopped: $_"
    }
    
    Remove-Item "sandbox-pid.txt" -Force -ErrorAction SilentlyContinue
} else {
    Write-Host "[WARN] No sandbox-pid.txt found, trying to find by port..."
    $pids = netstat -ano | Select-String ":18970 " | Select-String "LISTENING" | ForEach-Object {
        ($_ -split '\s+')[-1]
    }
    foreach ($p in $pids) {
        Write-Host "Stopping PID: $p"
        Stop-Process -Id $p -Force -ErrorAction SilentlyContinue
    }
}

Write-Host "[OK] Sandbox stopped"

Pop-Location
