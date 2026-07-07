# BUILD_REPORT — OpenAI 双订阅自动降级方案

**构建时间**: 2026-07-07 10:07 - 10:28
**状态**: ✅ 已构建，未启用
**版本**: v1.0

---

## 构建状态

| 项目 | 状态 |
|------|------|
| 当前激活配置 | RbMJTYrXEte2（一元机场），未切换 ✅ |
| 当前代理组 | 未修改 ✅ |
| TUN | 未修改（关闭） ✅ |
| 系统代理 | 未修改（关闭） ✅ |
| Clash Verge 进程 | PID 15276，未重启 ✅ |
| 候选方案 | 未绑定、未启用 ✅ |

---

## 订阅识别

| 角色 | 订阅 | UID | 节点数 |
|------|------|-----|--------|
| 主订阅 A | 一元机场 | RbMJTYrXEte2 | 18 有效 (18 vless xhttp) |
| 备用订阅 B | TapFog | RuX8k9kqYIOp | 12 有效 (12 trojan) |

**判定依据**: 当前 Clash Verge Rev 激活的 Remote 配置为"一元机场"。

---

## 实施结果

### 选择方式：独立 Mihomo 配置（方式 2）

**选择原因**:
1. Clash Verge Rev v1.7.x 将 `prepend-rules` 移至可视化编辑器，扩展配置 YAML 无法插入规则
2. 扩展脚本可编程修改 config，但沙箱测试需独立运行，独立配置更可靠
3. 独立配置可在不绑定任何 Profile 的情况下完成完整验证
4. 后续可通过扩展脚本等效实现在 Clash Verge Rev 中启用

### 代理组结构

```
AI-ROUTE (select)
├─ AI-AUTO (fallback) ← 默认
│  ├─ AI-A-PRIMARY (fallback) ← 一元机场节点
│  └─ AI-B-BACKUP (fallback) ← TapFog 节点
├─ AI-A-PRIMARY (直接选 A)
├─ AI-B-BACKUP (直接选 B)
└─ DIRECT
```

### 节点筛选摘要

**一元机场 (AI-A-PRIMARY)**:
- 18 个 vless+xhttp 节点（过滤掉 2 个信息节点）
- 健康: 🇯🇵日本 01,06,09,10 + 🇺🇸美国 01-04 (8/18 在线)
- 不健康: 🇭🇰香港 01-04 + 🇯🇵日本 02-05,07-08
- 当前优选: A | 🇯🇵日本 01 | 高级专线 (gstatic=126ms, chatgpt=756ms)

**TapFog (AI-B-BACKUP)**:
- 12 个 trojan 节点（过滤掉 4 个信息节点）
- 全部在线 (12/12)
- 当前优选: B | Bronze-香港-BGP-01 (gstatic=83ms, chatgpt=97ms)

### OpenAI 规则范围

- 约 30 条规则覆盖 chatgpt.com / openai.com / oaistatic.com 等官方全部推荐域名
- 规则插入在 GEOIP CN 和 MATCH 之前
- 手动可选: AI-ROUTE / AI-AUTO / AI-A-PRIMARY / AI-B-BACKUP / DIRECT

---

## 沙箱验证

| 验证项 | 结果 |
|--------|:---:|
| Mihomo 配置校验 | ✅ |
| 一元机场 Provider 加载 | ✅ 18 nodes |
| TapFog Provider 加载 | ✅ 12 nodes |
| A 优先路由 (AI-AUTO → A-PRIMARY) | ✅ |
| B 备用路由 (手动切换) | ✅ |
| ChatGPT HTTPS 可达 (A侧) | ✅ 200 |
| OpenAI API 可达 (A侧) | ✅ 401 |
| ChatGPT HTTPS 可达 (B侧) | ✅ 200 |
| 国内直连不泄漏 | ⚠️ 沙箱 MATCH=AI-ROUTE（测试模式） |
| 主备自动切换故障注入 | ⚠️ 未执行（需停止沙箱修改配置） |

### 已知限制

1. **TapFog 不支持 OpenAI API**: 美国节点返回 "unsupported_country"（ChatGPT Web 正常）
2. **一元机场节点波动**: 香港节点全部不可用，日本节点 50% 可用
3. **主备自动切换**: 静态结构验证通过，动态故障注入因沙箱限制未执行
4. **Group health check**: Mihomo 的 proxy-group url check 对 `use` provider 节点有局限性，实际路由选择依赖连接超时 fallback

---

## 交付物

```
OpenAI-Dual-Failover-一元机场-TapFog/
├─ candidate/
│  ├─ openai-dual-failover.yaml    # 独立 Mihomo 配置
│  └─ README.md                    # 配置说明
├─ sandbox/
│  ├─ sandbox-config.yaml          # 沙箱测试用拷贝
│  └─ TEST_LOG.md                  # 测试日志摘要
├─ scripts/
│  ├─ VALIDATE.ps1                 # 配置语法校验
│  ├─ SANDBOX_START.ps1            # 启动沙箱
│  ├─ SANDBOX_TEST.ps1             # 运行测试
│  └─ SANDBOX_STOP.ps1             # 停止沙箱
├─ CURRENT_STATE_BEFORE.md         # 操作前状态
├─ CURRENT_STATE_BEFORE.json
├─ CURRENT_STATE_AFTER.json        # 操作后状态（无变化）
├─ CURRENT_STATE_DIFF.md           # 前后对比
├─ BUILD_REPORT.md                 # 本报告
├─ ACTIVATE_LATER.md               # 后续手动启用说明
└─ ROLLBACK.md                     # 回滚方案
```

备份目录: `E:\Hermes\ClashVerge_Backup_20260707_100742\`

---

## 后续建议

1. **节点筛选优化**: 手动测试后可在 AI-A-PRIMARY 的 `filter` 中进一步缩小范围至仅日本+美国节点
2. **改善 B 侧 API 支持**: 如 TapFog 有非美国节点（如日本），优先选择这些节点避免 OpenAI API 地域限制
3. **动态故障测试**: 启用后可通过临时修改 AI-A-PRIMARY 的 health check URL 为无效地址来验证自动切换
4. **扩展脚本版本**: 如需集成到 Clash Verge Rev 中，可将配置逻辑转为 JavaScript 扩展脚本

---

本轮未切换、未绑定、未启用任何新代理配置，也未重启当前 Clash Verge / Mihomo。候选方案已停在等待用户确认状态。
