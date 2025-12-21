# API 配置说明

## 📝 配置文件位置

`public/config_api.json`

## 🔧 配置方式

### 方式一：文件配置（推荐）

编辑 `public/config_api.json` 文件：

```json
{
  "enabled": true,
  "apiType": "custom",
  "officialApi": {
    "apiKey": "你的官方API密钥",
    "baseURL": "https://ai.91hub.vip/v1",
    "selectedModel": "claude-4-sonnet",
    "temperature": 0.7,
    "maxTokens": 2000000
  },
  "customApi": {
    "apiKey": "你的自定义API密钥",
    "baseURL": "https://api.openai.com/v1",
    "selectedModel": "gpt-4o",
    "temperature": 0.7,
    "maxTokens": 2000000
  }
}
```

**配置说明**：
- `enabled`: 是否启用文件配置（true/false）
- `apiType`: 使用哪个配置（"official" 或 "custom"）
- `apiKey`: 你的 API 密钥
- `baseURL`: API 端点地址
- `selectedModel`: 模型名称
- `temperature`: 生成温度（0-1）
- `maxTokens`: 最大 token 数

### 方式二：UI 配置

如果 `enabled: false` 或文件不存在，应用会使用 localStorage 配置（通过 UI 设置）。

## 🌐 常用 API 配置

### OpenAI 官方
```json
{
  "apiKey": "sk-...",
  "baseURL": "https://api.openai.com/v1",
  "selectedModel": "gpt-4o"
}
```

### DeepSeek
```json
{
  "apiKey": "sk-...",
  "baseURL": "https://api.deepseek.com",
  "selectedModel": "deepseek-chat"
}
```

### 通义千问（阿里云）
```json
{
  "apiKey": "sk-...",
  "baseURL": "https://dashscope.aliyuncs.com/compatible-mode/v1",
  "selectedModel": "qwen-max"
}
```

### Claude（通过中转）
```json
{
  "apiKey": "sk-...",
  "baseURL": "你的中转API地址",
  "selectedModel": "claude-sonnet-4"
}
```

## 🔄 生效方式

修改配置文件后，**刷新浏览器页面**即可生效。

## 🔒 安全提示

- 不要将包含真实 API key 的配置文件提交到 Git
- 建议将 `config_api.json` 添加到 `.gitignore`
- 生产环境建议使用环境变量或其他安全方式管理密钥
