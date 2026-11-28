import axios from 'axios'

import type { BaseResponse, UserVO } from '../types/user'

const http = axios.create({
  baseURL: '/api',
  timeout: 10000,
})

/** 请求出错时转成一句可展示的提示 */
function getMessage(error: unknown, fallback: string): string {
  if (axios.isAxiosError(error)) {
    return error.response?.data?.message || error.message || fallback
  }
  return fallback
}

/** 创建用户 */
export async function createUser(username: string): Promise<UserVO> {
  try {
    const { data } = await http.post<BaseResponse<UserVO>>('/users/create', { username })
    if (data.code !== 200) {
      throw new Error(data.message)
    }
    return data.data as UserVO
  } catch (error) {
    throw new Error(getMessage(error, '创建失败'))
  }
}

/** 查询用户列表 */
export async function listUsers(): Promise<UserVO[]> {
  try {
    const { data } = await http.get<BaseResponse<UserVO[]>>('/users/list')
    if (data.code !== 200) {
      throw new Error(data.message)
    }
    return data.data ?? []
  } catch (error) {
    throw new Error(getMessage(error, '查询失败'))
  }
}
