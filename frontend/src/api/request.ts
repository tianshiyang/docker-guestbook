import axios from 'axios'

import type { BaseResponse } from '../types/user'

const http = axios.create({
  baseURL: '/api',
  timeout: 10000,
})

/** 请求出错时转成一句可展示的提示 */
function getMessage(error: unknown, fallback: string): string {
  if (axios.isAxiosError(error)) {
    return error.response?.data?.message || error.message || fallback
  }
  if (error instanceof Error) {
    return error.message
  }
  return fallback
}

/** 发送请求，成功返回 data，失败抛出带提示文案的 Error */
export async function request<T>(config: Parameters<typeof http.request>[0]): Promise<T> {
  try {
    const response = await http.request<BaseResponse<T>>(config)
    const body = response.data
    if (body.code !== 200) {
      throw new Error(body.message)
    }
    return body.data as T
  } catch (error) {
    throw new Error(getMessage(error, '请求失败'))
  }
}
