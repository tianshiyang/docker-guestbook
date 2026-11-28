/** 后端统一响应体 */
export interface BaseResponse<T> {
  code: number
  message: string
  data: T | null
}

/** 用户 */
export interface UserVO {
  id: number
  username: string
}
