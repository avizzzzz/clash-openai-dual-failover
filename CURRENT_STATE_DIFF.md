# CURRENT_STATE_DIFF.md — 前后状态对比

**对比时间**: 2026-07-07 10:07 → 10:25

## 结论：无变化 ✅

| 项目 | Before | After | 状态 |
|------|--------|-------|------|
| 激活 Profile UID | RbMJTYrXEte2 | RbMJTYrXEte2 | 未变化 ✅ |
| 激活 Profile 名称 | 一元机场 | 一元机场 | 未变化 ✅ |
| 运行模式 | rule | rule | 未变化 ✅ |
| TUN | 关闭 | 关闭 | 未变化 ✅ |
| 系统代理 | 关闭 | 关闭 | 未变化 ✅ |
| Service Mode | 关闭 | 关闭 | 未变化 ✅ |
| Clash Verge PID | 15276 | 15276 | 未重启 ✅ |
| mixed-port | 7897 | 7897 | 未变化 ✅ |
| config.yaml SHA256 | 995b9d6c... | 995b9d6c... | 未变化 ✅ |
| verge.yaml SHA256 | b432c4ea... | b432c4ea... | 未变化 ✅ |
| dns_config.yaml SHA256 | 0622223d... | 0622223d... | 未变化 ✅ |
| profiles.yaml SHA256 | 99cf9729... | 99cf9729... | 未变化 ✅ |

## 本轮操作概要

- 只读侦察：读取了 system info、Clash Verge Rev 配置、订阅数据
- 备份：复制了 12/18 个关键文件到 E:\Hermes\ClashVerge_Backup_20260707_100742\
- 配置文件（sandbox/mihomo/test-script）：全部新建在 E:\Hermes\ClashVerge_OpenAI_Failover\ 下
- 沙箱测试：独立 Mihomo 进程（PID 7656，端口 18970/19097），已停止
- 候选配置文件：未绑定、未启用 ✅
- Clash Verge 主进程：未重启 ✅
- 当前代理配置：未切换 ✅
