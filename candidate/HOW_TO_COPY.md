# 复制到另一台电脑 / 安卓手机

两个平台都用同一个文件：`candidate/openai-dual-failover-mobile.yaml`

---

## 安卓手机（Clash Meta for Android）

1. 把 `openai-dual-failover-mobile.yaml` 传到手机（微信/AirDroid/数据线都行）
2. 打开 CMFA → 点右上角 **+** → 选 **文件**
3. 选中传过去的 yaml 文件 → 导入
4. 回到首页，**长按**新导入的配置 → **设为选中**
5. 点连接按钮

完成。ChatGPT 自动走一元机场，挂了切 TapFog。

> ⚠️ 如果一元机场订阅在国内被墙打不开，第一次更新订阅时先进 CMFA → 长按暂未激活的旧配置 → 点 **通过代理更新**，让一元机场通过 TapFog 拉取。

---

## 另一台 Windows 电脑

### 方式一：跟这台一样（推荐）

1. 装好 Clash Verge Rev
2. 先导入"一元机场"和"TapFog"两个订阅 URL（跟这台电脑一样）
3. 确保当前激活的是"一元机场"
4. 把 `candidate/sUF0900ctoYK.js` 复制到新电脑的 Clash Verge Rev profiles 目录
5. 在 Clash Verge Rev 中右键"一元机场" → 编辑扩展脚本 → 粘贴内容 → 点 🔥 启用

### 方式二：导入独立配置

1. 装好 Clash Verge Rev
2. 导入 `openai-dual-failover-mobile.yaml` 作为本地配置
3. 设为当前配置

---

## 如果要改订阅地址

两个订阅 URL 分别在 config 的这个位置：

```yaml
proxy-providers:
  yiyuan:
    url: "https://...一元机场订阅地址..."
  tapfog:
    url: "http://...TapFog 订阅地址..."
```

替换成你最新的订阅链接就行（在各自机场网站后台能找到）。
