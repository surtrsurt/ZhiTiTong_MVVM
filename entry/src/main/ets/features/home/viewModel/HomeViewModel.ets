/**
 * 首页 ViewModel
 * 负责管理首页推荐试卷列表的数据状态
 */
import { BaseViewModel } from '../../../common/base/BaseViewModel'
import { ExamItem } from '../../../common/mock/dto/ExamItem'
import { mockStore } from '../../../common/mock/MockStore'

@ObservedV2
export class HomeViewModel extends BaseViewModel {
  // 首页推荐试卷列表
  @Trace examList: ExamItem[] = []

  /**
   * 加载随机推荐试卷
   * @param limit 推荐数量
   */
  loadRecommend(limit: number = 5): void {
    this.setLoading(true)
    this.clearError()

    try {
      // 从 MockStore 获取随机试卷
      // 提示：实际项目中这里会是网络请求，同学们将在项目7中学习
      this.examList = mockStore.getRecommendExams(limit)
      this.logger.info(`加载随机推荐试卷 ${this.examList.length} 条`)
    } catch (e) {
      this.setError('加载推荐试卷失败')
      this.logger.error(`加载推荐试卷异常：${e}`)
    } finally {
      this.setLoading(false)
    }
  }

  /**
   * 刷新推荐列表（每次换一批）
   */
  refresh(): void {
    this.loadRecommend(this.examList.length > 0 ? this.examList.length : 5)
  }
}
