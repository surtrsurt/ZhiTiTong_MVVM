/**
 * ExamListService —— 考卷列表接口的业务封装
 *
 * 对应任务三第 3 个示范:GET 带路径参数(path parameter)模式。
 *
 * 后端 exam-java 的 GET /api/subjects/{subjectId}/exams 通过 URL 路径
 * 携带 subjectId,直接返回 List<Exam>。字段与前端 ExamItem 完全一致。
 */

import { BaseService, ExamItem } from '@zhititong/common'

export class ExamListService extends BaseService {
  /**
   * 按科目 ID 获取考卷列表
   *
   * @param subjectId 科目 ID(嵌入 URL 路径)
   * @return 该科目下的所有 ExamItem
   */
  async getExamsBySubject(subjectId: number): Promise<ExamItem[]> {
    // 路径参数直接拼到 URL 里(用模板字符串),不需要 query 参数
    return this.getJson<ExamItem[]>(`/api/subjects/${subjectId}/exams`)
  }
}
