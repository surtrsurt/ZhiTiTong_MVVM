/**
 * 考卷列表 ViewModel（V6）
 * 负责管理某个科目下的考卷列表数据状态
 */
import { BaseViewModel } from '../../../../common/base/BaseViewModel'
import { ExamItem } from '../../../../common/mock/dto/ExamItem'
import { mockStore } from '../../../../common/mock/MockStore'

@ObservedV2
export class ExamListViewModel extends BaseViewModel {
  // 该科目下的考卷列表
  @Trace examList: ExamItem[] = []

  /**
   * 按科目加载考卷列表
   * @param subjectId 科目ID（来自上一页的路由参数）
   */
  loadExams(subjectId: number): void {
    this.setLoading(true)
    this.clearError()

    try {
      this.examList = mockStore.getExamsBySubject(subjectId)
      this.logger.info(`加载科目 ${subjectId} 考卷 ${this.examList.length} 张`)
    } catch (e) {
      this.setError('加载考卷列表失败')
      this.logger.error(`加载考卷列表异常：${e}`)
    } finally {
      this.setLoading(false)
    }
  }

  /**
   * 答题页交卷返回后刷新列表（V7 onPop 回调会调用）
   * 用于同步已答题数、已学习状态图标
   */
  refresh(subjectId: number): void {
    this.loadExams(subjectId)
  }
}
