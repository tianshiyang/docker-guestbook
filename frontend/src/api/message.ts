import { request } from './request'
import type { MessageVO } from '../types/message'

/** 发表留言 */
export function createMessage(userId: number, content: string): Promise<MessageVO> {
  return request<MessageVO>({
    method: 'post',
    url: '/messages/create',
    data: { user_id: userId, content },
  })
}

/** 查询留言列表 */
export function listMessages(): Promise<MessageVO[]> {
  return request<MessageVO[]>({ method: 'get', url: '/messages/list' })
}

/** 查询留言列表被访问的次数 */
export function getVisitCount(): Promise<number> {
  return request<number>({ method: 'get', url: '/messages/visit-count' })
}
