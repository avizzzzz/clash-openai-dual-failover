# VALIDATE.ps1 — 验证候选配置语法和 Mihomo 兼容性
# 用法: powershell -ExecutionPolicy Bypass -File VALIDATE.ps1

param(
    [string]$ConfigPath = "..\candidate\openai-dual-failover.yaml",
    [string]$MihomoPath = "D:\Clash Verge\verge-mihomo.exe",
    [string]$WorkDir = "..\sandbox"
)

$ErrorActionPreference = "Stop"

Write-Host "===== OpenID 双订阅降级 — 配置验证 =====" -ForegroundColor Cyan
Write-Host ""

# 检查 Mihomo 可执行文件
if (-not (Test-Path $MihomoPath)) {
    Write-Host "[ERROR] Mihomo not found at: $MihomoPath" -ForegroundColor Red
    exit 1
}
Write-Host "[OK] Mihomo: $(& $MihomoPath -v 2>&1 | Select-Object -First 1)"

# 检查配置文件
$configFull = Resolve-Path $ConfigPath
if (-not (Test-Path $configFull)) {
    Write-Host "[ERROR] Config not found: $configFull" -ForegroundColor Red
    exit 1
}
Write-Host "[OK] Config: $configFull"

# 创建工作目录
if (-not (Test-Path $WorkDir)) {
    New-Item -ItemType Directory -Path $WorkDir -Force | Out-Null
}
Push-Location $WorkDir

# 复制配置到工作目录
$testConfig = "test-config.yaml"
Copy-Item $configFull $testConfig -Force

# 创建 providers 子目录
if (-not (Test-Path "providers")) {
    New-Item -ItemType Directory -Path "providers" -Force | Out-Null
}

Write-Host ""
Write-Host "===== Mihomo 配置校验 =====" -ForegroundColor Cyan

# 运行 Mihomo 配置检查
$result = & $MihomoPath -d . -f $testConfig -t 2>&1
$exitCode = $LASTEXITCODE

Write-Host $result

if ($exitCode -eq 0) {
    Write-Host ""
    Write-Host "[PASS] Mihomo 配置校验通过" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "[FAIL] Mihomo 配置校验失败 (exit code: $exitCode)" -ForegroundColor Red
}

Pop-Location
exit $exitCode
