<template>
  <div class="api-config">
    <el-card class="config-card">
      <template #header>
        <div class="card-header">
          <span>API配置</span>
          <el-tag :type="isApiConfigured ? 'success' : 'danger'" size="small">
            {{ isApiConfigured ? '已配置' : '未配置' }}
          </el-tag>
        </div>
      </template>

      <!-- 主要内容区域 - 左右分栏 -->
      <div class="config-main-content">
        <!-- 左侧：配置说明 -->
        <div class="config-tips-panel">
          <div class="config-tips">
            <h4>⚙️ API配置</h4>
            <div class="tips-content">
              <p>支持openai格式API，可配置任意兼容的API服务。</p>

              <div class="params-info">
                <h5>参数说明：</h5>
                <ul>
                  <li><strong>API地址</strong> - 您的API服务地址</li>
                  <li><strong>API密钥</strong> - 身份验证密钥</li>
                  <li><strong>模型选择</strong> - 如果没有想要的模型，支持自定义模型</li>
                  <li><strong>Token限制</strong> - 控制生成长度</li>
                  <li><strong>创造性</strong> - 0保守，1创新</li>
                </ul>
              </div>

              <div class="supported-apis">
                <h5>特殊说明：</h5>
                <ul>
                  <li>openai格式api是大模型通用格式，支持所有大模型</li>
                  <li>支持本地部署大模型，如ollama、llmstudio等，自行学习怎么获取openai格式api</li>
                </ul>
              </div>

              <div class="usage-steps">
                <h5>使用教程：</h5>
                <ol>
                  <li><a href="https://www.bilibili.com/video/BV1keKgzaER2" target="_blank">API配置教程</a></li>
                  <li><a href="https://www.bilibili.com/video/BV1AYKgzAEne" target="_blank">本地部署及线上部署教程</a></li>
                </ol>
              </div>

              <div class="tips-note">
                <p>💡 建议先测试连接再保存配置</p>
              </div>
            </div>
          </div>
        </div>

        <!-- 右侧：配置表单 -->
        <div class="config-form-panel">
          <div class="custom-config">
            <el-alert
              title="API配置"
              type="info"
              :closable="false"
              show-icon
            >
              <template #default>
                配置您的API服务地址和模型参数。
              </template>
            </el-alert>

            <el-form :model="customForm" label-width="80px" size="small" class="config-form">
              <el-form-item label="API密钥" required>
                <el-input
                  v-model="customForm.apiKey"
                  type="password"
                  placeholder="请输入API密钥"
                  show-password
                  clearable
                />
              </el-form-item>

              <el-form-item label="API地址" required>
                <el-input
                  v-model="customForm.baseURL"
                  placeholder="https://api.kegeai.top/v1"
                  clearable
                />
              </el-form-item>

              <el-form-item label="模型选择">
                <el-select
                  v-model="customForm.selectedModel"
                  placeholder="选择模型"
                  filterable
                  allow-create
                >
                  <el-option
                    v-for="model in availableModels"
                    :key="model.id"
                    :label="model.name"
                    :value="model.id"
                  >
                    <span>{{ model.name }}</span>
                    <span style="float: right; color: #8492a6; font-size: 12px">
                      {{ model.description }}
                    </span>
                  </el-option>
                </el-select>
              </el-form-item>

              <el-form-item label="自定义模型">
                <div class="custom-model-input">
                  <el-input
                    v-model="customModelInput"
                    placeholder="输入自定义模型名称"
                    @keyup.enter="addCustomModel"
                  />
                  <el-button @click="addCustomModel" type="primary" size="small">添加</el-button>
                </div>
                <div v-if="customModels.length > 0" class="custom-models-list">
                  <el-tag
                    v-for="model in customModels"
                    :key="model.id"
                    closable
                    @close="removeCustomModel(model.id)"
                    size="small"
                    style="margin-right: 8px; margin-bottom: 4px;"
                  >
                    {{ model.name }}
                  </el-tag>
                </div>
              </el-form-item>

              <el-form-item label="最大Token">
                <div class="max-tokens-control">
                  <el-checkbox v-model="customForm.unlimitedTokens" @change="handleUnlimitedTokensChange">
                    无限制Token
                  </el-checkbox>
                  <el-input-number
                    v-if="!customForm.unlimitedTokens"
                    v-model="customForm.maxTokens"
                    :min="1"
                    :max="10000000"
                    :step="1000"
                    style="width: 100%"
                  />
                </div>
              </el-form-item>

              <el-form-item label="创造性">
                <el-slider
                  v-model="customForm.temperature"
                  :min="0"
                  :max="1"
                  :step="0.1"
                  :format-tooltip="formatTemperature"
                  show-tooltip
                />
              </el-form-item>

              <el-form-item>
                <el-button type="primary" @click="saveConfig" :loading="validating">
                  {{ validating ? '验证中...' : '保存配置' }}
                </el-button>
                <el-button @click="testConnection" :loading="validating">
                  测试连接
                </el-button>
                <el-button @click="resetConfig">重置</el-button>
              </el-form-item>
            </el-form>
          </div>
        </div>
      </div>
    </el-card>
  </div>
</template>

<script setup>
import { ref, reactive, computed, onMounted } from 'vue'
import { ElMessage } from 'element-plus'
import { useNovelStore } from '../stores/novel.js'
import apiService from '../services/api.js'

const store = useNovelStore()
const validating = ref(false)
const customModelInput = ref('')
const customModels = ref([])

// 自定义配置
const customForm = reactive({
  apiKey: '',
  baseURL: 'https://api.kegeai.top/v1',
  selectedModel: 'gpt-3.5-turbo',
  maxTokens: 2000000,
  unlimitedTokens: false,
  temperature: 0.7
})

// 自定义配置可选模型
const defaultModels = [
  {
    id: 'deepseek-reasoner',
    name: 'deepseek-r1',
    description: 'deepseek-r1'
  },
  {
    id: 'deepseek-chat',
    name: 'deepseek-v3',
    description: 'deepseek-v3'
  },
  {
    id: 'claude-3.7-sonnet',
    name: 'claude-3.7-sonnet',
    description: 'claude-3.7-sonnet'
  },
  {
    id: 'claude-4-sonnet',
    name: 'claude-4-sonnet',
    description: 'claude-4-sonnet'
  },
  {
    id: 'gemini-2.5-pro-preview-05-06',
    name: 'gemini-2.5-pro-preview-05-06',
    description: 'gemini-2.5-pro-preview-05-06'
  }
]

const availableModels = computed(() => {
  return [...defaultModels, ...customModels.value]
})

const isApiConfigured = computed(() => store.isApiConfigured)

const formatTemperature = (value) => {
  if (value <= 0.3) return '保守'
  if (value <= 0.7) return '平衡'
  return '创新'
}

// 自定义配置相关方法
const handleUnlimitedTokensChange = () => {
  if (customForm.unlimitedTokens) {
    customForm.maxTokens = null
  } else {
    customForm.maxTokens = 2000000
  }
}

const addCustomModel = () => {
  const modelName = customModelInput.value.trim()
  if (!modelName) return

  const exists = availableModels.value.some(model => model.id === modelName)
  if (exists) {
    ElMessage.warning('该模型已存在')
    return
  }

  customModels.value.push({
    id: modelName,
    name: modelName,
    description: '自定义模型'
  })

  customModelInput.value = ''
  ElMessage.success('自定义模型添加成功')
  saveCustomModels()
}

const removeCustomModel = (modelId) => {
  const index = customModels.value.findIndex(model => model.id === modelId)
  if (index > -1) {
    customModels.value.splice(index, 1)

    if (customForm.selectedModel === modelId) {
      customForm.selectedModel = 'gpt-3.5-turbo'
    }

    ElMessage.success('自定义模型删除成功')
    saveCustomModels()
  }
}

const saveCustomModels = () => {
  localStorage.setItem('customModels', JSON.stringify(customModels.value))
}

const loadCustomModels = () => {
  const saved = localStorage.getItem('customModels')
  if (saved) {
    try {
      customModels.value = JSON.parse(saved)
    } catch (error) {
      console.error('加载自定义模型失败:', error)
    }
  }
}

const saveConfig = async () => {
  if (!customForm.apiKey) {
    ElMessage.warning('请输入API密钥')
    return
  }

  validating.value = true
  try {
    // 使用新的store API
    store.updateApiConfig(customForm)
    const isValid = await store.validateApiKey()

    if (isValid) {
      ElMessage.success('配置保存成功')
      localStorage.setItem('customApiConfig', JSON.stringify(customForm))
    } else {
      ElMessage.error('API密钥验证失败，请检查配置')
    }
  } catch (error) {
    ElMessage.error('配置保存失败：' + error.message)
  } finally {
    validating.value = false
  }
}

const testConnection = async () => {
  if (!customForm.apiKey) {
    ElMessage.warning('请先输入API密钥')
    return
  }

  validating.value = true
  try {
    // 使用新的store API进行测试
    store.updateApiConfig(customForm)
    const isValid = await store.validateApiKey()

    if (isValid) {
      ElMessage.success('连接测试成功')
    } else {
      ElMessage.error('连接测试失败')
    }
  } catch (error) {
    ElMessage.error('连接测试失败：' + error.message)
  } finally {
    validating.value = false
  }
}

const resetConfig = () => {
  Object.assign(customForm, {
    apiKey: '',
    baseURL: 'https://api.kegeai.top/v1',
    selectedModel: 'gpt-3.5-turbo',
    maxTokens: 2000000,
    unlimitedTokens: false,
    temperature: 0.7
  })
  localStorage.removeItem('customApiConfig')
  ElMessage.success('配置已重置')
}

// 加载保存的配置
const loadSavedConfig = () => {
  // 加载自定义配置
  const savedCustom = localStorage.getItem('customApiConfig')
  if (savedCustom) {
    try {
      const config = JSON.parse(savedCustom)
      if (config.unlimitedTokens === undefined) {
        config.unlimitedTokens = config.maxTokens === null
      }
      Object.assign(customForm, config)
    } catch (error) {
      console.error('加载配置失败:', error)
    }
  }

  // 应用配置到store
  store.updateApiConfig(customForm)
}

onMounted(() => {
  loadCustomModels()
  loadSavedConfig()
})
</script>

<style scoped>
.api-config {
  padding: 20px;
  max-width: 100%;
}

.config-card {
  max-width: 1600px;
  margin: 0 auto;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

/* 主要内容区域 - 左右分栏布局 */
.config-main-content {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 32px;
  align-items: start;
}

/* 左侧配置说明面板 */
.config-tips-panel {
  min-height: 400px;
}

.config-tips {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  padding: 24px;
  border-radius: 12px;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
}

.config-tips h4 {
  margin: 0 0 16px 0;
  font-size: 20px;
  font-weight: 600;
}

.tips-content {
  font-size: 14px;
  line-height: 1.6;
}

.tips-content p {
  margin: 0 0 16px 0;
}

.tips-content h5 {
  margin: 16px 0 8px 0;
  font-size: 16px;
  font-weight: 600;
}

.tips-content ul,
.tips-content ol {
  margin: 8px 0;
  padding-left: 20px;
}

.tips-content li {
  margin: 6px 0;
}

.tips-content a {
  color: #fff;
  text-decoration: underline;
}

.tips-content a:hover {
  opacity: 0.8;
}

.params-info,
.supported-apis,
.usage-steps {
  margin-bottom: 16px;
}

.tips-note {
  margin-top: 16px;
  padding: 12px;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 8px;
  border-left: 4px solid #ffd700;
}

.tips-note p {
  margin: 0;
  font-weight: 500;
}

/* 右侧配置表单面板 */
.config-form-panel {
  background: #f8f9fa;
  padding: 24px;
  border-radius: 12px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05);
}

.config-form {
  margin-top: 20px;
}

.form-tip {
  font-size: 12px;
  color: #909399;
  margin-top: 4px;
}

.custom-model-input {
  display: flex;
  gap: 8px;
}

.custom-models-list {
  margin-top: 8px;
}

.max-tokens-control {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

/* 响应式布局 */
@media (max-width: 1200px) {
  .config-main-content {
    grid-template-columns: 1fr;
  }

  .config-tips-panel {
    min-height: auto;
  }
}
</style>
