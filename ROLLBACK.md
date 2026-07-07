# 回滚文档 — OpenAI 双订阅自动降级方案

**创建时间**: 2026-07-07

## 回滚范围

本方案为 BUILD_ONLY 模式，所有产物均为独立文件，不涉及现有系统的任何修改。回滚即删除新建目录。

## 新建文件清单

| 路径 | 说明 |
|------|------|
| E:\Hermes\ClashVerge_OpenAI_Failover\ | 全部交付目录 |
| E:\Hermes\ClashVerge_Backup_20260707_100742\ | 备份目录 |

## 回滚步骤

### 方式一：完全删除（推荐）

```powershell
# 删除交付目录
Remove-Item -Recurse -Force "E:\Hermes\ClashVerge_OpenAI_Failover"

# 删除备份（如不再需要）
Remove-Item -Recurse -Force "E:\Hermes\ClashVerge_Backup_20260707_100742"
```

### 方式二：保留备份，仅删除交付目录

```powershell
Remove-Item -Recurse -Force "E:\Hermes\ClashVerge_OpenAI_Failover"
```

## 未修改项确认

- ✅ Clash Verge Rev 安装目录：无改动
- ✅ Clash Verge Rev 配置目录：无改动
- ✅ 当前激活 Profile：未切换
- ✅ 当前代理配置：未修改
- ✅ 系统代理/TUN/Service Mode：未修改
- ✅ Windows 注册表/路由/防火墙：未修改
- ✅ Mihomo 内核：未替换

## 紧急恢复

如果未来启用后出现问题：

1. 在 Clash Verge Rev 中禁用/删除"OpenAI-Dual-Failover"相关扩展
2. 切换回原 Profile（一元机场）
3. 如需完全清理，执行方式一的删除命令
