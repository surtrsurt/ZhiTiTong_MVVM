/**
 * 科目列表 ViewModel
 * 负责从后端获取所有科目,供 ExamSubjectPage 渲染
 *
 * 项目6 任务三改造:把 mockStore.getSubjects 替换为 SubjectService 真后端调用。
 */
import { BaseViewModel, SubjectItem } from '@zhititong/common'
import { SubjectService } from '../service/SubjectService'

@ObservedV2
export class SubjectListViewModel extends BaseViewModel {
  // 科目列表
  @Trace subjectList: SubjectItem[] = []

  // 持有 Service 实例
  private subjectService: SubjectService = new SubjectService()

  /**
   * 加载全部科目
   */
  async loadSubjects(): Promise<void> {
    this.setLoading(true)
    this.clearError()

    try {
      this.subjectList = await this.subjectService.getSubjects()
      this.logger.info(`加载科目列表 ${this.subjectList.length} 个`)
    } catch (e) {
      const errorMsg: string = (e as Error).message !== '' ? (e as Error).message : '加载科目列表失败'
      this.setError(errorMsg)
      this.logger.error(`加载科目列表异常:${errorMsg}`)
    } finally {
      this.setLoading(false)
    }
  }
}
