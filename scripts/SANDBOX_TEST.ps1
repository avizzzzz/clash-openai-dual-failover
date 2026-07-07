# SANDBOX_TEST.ps1 — 沙箱测试脚本
# 用法: powershell -ExecutionPolicy Bypass -File SANDBOX_TEST.ps1

param(
    [int]$ProxyPort = 18970,
    [int]$ControllerPort = 19097,
    [int]$TimeoutSec = 15
)

$ErrorActionPreference = "Continue"
$proxy = "http://127.0.0.1:$ProxyPort"

Write-Host "===== 沙箱验收测试 =====" -ForegroundColor Cyan
Write-Host "Proxy: $proxy"
Write-Host ""

$passCount = 0
$failCount = 0
$totalTests = 0

function Test-Url {
    param([string]$Name, [string]$Url, [string]$ExpectedStatus = "")
    
    $global:totalTests++
    Write-Host -NoNewline "  [$totalTests] $Name ... "
    
    try {
        $result = curl.exe -s -o NUL -w "%{http_code}" --max-time $TimeoutSec --proxy $proxy $Url 2>&1
        $statusCode = $result.Trim()
        
        if ($ExpectedStatus -and $statusCode -ne $ExpectedStatus) {
            # 尝试无代理直连对比
            $directResult = curl.exe -s -o NUL -w "%{http_code}" --max-time 5 $Url 2>&1
            Write-Host "HTTP $statusCode (expected $ExpectedStatus, direct: $directResult)" -ForegroundColor Yellow
            $global:failCount++
            return $false
        }
        
        if ($statusCode -match '^(2|3|4)\d\d$') {
            Write-Host "HTTP $statusCode" -ForegroundColor Green
            $global:passCount++
            return $true
        } else {
            Write-Host "HTTP $statusCode" -ForegroundColor Red
            $global:failCount++
            return $false
        }
    } catch {
        Write-Host "ERROR: $_" -ForegroundColor Red
        $global:failCount++
        return $false
    }
}

# ===== 测试 1: 基础连通性 =====
Write-Host "--- 基础连通性 ---" -ForegroundColor Yellow

Test-Url "Google 204" "http://www.gstatic.com/generate_204" "204"
Test-Url "Cloudflare Trace" "https://chatgpt.com/cdn-cgi/trace" "200"

# ===== 测试 2: OpenAI 可达性 =====
Write-Host ""
Write-Host "--- OpenAI 可达性 ---" -ForegroundColor Yellow

Test-Url "ChatGPT 首页" "https://chatgpt.com/" ""
Test-Url "OpenAI API Models (无凭据)" "https://api.openai.com/v1/models" ""
Test-Url "OpenAI 首页" "https://openai.com/" ""
Test-Url "OpenAI Auth" "https://auth.openai.com/" ""
Test-Url "OpenAI CDN" "https://cdn.openai.com/" ""

# ===== 测试 3: OpenAI 静态资源 =====
Write-Host ""
Write-Host "--- OpenAI 静态资源 ---" -ForegroundColor Yellow

Test-Url "OAI Static" "https://cdn.oaistatic.com/" ""
Test-Url "OAI User Content" "https://files.oaiusercontent.com/" ""

# ===== 测试 4: 第三方依赖 =====
Write-Host ""
Write-Host "--- 第三方依赖 ---" -ForegroundColor Yellow

Test-Url "Cloudflare Challenge" "https://challenges.cloudflare.com/" ""
Test-Url "WorkOS" "https://workos.com/" ""
Test-Url "Stripe JS" "https://js.stripe.com/" ""

# ===== 测试 5: 国内直连验证 =====
Write-Host ""
Write-Host "--- 国内直连验证 ---" -ForegroundColor Yellow

Test-Url "百度" "https://www.baidu.com/" "200"
Test-Url "B站" "https://www.bilibili.com/" "200"

# ===== 测试 6: Mihomo API 检查 =====
Write-Host ""
Write-Host "--- Mihomo Controller ---" -ForegroundColor Yellow
try {
    $groups = Invoke-RestMethod -Uri "http://127.0.0.1:$ControllerPort/proxy-groups" -Method Get -TimeoutSec 5 -ErrorAction Stop
    Write-Host "  [API] Proxy groups found: $($groups.Count)" -ForegroundColor Green
    
    # 列出 AI 相关组
    foreach ($g in $groups) {
        if ($g.name -like "AI-*") {
            Write-Host "    Group: $($g.name) (type: $($g.type), now: $($g.now ?? 'N/A'))" 
        }
    }
} catch {
    Write-Host "  [API] Controller not accessible: $_" -ForegroundColor Red
    $global:failCount++
}

# ===== 总结 =====
Write-Host ""
Write-Host "===== 测试结果 =====" -ForegroundColor Cyan
Write-Host "通过: $passCount / $totalTests"
Write-Host "失败: $failCount / $totalTests"

if ($failCount -eq 0) {
    Write-Host "[PASS] 全部测试通过" -ForegroundColor Green
    exit 0
} else {
    Write-Host "[WARN] $failCount 项测试失败" -ForegroundColor Yellow
    exit 1
}
