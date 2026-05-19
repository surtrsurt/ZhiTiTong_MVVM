/**
 * UserCenterService —— 个人中心相关接口封装(扩展任务)
 *
 * 对接 exam-java 后端的 1 个接口:
 *   GET /api/userquestion    获取用户答题统计(总答题数 / 错题数)
 *
 * 后端返回 List<Map<String, Object>>,实际只有一个元素——
 * 设计这种"列表包裹单元素"的接口风格,后端原计划是要支持"按多个维度统计"
 * (如按月、按科目分别返回多条),目前先实现"全量一条"。
 *
 * 用户名 / 昵称由 SessionManager 中缓存的 UserInfo 提供,
 * 不需要从这个接口拿——业务侧自己组装。
 */

import { BaseService, UserStats, SessionManager } from '@zhititong/common'

export class UserCenterService extends BaseService {
  /**
   * 获取当前用户的答题统计
   *
   * 返回的 UserStats 中:
   *   - username / nickname:来自 SessionManager(登录时保存)
   *   - totalAnswers / wrongAnswers:来自后端 /api/userquestion 接口
   */
  async getUserStats(): Promise<UserStats> {
    const list: Record<string, Object>[] = await this.getJson<Record<string, Object>[]>(
      '/api/userquestion'
    )

    // 接口约定返回 List,实际取第一个元素;空列表时给个全 0 默认
    const raw: Record<string, Object> = list.length > 0 ? list[0] : ({} as Record<string, Object>)

    return UserCenterService.toUserStats(raw)
  }

  /**
   * 后端 Map → 前端 UserStats
   *
   * 兼容性处理:后端字段可能是 snake_case(total_answers / wrong_answers)
   * 或 camelCase(totalAnswers / wrongAnswers),两种都尝试,选其一非空使用。
   * 用户名 / 昵称从 SessionManager 拿(本地登录态)。
   */
  private static toUserStats(raw: Record<string, Object>): UserStats {
    const stats: UserStats = new UserStats()

    // 后端字段名兼容:优先 camelCase,退化到 snake_case
    const totalRaw: Object = raw['totalAnswers'] ?? raw['total_answers']
    const wrongRaw: Object = raw['wrongAnswers'] ?? raw['wrong_answers']
    stats.totalAnswers = totalRaw !== undefined && totalRaw !== null ? Number(totalRaw) : 0
    stats.wrongAnswers = wrongRaw !== undefined && wrongRaw !== null ? Number(wrongRaw) : 0

    // 用户名/昵称取本地登录态
    const userInfo = SessionManager.getUserInfo()
    if (userInfo !== undefined) {
      stats.username = userInfo.username
      stats.nickname = userInfo.username   // 后端无 nickname,先用 username 占位
    }

    return stats
  }
}
