# 后续手动启用说明

**⚠️ 本轮未启用。以下步骤仅供用户确认后手动执行。**

## 前置条件

1. Clash Verge Rev 正常运行
2. "一元机场" 和 "TapFog" 两个订阅均已在 Clash Verge Rev 中配置
3. Mihomo 内核版本 ≥ v1.19.0

## 启用方式

### 方式一：作为独立 Mihomo 配置运行（推荐先测试）

1. 将 `candidate/openai-dual-failover.yaml` 中的订阅 URL 确认为最新
2. 关闭当前 Clash Verge Rev
3. 用 Mihomo 直接加载：
   ```
   verge-mihomo.exe -d <工作目录> -f openai-dual-failover.yaml
   ```
4. 配置系统代理指向 mixed-port（默认 18970）
5. 测试 ChatGPT / Codex 连通性
6. 确认无误后再切换到方式二

### 方式二：在 Clash Verge Rev 中作为扩展脚本启用

1. 打开 Clash Verge Rev
2. 右键点击"一元机场" Profile → 编辑扩展脚本
3. 将 `candidate/openai-dual-failover.js` 的内容粘贴进去
4. 确保脚本中订阅 URL 与实际一致
5. 点击右上角 🔥 按钮启用
6. 等待订阅刷新和健康检查完成
7. 测试 ChatGPT / Codex 连通性
8. 如需恢复，禁用该扩展脚本即可

## 重要提示

- TapFog 美国节点不支持 OpenAI API（返回 "unsupported_country"），ChatGPT Web 正常
- 一元机场部分节点（香港 01-04、日本 02-05,07-08）基础连通性不稳定
- 建议优先使用日本/美国节点，避免香港节点
- 健康检查间隔 120 秒，切换可能需要等待 1-2 分钟
- 已建立的 WebSocket 连接不会自动迁移，需重连
