/**
 * 首页 ViewModel
 * 负责管理首页推荐试卷列表的数据状态
 *
 * 项目6 任务三改造:把 mockStore.getRecommendExams 替换为 HomeService 真后端调用。
 */
import { BaseViewModel, ExamItem } from '@zhititong/common'
import { HomeService } from '../service/HomeService'

@ObservedV2
export class HomeViewModel extends BaseViewModel {
  // 首页推荐试卷列表
  @Trace examList: ExamItem[] = []

  // 持有 Service 实例:负责真实 HTTP 调用
  private homeService: HomeService = new HomeService()

  /**
   * 加载随机推荐试卷
   * @param limit 推荐数量
   */
  async loadRecommend(limit: number = 5): Promise<void> {
    this.setLoading(true)
    this.clearError()

    try {
      this.examList = await this.homeService.getRandomExams(limit)
      this.logger.info(`加载随机推荐试卷 ${this.examList.length} 条`)
    } catch (e) {
      const errorMsg: string = (e as Error).message !== '' ? (e as Error).message : '加载推荐试卷失败'
      this.setError(errorMsg)
      this.logger.error(`加载推荐试卷异常:${errorMsg}`)
    } finally {
      this.setLoading(false)
    }
  }

  /**
   * 刷新推荐列表(每次换一批)
   */
  async refresh(): Promise<void> {
    await this.loadRecommend(this.examList.length > 0 ? this.examList.length : 5)
  }
}
