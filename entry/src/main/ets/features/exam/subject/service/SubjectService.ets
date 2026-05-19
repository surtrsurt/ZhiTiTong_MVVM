/**
 * SubjectService —— 科目列表接口的业务封装
 *
 * 对应任务三第 2 个示范:GET 简单查询模式(无参数)。
 *
 * 后端 exam-java 的 GET /api/subjects 直接返回 List<Subject>,
 * 字段与前端 SubjectItem 完全一致,JSON 解析后即可直接使用。
 */

import { BaseService, SubjectItem } from '@zhititong/common'

export class SubjectService extends BaseService {
  /**
   * 获取所有科目列表
   *
   * @return SubjectItem 数组
   */
  async getSubjects(): Promise<SubjectItem[]> {
    return this.getJson<SubjectItem[]>('/api/subjects')
  }
}
