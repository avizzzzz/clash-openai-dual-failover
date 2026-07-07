// ============================================================
// OpenAI 双订阅自动降级 - 扩展脚本
// 绑定 Profile: 一元机场 (RbMJTYrXEte2)
// 版本: v1.0 | 日期: 2026-07-07
// 
// 功能:
//   1. 注入 TapFog 为 proxy-provider（备用订阅）
//   2. 创建 AI-ROUTE / AI-AUTO / AI-A-PRIMARY / AI-B-BACKUP 代理组
//   3. 在 MATCH 之前插入 OpenAI 专用规则
//
// 注意:
//   - 重复执行幂等（不会重复添加组和规则）
//   - 不影响其他流量的路由逻辑
//   - 需要 TapFog 订阅在 Clash Verge Rev 中已配置
// ============================================================

function main(config, profileName) {

  // ========== 1. 幂等检查：避免重复注入 ==========
  var existingGroups = config["proxy-groups"] || [];
  var alreadyInjected = existingGroups.some(function (g) {
    return g.name === "AI-ROUTE";
  });
  if (alreadyInjected) {
    return config; // 已注入，直接返回
  }

  // ========== 2. 注入 TapFog proxy-provider ==========
  config["proxy-providers"] = config["proxy-providers"] || {};
  config["proxy-providers"]["tapfog-ai"] = {
    type: "http",
    url: "http://154.17.30.144:59776/api/v1/client/subscribe?token=YOUR_TAPFOG_TOKEN",
    path: "./providers/tapfog-ai.yaml",
    interval: 3600,
    "health-check": {
      enable: true,
      url: "https://www.gstatic.com/generate_204",
      interval: 300,
      timeout: 5000,
      lazy: true
    },
    override: {
      "skip-cert-verify": true,
      "additional-prefix": "B | "
    },
    // 排除信息节点
    "exclude-filter": "(?i)(官网|到期|流量|重置|剩余|套餐|永久|域名)"
  };

  // ========== 3. 创建 AI 代理组 ==========
  var aiGroups = [
    {
      name: "AI-ROUTE",
      type: "select",
      proxies: [
        "AI-AUTO",
        "AI-A-PRIMARY",
        "AI-B-BACKUP",
        "一元机场" // 兜底：手动切回原默认组
      ]
    },
    {
      name: "AI-AUTO",
      type: "fallback",
      proxies: [
        "AI-A-PRIMARY",
        "AI-B-BACKUP"
      ],
      url: "https://chatgpt.com/cdn-cgi/trace",
      interval: 120,
      timeout: 5000,
      lazy: true
    },
    {
      name: "AI-A-PRIMARY",
      type: "fallback",
      // 从现有 proxies 中筛选（一元机场的节点）
      "include-all": true,
      filter: "(?i)(日本|新加坡|美国|韩国|台湾|香港)",
      // 排除信息节点和 TapFog 节点（B | 前缀）
      "exclude-filter": "(?i)(官网|到期|流量|重置|请立即|剩余|B \\|)",
      url: "https://chatgpt.com/cdn-cgi/trace",
      interval: 120,
      timeout: 5000,
      lazy: true
    },
    {
      name: "AI-B-BACKUP",
      type: "fallback",
      use: ["tapfog-ai"],
      filter: "(?i)(日本|新加坡|美国|韩国|台湾|香港)",
      url: "https://chatgpt.com/cdn-cgi/trace",
      interval: 120,
      timeout: 5000,
      lazy: true
    }
  ];

  // 将 AI 组插入到现有组之前（UI 中优先显示）
  config["proxy-groups"] = aiGroups.concat(existingGroups);

  // ========== 4. 插入 OpenAI 专用规则 ==========
  var openaiRules = [
    // --- ChatGPT 主体 ---
    "DOMAIN-SUFFIX,chatgpt.com,AI-ROUTE",
    "DOMAIN-SUFFIX,chat.openai.com,AI-ROUTE",
    // --- OpenAI 核心服务 ---
    "DOMAIN-SUFFIX,openai.com,AI-ROUTE",
    "DOMAIN-SUFFIX,auth.openai.com,AI-ROUTE",
    "DOMAIN-SUFFIX,auth0.openai.com,AI-ROUTE",
    "DOMAIN-SUFFIX,api.openai.com,AI-ROUTE",
    "DOMAIN-SUFFIX,platform.openai.com,AI-ROUTE",
    "DOMAIN-SUFFIX,cdn.openai.com,AI-ROUTE",
    // --- 静态资源 ---
    "DOMAIN-SUFFIX,oaistatic.com,AI-ROUTE",
    "DOMAIN-SUFFIX,oaiusercontent.com,AI-ROUTE",
    "DOMAIN-SUFFIX,openaimerge.com,AI-ROUTE",
    "DOMAIN,cdn.openaimerge.com,AI-ROUTE",
    // --- WebSocket ---
    "DOMAIN,ws.chatgpt.com,AI-ROUTE",
    // --- 第三方认证/验证 ---
    "DOMAIN,challenges.cloudflare.com,AI-ROUTE",
    "DOMAIN-SUFFIX,workos.com,AI-ROUTE",
    "DOMAIN,cdn.workos.com,AI-ROUTE",
    "DOMAIN,images.workoscdn.com,AI-ROUTE",
    "DOMAIN,workos.imgix.net,AI-ROUTE",
    "DOMAIN,forwarder.workos.com,AI-ROUTE",
    "DOMAIN,setup.workos.com,AI-ROUTE",
    // --- 分析/错误上报 ---
    "DOMAIN-SUFFIX,oaistatsig.com,AI-ROUTE",
    "DOMAIN,o207216.ingest.sentry.io,AI-ROUTE",
    "DOMAIN,o33249.ingest.sentry.io,AI-ROUTE",
    "DOMAIN,rum.browser-intake-datadoghq.com,AI-ROUTE",
    // --- 邮件/客服 ---
    "DOMAIN-SUFFIX,ct.sendgrid.net,AI-ROUTE",
    "DOMAIN-SUFFIX,intercom.io,AI-ROUTE",
    "DOMAIN-SUFFIX,intercomcdn.com,AI-ROUTE",
    "DOMAIN,js.intercomcdn.com,AI-ROUTE",
    // --- 支付 ---
    "DOMAIN,js.stripe.com,AI-ROUTE",
    // --- Apple 登录 ---
    "DOMAIN,android.chat.openai.com,AI-ROUTE",
    "DOMAIN,ios.chat.openai.com,AI-ROUTE",
    "DOMAIN,desktop.chat.openai.com,AI-ROUTE",
    "DOMAIN,tcr9i.chat.openai.com,AI-ROUTE",
    // --- 其他 ---
    "DOMAIN,setup.auth.openai.com,AI-ROUTE",
    "DOMAIN,humb.apple.com,AI-ROUTE"
  ];

  var existingRules = config.rules || [];
  // 找到 MATCH 和 GEOIP,CN 的位置，在它们之前插入
  // 简化处理：直接在最前面插入
  config.rules = openaiRules.concat(existingRules);

  return config;
}
