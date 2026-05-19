/**
 * 个人中心 ViewModel(V9)
 *
 * 项目6 扩展任务改造:把 mockStore.getUserStats 替换为 UserCenterService 真后端调用。
 *
 * 业务流程不变:每次 Tab 切回个人中心时都重新 load 一次,保证"刚答完题就能看到最新数据"。
 *
 * 注:登出动作仍由 MinePage 自己处理(清栈回到登录页 + 调 SessionManager.clear 清本地登录态),
 * 不在本 ViewModel 内提供。
 */
import { BaseViewModel, UserStats } from '@zhititong/common'
import { UserCenterService } from '../service/UserCenterService'

@ObservedV2
export class UserCenterViewModel extends BaseViewModel {
  // 当前用户的答题统计
  @Trace userStats: UserStats = new UserStats()

  // 持有 Service 实例
  private userCenterService: UserCenterService = new UserCenterService()

  /** 加载最新统计数据(每次进入页面都调一次) */
  async load(): Promise<void> {
    this.setLoading(true)
    this.clearError()
    try {
      this.userStats = await this.userCenterService.getUserStats()
      this.logger.info(
        `加载用户统计:${this.userStats.username},已答 ${this.userStats.totalAnswers},错题 ${this.userStats.wrongAnswers}`
      )
    } catch (e) {
      const errorMsg: string = (e as Error).message !== '' ? (e as Error).message : '加载用户统计失败'
      this.setError(errorMsg)
      this.logger.error(`加载用户统计异常:${errorMsg}`)
    } finally {
      this.setLoading(false)
    }
  }
}
