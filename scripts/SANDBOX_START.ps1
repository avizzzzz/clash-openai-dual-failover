# SANDBOX_START.ps1 — 启动独立 Mihomo 沙箱
# 用法: powershell -ExecutionPolicy Bypass -File SANDBOX_START.ps1

param(
    [string]$ConfigPath = "..\candidate\openai-dual-failover.yaml",
    [string]$MihomoPath = "D:\Clash Verge\verge-mihomo.exe",
    [string]$WorkDir = "..\sandbox",
    [int]$MixedPort = 18970,
    [int]$ControllerPort = 19097
)

$ErrorActionPreference = "Stop"
Write-Host "===== 启动 Mihomo 沙箱 =====" -ForegroundColor Cyan

# 检查端口是否被占用
$portCheck = netstat -ano | Select-String ":$MixedPort " | Select-String "LISTENING"
if ($portCheck) {
    Write-Host "[ERROR] Port $MixedPort is already in use!" -ForegroundColor Red
    Write-Host $portCheck
    exit 1
}

$ctrlCheck = netstat -ano | Select-String ":$ControllerPort " | Select-String "LISTENING"
if ($ctrlCheck) {
    Write-Host "[ERROR] Controller port $ControllerPort is already in use!" -ForegroundColor Red
    exit 1
}

# 准备工作目录
$sandboxDir = Resolve-Path $WorkDir
Push-Location $sandboxDir

# 准备配置
$config = Get-Content $ConfigPath -Raw
# 确保端口正确
$config = $config -replace 'mixed-port: \d+', "mixed-port: $MixedPort"
$config = $config -replace 'external-controller: .*', "external-controller: 127.0.0.1:`:$ControllerPort"
$config | Set-Content "sandbox-config.yaml" -Encoding UTF8

# 创建 providers 目录
if (-not (Test-Path "providers")) {
    New-Item -ItemType Directory -Path "providers" -Force | Out-Null
}

Write-Host "[OK] Sandbox config: $sandboxDir\sandbox-config.yaml"
Write-Host "[OK] Mixed port: $MixedPort"
Write-Host "[OK] Controller port: $ControllerPort"

# 启动 Mihomo（后台进程）
Write-Host ""
Write-Host "Starting Mihomo sandbox..." -ForegroundColor Yellow
$process = Start-Process -FilePath $MihomoPath `
    -ArgumentList "-d `"$sandboxDir`" -f `"$sandboxDir\sandbox-config.yaml`"" `
    -NoNewWindow -PassThru

$pid = $process.Id
Write-Host "[OK] Mihomo started with PID: $pid"

# 等待启动
Write-Host "Waiting for Mihomo to initialize..."
$maxWait = 30
for ($i = 1; $i -le $maxWait; $i++) {
    Start-Sleep -Seconds 1
    $check = netstat -ano | Select-String ":$MixedPort " | Select-String "LISTENING"
    if ($check) {
        Write-Host "[OK] Mihomo listening on port $MixedPort (after ${i}s)"
        break
    }
    if ($i -eq $maxWait) {
        Write-Host "[WARN] Mihomo did not start listening within ${maxWait}s" -ForegroundColor Yellow
    }
}

# 保存 PID 供 STOP 脚本使用
$pid | Set-Content "sandbox-pid.txt"

Write-Host ""
Write-Host "===== 沙箱已启动 =====" -ForegroundColor Green
Write-Host "Proxy: http://127.0.0.1:$MixedPort"
Write-Host "Controller: http://127.0.0.1:$ControllerPort"
Write-Host "PID: $pid"
Write-Host ""
Write-Host "To stop: .\SANDBOX_STOP.ps1"
Write-Host "To test: .\SANDBOX_TEST.ps1"

Pop-Location
