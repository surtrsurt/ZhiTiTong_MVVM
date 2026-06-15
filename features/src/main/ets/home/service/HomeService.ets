/**
 * HomeService —— 首页相关接口的业务封装
 *
 * 对应任务三第 1 个示范:GET 带 query 参数模式。
 *
 * 后端 exam-java 的 GET /api/subjects/randomexams 直接返回 List<Exam>,
 * 字段与前端 ExamItem 完全一致,因此 BaseService.getJson<ExamItem[]> 拿到的
 * 数组可以直接赋值给 @Trace examList,无需任何字段映射。
 */

import { BaseService, ExamItem } from '@zhititong/common'

export class HomeService extends BaseService {
  /**
   * 获取随机推荐试卷
   *
   * @param limit 推荐数量
   * @return 随机推荐的 ExamItem 数组
   */
  async getRandomExams(limit: number): Promise<ExamItem[]> {
    // 第二参数是 query 对象,会被 HttpClient 自动拼成 ?limit=5
    // ArkTS 严格模式要求对象字面量必须有显式类型注解,所以这里先声明一个 query 变量
    const query: Record<string, string> = { 'limit': String(limit) }
    return this.getJson<ExamItem[]>('/api/subjects/randomexams', query)
  }
}
