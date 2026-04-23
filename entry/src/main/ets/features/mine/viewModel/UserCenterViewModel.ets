/**
 * 个人中心 ViewModel（V9）
 *
 * 负责：
 *   - 从 mockStore 加载用户答题统计（总答题数 / 错题数 / 用户名）
 *   - 每次 Tab 切回个人中心时都重新加载一次，保证"刚答完题就能看到最新数据"
 *
 * 教学简化：
 *   - 这里没有真实的登录态 / 登出 API，"登出"动作仅由页面层负责清栈回到登录页。
 *     实际项目中，登出通常还要清 Token、清本地存储，这些内容同学们在项目6会接触
 */
import { BaseViewModel } from '../../../common/base/BaseViewModel'
import { UserStats } from '../../../common/mock/dto/UserStats'
import { mockStore } from '../../../common/mock/MockStore'

@ObservedV2
export class UserCenterViewModel extends BaseViewModel {
  // 当前用户的答题统计
  @Trace userStats: UserStats = new UserStats()

  /** 加载最新统计数据（每次进入页面都调一次） */
  load(): void {
    this.userStats = mockStore.getUserStats()
    this.logger.info(`加载用户统计：${this.userStats.username}，已答 ${this.userStats.totalAnswers}，错题 ${this.userStats.wrongAnswers}`)
  }
}
