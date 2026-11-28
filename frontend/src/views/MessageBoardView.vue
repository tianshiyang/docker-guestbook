<script setup lang="ts">
import { ElMessage } from 'element-plus'
import { computed, onMounted, reactive, ref } from 'vue'

import { createMessage, getVisitCount, listMessages } from '../api/message'
import { listUsers } from '../api/user'
import type { MessageVO } from '../types/message'
import type { UserVO } from '../types/user'

const messages = ref<MessageVO[]>([])
const users = ref<UserVO[]>([])
const visitCount = ref(0)
const loading = ref(false)
const submitting = ref(false)
const formRef = ref()

const form = reactive({
  user_id: undefined as number | undefined,
  content: '',
})

const rules = {
  user_id: [{ required: true, message: '请选择作者', trigger: 'change' }],
  content: [
    { required: true, message: '请输入留言内容', trigger: 'blur' },
    { max: 500, message: '留言最多 500 个字符', trigger: 'blur' },
  ],
}

const noUsers = computed(() => users.value.length === 0)

/** 加载用户下拉选项 */
async function loadUsers(): Promise<void> {
  try {
    users.value = await listUsers()
  } catch (error) {
    ElMessage.error((error as Error).message)
  }
}

/** 加载留言列表 */
async function loadMessages(): Promise<void> {
  loading.value = true
  try {
    const [list, count] = await Promise.all([listMessages(), getVisitCount()])
    messages.value = list
    visitCount.value = count
  } catch (error) {
    ElMessage.error((error as Error).message)
  } finally {
    loading.value = false
  }
}

/** 提交发表留言 */
async function handleSubmit(): Promise<void> {
  const content = form.content.trim()
  if (!form.user_id) {
    ElMessage.warning('请选择作者')
    return
  }
  if (!content) {
    ElMessage.warning('请输入留言内容')
    return
  }

  submitting.value = true
  try {
    await createMessage(form.user_id, content)
    ElMessage.success('发表成功')
    form.content = ''
    formRef.value?.clearValidate()
    await loadMessages()
  } catch (error) {
    ElMessage.error((error as Error).message)
  } finally {
    submitting.value = false
  }
}

onMounted(() => {
  loadUsers()
  loadMessages()
})
</script>

<template>
  <div class="page">
    <el-card shadow="never">
      <template #header>
        <span class="card-title">发表留言</span>
      </template>

      <el-alert
        v-if="noUsers"
        title="还没有用户，请先到「用户管理」创建一个"
        type="info"
        :closable="false"
        show-icon
        style="margin-bottom: 16px"
      />

      <el-form ref="formRef" :model="form" :rules="rules" label-width="72px" @submit.prevent="handleSubmit">
        <el-form-item label="作者" prop="user_id">
          <el-select v-model="form.user_id" placeholder="请选择作者" style="width: 240px">
            <el-option v-for="user in users" :key="user.id" :label="user.username" :value="user.id" />
          </el-select>
        </el-form-item>
        <el-form-item label="内容" prop="content">
          <el-input
            v-model="form.content"
            type="textarea"
            :rows="3"
            maxlength="500"
            show-word-limit
            placeholder="说点什么吧"
          />
        </el-form-item>
        <el-form-item>
          <el-button type="primary" :loading="submitting" :disabled="noUsers" @click="handleSubmit">
            发表
          </el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <el-card shadow="never">
      <template #header>
        <div class="table-header">
          <span class="card-title">
            留言列表
            <el-tag type="info" size="small" effect="plain" style="margin-left: 8px">
              被访问 {{ visitCount }} 次
            </el-tag>
          </span>
          <el-button text :loading="loading" @click="loadMessages">
            <el-icon style="margin-right: 6px"><Refresh /></el-icon>
            刷新
          </el-button>
        </div>
      </template>

      <el-timeline v-if="messages.length" v-loading="loading" style="padding-left: 4px">
        <el-timeline-item v-for="message in messages" :key="message.id" :timestamp="'#' + message.id" placement="top">
          <div class="message">
            <span class="message-author">{{ message.username }}</span>
            <span class="message-content">{{ message.content }}</span>
          </div>
        </el-timeline-item>
      </el-timeline>
      <el-empty v-else-if="!loading" description="还没有留言，来发第一条吧" :image-size="80" />
    </el-card>
  </div>
</template>

<style scoped>
.page {
  max-width: 760px;
  margin: 0 auto;
  padding: 32px 16px;
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.card-title {
  font-weight: 600;
}

.table-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.message {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.message-author {
  font-weight: 600;
  color: #409eff;
}

.message-content {
  white-space: pre-wrap;
  word-break: break-word;
  line-height: 1.6;
}
</style>
