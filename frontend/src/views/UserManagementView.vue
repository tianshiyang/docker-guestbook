<script setup lang="ts">
import { ElMessage } from 'element-plus'
import { onMounted, reactive, ref } from 'vue'

import { createUser, listUsers } from '../api/user'
import type { UserVO } from '../types/user'

const users = ref<UserVO[]>([])
const loading = ref(false)
const submitting = ref(false)
const formRef = ref()

const form = reactive({
  username: '',
})

const rules = {
  username: [
    { required: true, message: '请输入用户名', trigger: 'blur' },
    { min: 1, max: 50, message: '用户名长度为 1 到 50 个字符', trigger: 'blur' },
  ],
}

/** 加载用户列表 */
async function loadUsers(): Promise<void> {
  loading.value = true
  try {
    users.value = await listUsers()
  } catch (error) {
    ElMessage.error((error as Error).message)
  } finally {
    loading.value = false
  }
}

/** 提交创建用户 */
async function handleSubmit(): Promise<void> {
  const username = form.username.trim()
  if (!username) {
    ElMessage.warning('请输入用户名')
    return
  }

  submitting.value = true
  try {
    await createUser(username)
    ElMessage.success('创建成功')
    form.username = ''
    formRef.value?.clearValidate()
    await loadUsers()
  } catch (error) {
    ElMessage.error((error as Error).message)
  } finally {
    submitting.value = false
  }
}

onMounted(loadUsers)
</script>

<template>
  <div class="page">
    <el-card class="form-card" shadow="never">
      <template #header>
        <span class="card-title">创建用户</span>
      </template>

      <el-form ref="formRef" :model="form" :rules="rules" inline @submit.prevent="handleSubmit">
        <el-form-item prop="username">
          <el-input
            v-model="form.username"
            placeholder="请输入用户名"
            maxlength="50"
            clearable
            style="width: 260px"
            @keyup.enter="handleSubmit"
          />
        </el-form-item>
        <el-form-item>
          <el-button type="primary" :loading="submitting" @click="handleSubmit">创建</el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <el-card shadow="never">
      <template #header>
        <div class="table-header">
          <span class="card-title">用户列表</span>
          <el-button text :loading="loading" @click="loadUsers">
            <el-icon style="margin-right: 6px"><Refresh /></el-icon>
            刷新
          </el-button>
        </div>
      </template>

      <el-table v-loading="loading" :data="users" stripe>
        <el-table-column prop="id" label="ID" width="120" />
        <el-table-column prop="username" label="用户名" />
        <template #empty>
          <el-empty description="还没有用户，先在上面创建一个" :image-size="80" />
        </template>
      </el-table>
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

@media (prefers-color-scheme: dark) {
  .page :deep(.el-card) {
    --el-card-bg-color: #1d1e1f;
  }
}
</style>
