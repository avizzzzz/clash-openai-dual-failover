# 候选配置说明

## openai-dual-failover.yaml

独立的 Mihomo 配置文件，包含双订阅自动降级的完整配置。

### 架构

```
ChatGPT / Codex / OpenAI 流量
            ↓
         AI-ROUTE (select)
            ↓
          AI-AUTO (fallback)
       ┌────┴────┐
       ↓         ↓
AI-A-PRIMARY  AI-B-BACKUP
 (一元机场)     (TapFog)
```

### 端口

| 端口 | 用途 |
|------|------|
| 18970 | mixed-port（HTTP/SOCKS 代理） |
| 18971 | SOCKS5 端口 |
| 18972 | HTTP 端口 |
| 19097 | external-controller（API） |

### 规则覆盖

OpenAI 专用域名（约 30 条规则）插入在最前，命中 AI-ROUTE。其他流量（国内直连、GEOIP CN）沿用当前主配置逻辑。

### 节点筛选

- 一元机场：排除信息节点，filter: 日本/新加坡/美国/韩国/台湾/香港
- TapFog：排除流量/到期/套餐/域名信息节点，filter: 日本/新加坡/美国/韩国/台湾/香港

### 健康检查

- Provider 级：gstatic.com/generate_204（基础连通性）
- Group 级：chatgpt.com/cdn-cgi/trace（OpenAI 可达性）
- 间隔：120 秒
- 超时：5 秒

### 已知限制

- group 级 health check（url）对 `use` provider 的节点不完全生效
- 实际路由选择依赖 provider 级 health check + 连接超时 fallback
- 一元机场 VLESS xhttp 节点部分不稳定
- TapFog 美国节点不支持 OpenAI API（仅 ChatGPT Web 可用）
