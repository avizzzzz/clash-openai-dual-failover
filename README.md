# OpenAI 双订阅自动降级 — Clash/Mihomo 配置

ChatGPT / Codex 流量自动走主订阅，挂了无缝切备用订阅。普通上网不受影响。

## 架构

```
OpenAI 流量 → AI-ROUTE → AI-AUTO (fallback)
                            ├─ AI-A-PRIMARY  (一元机场, 默认)
                            └─ AI-B-BACKUP   (TapFog, 备用)
```

## 快速开始

### 1. 准备订阅 URL

登录你的机场后台，复制 Clash 订阅链接：
- **一元机场**: `https://sub1.smallstrawberry.com/api/v1/client/subscribe?token=你的token`
- **TapFog**: `http://154.17.30.144:59776/api/v1/client/subscribe?token=你的token`

### 2. 填入配置

打开 `candidate/openai-dual-failover-mobile.template.yaml`，把两处 `YOUR_XXX_TOKEN` 替换为真实 token：

```yaml
url: "https://...token=YOUR_YIYUAN_TOKEN"   → 改成真实 token
url: "http://...token=YOUR_TAPFOG_TOKEN"     → 改成真实 token
```

### 3. 导入

| 平台 | 操作 |
|------|------|
| **安卓 (CMFA)** | 传文件到手机 → CMFA 点 + → 选文件 → 导入 |
| **PC (Clash Verge Rev)** | 见下方「方式二」 |
| **PC (已有订阅)** | 用 `sUF0900ctoYK.template.js` 扩展脚本 |

## PC 上用 Clash Verge Rev

### 方式一：扩展脚本（已有两个订阅）

1. 确保 Clash Verge Rev 已导入「一元机场」和「TapFog」两个订阅
2. 当前激活「一元机场」
3. 把 `sUF0900ctoYK.template.js` 内容粘贴到「一元机场」的扩展脚本中
4. 点 🔥 启用

### 方式二：独立配置

1. 导入 `openai-dual-failover-mobile.template.yaml`（填好 token）
2. 设为当前配置

## 手动控制

| 场景 | 操作 |
|------|------|
| 正常用 ChatGPT | 什么都不做 |
| ChatGPT 连不上 | AI-ROUTE 切到 AI-B-BACKUP |
| 想回到原来 | AI-ROUTE 切回 AI-AUTO |

## 已知限制

- TapFog 美国节点不支持 OpenAI API（ChatGPT Web 正常）
- 一元机场部分香港/日本节点不稳定
- 切换后已打开的页面需刷新（WebSocket 不自动迁移）

## 文件说明

```
├─ candidate/
│  ├─ openai-dual-failover-mobile.template.yaml  ← 通用配置（填 token 即用）
│  ├─ sUF0900ctoYK.template.js                   ← Clash Verge Rev 扩展脚本
│  └─ HOW_TO_COPY.md                             ← 详细复制说明
├─ scripts/                                      ← 沙箱测试脚本
├─ BUILD_REPORT.md                               ← 构建报告
└─ ACTIVATE_LATER.md                             ← 启用说明
```
