# CURRENT_STATE_BEFORE — Clash Verge Rev 双订阅自动降级方案

**采集时间**: 2026-07-07 10:07

## 系统信息

| 项目 | 值 |
|------|-----|
| OS | Windows 10 Pro 64-bit |
| Clash Verge Rev 安装路径 | D:\Clash Verge\clash-verge.exe |
| Clash Verge Rev 版本 | v2.x (May 20 2026 build) |
| Mihomo 内核 | Mihomo Meta v1.19.25 (May 16 2026) |
| Mihomo 路径 | D:\Clash Verge\verge-mihomo.exe |
| PID | 15276 |

## 当前运行状态

| 项目 | 值 |
|------|-----|
| 激活 Profile UID | RbMJTYrXEte2 |
| 激活 Profile 名称 | 一元机场 |
| 模式 | rule |
| mixed-port | 7897 |
| socks-port | 7898 |
| http-port | 7899 |
| external-controller | 127.0.0.1:9097 |
| TUN | 关闭 |
| 系统代理 | 关闭 |
| Service Mode | 关闭 |
| allow-lan | false |
| IPv6 | true |
| DNS | fake-ip, enabled |

## 关键文件 SHA-256

| 文件 | SHA-256 (前32位) |
|------|-------------------|
| config.yaml | 995b9d6c703229d45eb8ece7926769e0 |
| verge.yaml | b432c4ea1aa88de27f15be7cb5fdfbfb |
| dns_config.yaml | 0622223d8a48ff09f9e4d73f1131bc6a |
| profiles.yaml | 99cf9729732094019c53e5a8c1ecdbfc |

## 订阅识别

| 订阅 | UID | 类型 | 节点数 | 上次更新 |
|------|-----|------|--------|---------|
| 一元机场 (当前激活) | RbMJTYrXEte2 | remote | 20 (含2个信息节点) | 2026-07-06 |
| TapFog | RuX8k9kqYIOp | remote | 17 (含4个信息节点) | 2026-07-06 |

## 主备判定

- **主订阅 A**: 一元机场 (当前激活)
- **备用订阅 B**: TapFog
- **判定依据**: 当前激活的 Remote 配置为"一元机场"

## 已有扩展绑定

### 一元机场 (RbMJTYrXEte2)
- merge: mXQLe2a1w33T.yaml (空模板)
- script: sUF0900ctoYK.js (空模板)
- rules: r181c3uH02xI.yaml (空模板)
- proxies: pXdCmyGtGS3l.yaml (空模板)
- groups: gLy4ATTIOUBw.yaml (空模板)

### TapFog (RuX8k9kqYIOp)
- merge: m14IPS0DvQD5.yaml (空模板)
- script: s3smd3Gnju1Y.js (空模板)
- rules: rxWg2HrL4Ty8.yaml (空模板)
- proxies: phypD0yQ247x.yaml (空模板)
- groups: geGwMZiuUTTn.yaml (空模板)

### 全局扩展
- Merge.yaml (空模板, store-selected: true)
- Script.js (空模板)
