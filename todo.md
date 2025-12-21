# 项目修改记录

## 2025-12-21 重大更新

### 1. 移除官方API配置，简化为单一自定义配置

**背景**：原系统支持"91写作官方API"和"自定义API配置"双轨制，为简化用户体验，统一为单一自定义配置。

**修改内容**：

#### 1.1 Store 层 (`src/stores/novel.js`)
- ✅ 删除 `officialApiConfig` 状态变量
- ✅ 删除 `currentConfigType` 状态变量（用于切换配置类型）
- ✅ 简化 `getCurrentApiConfig()` 方法，直接返回 `customApiConfig`
- ✅ 重写 `initializeApiConfig()` 方法：
  - 添加自动迁移逻辑：将旧的 `officialApiConfig` 迁移到 `customApiConfig`
  - 清理旧的 localStorage 键：`officialApiConfig`、`apiConfigType`
  - 简化为单一配置源加载
- ✅ 简化 `updateApiConfig()` 方法，移除配置类型参数和分支逻辑
- ✅ 删除 `switchConfigType()` 方法
- ✅ 更新导出列表，移除官方配置相关导出

#### 1.2 API 服务层 (`src/services/api.js`)
- ✅ 简化 `loadUserConfig()` 方法：
  - 添加相同的迁移逻辑
  - 只从 `customApiConfig` 加载
  - 移除配置类型判断逻辑
- ✅ 简化 `updateConfig()` 方法：
  - 移除配置类型判断
  - 只保存到 `customApiConfig`

#### 1.3 UI 组件 (`src/components/ApiConfig.vue`)
- ✅ 移除配置类型选择器（radio buttons）
- ✅ 移除"91写作官方API"配置说明面板
- ✅ 移除官方配置表单（约 85 行）
- ✅ 删除所有官方配置相关的变量：
  - `configType` ref
  - `officialForm` reactive
  - `officialModels` 数组
- ✅ 删除所有官方配置相关的方法：
  - `onConfigTypeChange()`
  - `saveOfficialConfig()`
  - `testOfficialConnection()`
  - `handleOfficialUnlimitedTokensChange()`
  - `openPurchaseLink()`
- ✅ 简化为单一配置表单
- ✅ 文件从 897 行减少到 527 行（减少约 370 行）

#### 1.4 Dashboard 视图 (`src/views/Dashboard.vue`)
- ✅ 简化 `getCurrentConfigType()` 方法
- ✅ 简化 `handleModelChange()` 方法，移除配置类型切换逻辑
- ✅ 简化 `initializeModelSelector()` 方法
- ✅ 更新 localStorage 监听逻辑，移除对 `apiConfigType` 和 `officialApiConfig` 的监听
- ✅ 移除"91写作官方模型"选项组
- ✅ 删除 `officialModels` computed 属性
- ✅ 简化 `getModelDisplayName()` 函数

#### 1.5 配置文件
- ✅ `public/config_api.json`：移除 `apiType` 和 `officialApi` 字段

**代码简化统计**：
- 总计移除约 **400+ 行代码**
- Store 层：约 50 行
- Service 层：约 30 行
- UI 组件：约 370 行
- Dashboard：约 30 行

**向后兼容性**：
- ✅ 自动迁移现有的 `officialApiConfig` 到 `customApiConfig`
- ✅ 清理旧的 localStorage 键
- ✅ 用户无感知升级

---

### 2. 修改默认API地址

**修改内容**：将所有自定义API配置的默认地址修改为 `https://api.kegeai.top/v1`

**修改文件**：
- ✅ `src/stores/novel.js` - customApiConfig 的默认 baseURL
- ✅ `src/components/ApiConfig.vue` - customForm 的默认 baseURL、placeholder 和重置逻辑
- ✅ `src/views/Dashboard.vue` - handleModelChange 中的默认 baseURL
- ✅ `public/config_api.json` - demo 配置的 baseURL
- ✅ `src/config/api.json` - 基础配置模板的 baseURL

---

### 3. 移除顶部官方模型选项

**修改内容**：移除 web 顶部右上角模型下拉选项中的"91写作官方模型"

**修改文件**：
- ✅ `src/views/Dashboard.vue`
  - 移除"🏢 91写作官方模型"选项组
  - 删除 `officialModels` computed 属性（包含 Claude-4 Sonnet、Claude Opus 4 等）
  - 简化 `getModelDisplayName()` 函数

---

## 预期收益

1. **代码简化**：移除约 400+ 行冗余代码
2. **维护性提升**：单一配置系统更易维护和理解
3. **用户体验**：简化配置流程，减少用户选择困扰
4. **向后兼容**：现有用户无感知迁移，配置自动转换

---

## 测试建议

### 功能测试
- [ ] 新用户（无配置）可以正常配置API
- [ ] 现有自定义配置用户配置保持不变
- [ ] 现有官方配置用户配置自动迁移
- [ ] API调用正常工作
- [ ] 配置保存和加载正常
- [ ] 模型选择功能正常

### 数据迁移测试
- [ ] 迁移逻辑正确执行
- [ ] 旧 localStorage 键被清理
- [ ] 迁移后配置可用

### UI测试
- [ ] 不再显示配置类型选择器
- [ ] 只显示自定义配置表单
- [ ] 配置说明文案更新
- [ ] 保存/测试按钮正常工作
- [ ] 顶部模型下拉只显示自定义模型

---

## 风险与缓解

**风险1：用户失去官方API访问**
- 缓解：用户可以手动配置官方API地址（如果需要）
- 官方API地址示例：`https://ai.91hub.vip/v1`

**风险2：迁移逻辑失败**
- 缓解：添加了错误处理和日志
- 迁移逻辑在多个层面执行（Store、Service）

**风险3：第三方集成依赖双配置**
- 缓解：检查外部依赖
- 提供迁移文档

---

## 后续优化建议

1. 添加 API 配置导入/导出功能
2. 优化模型列表管理（支持分组、排序）
3. 添加 API 连接状态实时监控
4. 支持多个 API 配置快速切换
5. 添加 API 使用统计和成本分析
