<script setup lang="ts">
import { ref } from 'vue'

import MessageBoardView from './views/MessageBoardView.vue'
import UserManagementView from './views/UserManagementView.vue'

const activePage = ref<'board' | 'users'>('board')
</script>

<template>
  <el-container class="layout">
    <el-header class="header">
      <span class="brand">留言板</span>
      <el-menu mode="horizontal" :default-active="activePage" :ellipsis="false" @select="activePage = $event">
        <el-menu-item index="board">留言板</el-menu-item>
        <el-menu-item index="users">用户管理</el-menu-item>
      </el-menu>
    </el-header>
    <el-main>
      <MessageBoardView v-if="activePage === 'board'" />
      <UserManagementView v-else />
    </el-main>
  </el-container>
</template>

<style scoped>
.layout {
  min-height: 100vh;
}

.header {
  display: flex;
  align-items: center;
  gap: 24px;
  height: 56px;
  padding: 0 24px;
  border-bottom: 1px solid #e4e7ed;
  background-color: #fff;
}

.brand {
  font-size: 18px;
  font-weight: 700;
}

.header :deep(.el-menu) {
  border-bottom: none;
}
</style>
