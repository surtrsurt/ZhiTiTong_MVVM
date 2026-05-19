/**
 * 考卷列表 ViewModel(V6)
 * 负责管理某个科目下的考卷列表数据状态
 *
 * 项目6 任务三改造:把 mockStore.getExamsBySubject 替换为 ExamListService 真后端调用。
 */
import { BaseViewModel, ExamItem } from '@zhititong/common'
import { ExamListService } from '../service/ExamListService'

@ObservedV2
export class ExamListViewModel extends BaseViewModel {
  // 该科目下的考卷列表
  @Trace examList: ExamItem[] = []

  // 持有 Service 实例
  private examListService: ExamListService = new ExamListService()

  /**
   * 按科目加载考卷列表
   * @param subjectId 科目ID(来自上一页的路由参数)
   */
  async loadExams(subjectId: number): Promise<void> {
    this.setLoading(true)
    this.clearError()

    try {
      this.examList = await this.examListService.getExamsBySubject(subjectId)
      this.logger.info(`加载科目 ${subjectId} 考卷 ${this.examList.length} 张`)
    } catch (e) {
      const errorMsg: string = (e as Error).message !== '' ? (e as Error).message : '加载考卷列表失败'
      this.setError(errorMsg)
      this.logger.error(`加载考卷列表异常:${errorMsg}`)
    } finally {
      this.setLoading(false)
    }
  }

  /**
   * 答题页交卷返回后刷新列表(V7 onPop 回调会调用)
   * 用于同步已答题数、已学习状态图标
   */
  async refresh(subjectId: number): Promise<void> {
    await this.loadExams(subjectId)
  }
}
