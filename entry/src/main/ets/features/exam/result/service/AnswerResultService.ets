/**
 * AnswerResultService —— 答题结果页相关接口封装(扩展任务)
 *
 * 对接 exam-java 后端的 1 个接口:
 *   DELETE /api/userexams/{examId}    重置考试记录(清空答案,允许重做)
 *
 * 后端会同时清除 user_answers 和 user_exams 两张表对应记录,
 * 返回 ApiResponse<String>(code=200 表示成功)。
 */

import { BaseService, ApiResponse } from '@zhititong/common'
import { http } from '@kit.NetworkKit'
import { httpClient } from '@zhititong/common'

export class AnswerResultService extends BaseService {
  /**
   * 重置某张考卷的所有作答记录(等同 mockStore.resetExam)
   *
   * BaseService 没有 deleteJson 便捷方法,这里直接通过底层 httpClient.request 发起 DELETE。
   * 这是工程上很常见的"基类没覆盖的场景,业务侧自己回落到底层"的写法。
   */
  async resetExam(examId: number): Promise<void> {
    const result = await httpClient.request({
      url: `/api/userexams/${examId}`,
      method: http.RequestMethod.DELETE
    })

    // 复用 BaseService 同款响应解析逻辑:HTTP 层成功 + 业务码 200
    if (result.code < 200 || result.code >= 300) {
      throw new Error(`HTTP ${result.code}`)
    }
    const body: ApiResponse<string> = JSON.parse(result.raw) as ApiResponse<string>
    if (body.code !== 200) {
      throw new Error(body.message !== '' ? body.message : '重置考试失败')
    }
  }
}
