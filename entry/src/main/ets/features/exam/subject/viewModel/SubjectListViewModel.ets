/**
 * 科目列表 ViewModel
 * 负责从 MockStore 获取所有科目，供 ExamSubjectPage 渲染
 */
import { BaseViewModel } from '../../../../common/base/BaseViewModel'
import { SubjectItem } from '../../../../common/mock/dto/SubjectItem'
import { mockStore } from '../../../../common/mock/MockStore'

@ObservedV2
export class SubjectListViewModel extends BaseViewModel {
  // 科目列表
  @Trace subjectList: SubjectItem[] = []

  /**
   * 加载全部科目
   */
  loadSubjects(): void {
    this.setLoading(true)
    this.clearError()

    try {
      this.subjectList = mockStore.getSubjects()
      this.logger.info(`加载科目列表 ${this.subjectList.length} 个`)
    } catch (e) {
      this.setError('加载科目列表失败')
      this.logger.error(`加载科目列表异常：${e}`)
    } finally {
      this.setLoading(false)
    }
  }
}
