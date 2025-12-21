# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 项目概述

91写作 - 基于 Vue 3 的 AI 智能小说创作工具，纯前端应用，数据存储在 localStorage。

**技术栈**: Vue 3.3.8 (Composition API) + Element Plus 2.4.2 + Pinia 2.1.7 + Vite 4.5.0

## 开发命令

```bash
# 安装依赖（推荐使用 pnpm）
pnpm install

# 启动开发服务器（端口 7520）
pnpm dev

# 构建生产版本
pnpm build

# 预览生产构建
pnpm preview

# 代码检查和修复
pnpm lint
```

## Docker 部署

```bash
# 开发环境
docker-compose --profile dev up

# 生产环境
docker-compose --profile prod up -d

# 使用外部 nginx
docker-compose --profile external-nginx up -d
```

## 核心架构

### 状态管理 (Pinia)

**主 Store**: `src/stores/novel.js` - 单一 Store 管理所有状态

核心状态分组：
- **小说内容**: currentNovel, generatedContent, outline, chapters
- **AI 配置**: officialApiConfig, customApiConfig, currentConfigType
- **写作工具**: characters, worldSettings, corpus
- **UI 状态**: isGenerating, isApiConfigured, articleStats

### API 服务层

**核心服务**: `src/services/api.js` - 封装所有 AI API 调用
- 支持 OpenAI 格式的 API（GPT、Claude、Gemini、DeepSeek 等）
- 流式响应处理
- 自动 token 计费（通过 `billing.js`）

**配置双轨制**:
- `officialApiConfig`: 官方 API (https://ai.91hub.vip/v1)，baseURL 不可变
- `customApiConfig`: 自定义 API，完全可配置

### 数据持久化

所有数据存储在 `localStorage`：
- 小说数据、提示词库、类型设置、API 配置
- 无后端，无云同步
- 导入/导出功能在设置页面

### 路由结构

`src/router/index.js` - 主要路由：
- `/` - 首页仪表盘
- `/editor` - 小说编辑器（富文本 + AI 续写/润色）
- `/short-story` - 短文创作
- `/tools` - 智能工具库（10+ 工具）
- `/prompts` - 提示词库管理
- `/settings` - 系统设置

## 关键设计模式

### 1. 流式 AI 响应

所有 AI 生成功能使用流式 API：
```javascript
await apiService.generateTextStream(prompt, options, (chunk, fullContent) => {
  // 实时更新 UI
})
```

### 2. 配置类型切换

通过 `currentConfigType` 在官方/自定义 API 间切换：
```javascript
switchConfigType('official' | 'custom')
getCurrentApiConfig() // 返回当前活动配置
```

### 3. 组件自动导入

使用 `unplugin-auto-import` 和 `unplugin-vue-components`：
- Vue API 自动导入（ref, computed, watch 等）
- Element Plus 组件按需导入
- 无需手动 import

## 重要约定

### API 调用规范
- 所有 AI 调用必须检查 `isApiConfigured`
- 使用 `billingService` 记录 token 消耗
- 错误处理使用 `ElMessage` 提示用户

### 数据结构
- 章节状态：`draft`（草稿）、`completed`（完成）、`published`（发表）
- ID 生成：使用 `Date.now() + Math.random()` 避免冲突

### 编辑器
- 使用 `@wangeditor/editor` 富文本编辑器
- HTML 内容存储，统计时需 `.replace(/<[^>]*>/g, '')` 去除标签

## 常见任务

### 添加新的 AI 功能
1. 在 `src/services/api.js` 添加 API 方法
2. 在 `src/stores/novel.js` 添加状态和 action
3. 在组件中调用 store 方法
4. 使用 `billingService.recordUsage()` 记录消耗

### 修改 API 配置
- 官方配置：只能修改 apiKey、model、temperature
- 自定义配置：所有字段可修改
- 配置保存在 `localStorage`，键名：`officialApiConfig` / `customApiConfig`

### 调试流式响应
检查 `src/services/api.js` 中的 `fetch` 调用和 `ReadableStream` 处理逻辑。

## 项目特点

- **纯前端**：无后端依赖，所有数据本地存储
- **AI 中立**：支持任何 OpenAI 格式 API
- **模块化**：Store、Service、Component 清晰分层
- **流式优先**：所有 AI 生成使用流式响应提升体验
