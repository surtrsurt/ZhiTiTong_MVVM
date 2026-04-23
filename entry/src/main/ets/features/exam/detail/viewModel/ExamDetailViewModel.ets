/**
 * 答题详情 ViewModel（V7）
 *
 * 负责：
 *   - 按考卷ID从 mockStore 加载题目列表
 *   - 代理「记录用户作答」「交卷汇总」「重做重置」三个写入动作
 *
 * 数据观测要点：
 *   questionList 是 @Trace 标注的数组字段；
 *   单题的 userAnswer / isCorrect 由 QuestionItem 类（@ObservedV2）
 *   自己的 @Trace 字段负责观测，所以 mockStore.submitAnswer 直接改字段
 *   就能触发 UI 刷新，不需要再整体重新赋值 questionList。
 */
import { BaseViewModel } from '../../../../common/base/BaseViewModel'
import { AnswerResult } from '../../../../common/mock/dto/AnswerResult'
import { ExamItem } from '../../../../common/mock/dto/ExamItem'
import { QuestionItem } from '../../../../common/mock/dto/QuestionItem'
import { mockStore } from '../../../../common/mock/MockStore'

@ObservedV2
export class ExamDetailViewModel extends BaseViewModel {
  // 当前考卷下的题目列表
  @Trace questionList: QuestionItem[] = []
  // 当前考卷信息（可用于标题 / 得分回显）
  @Trace currentExam: ExamItem | undefined = undefined

  /** 加载某张考卷的题目 */
  loadExam(examId: number): void {
    this.setLoading(true)
    this.clearError()
    try {
      this.questionList = mockStore.getQuestionsByExam(examId)
      this.currentExam = mockStore.getExamById(examId)
      this.logger.info(`加载考卷 ${examId} 题目 ${this.questionList.length} 道`)
    } catch (e) {
      this.setError('加载题目失败')
      this.logger.error(`加载题目异常：${e}`)
    } finally {
      this.setLoading(false)
    }
  }

  /**
   * 记录用户对某题的选择
   * mockStore.submitAnswer 会直接修改 QuestionItem 的 @Trace 字段
   * （userAnswer / isCorrect），从而让使用它的组件自动刷新
   */
  answer(examId: number, questionId: number, option: string): void {
    mockStore.submitAnswer(examId, questionId, option)
  }

  /** 当前考卷是否所有题目都作答完成（用于交卷前的前置校验） */
  isAllAnswered(): boolean {
    return this.questionList.length > 0
      && this.questionList.every(q => q.userAnswer !== '')
  }

  /** 交卷：计算得分并生成用于 V8 展示的答题结果 */
  submit(examId: number): AnswerResult {
    return mockStore.computeAnswerResult(examId)
  }

  /** V8「重做」返回本页后重新加载（清空答案会由 mockStore.resetExam 完成） */
  refresh(examId: number): void {
    this.loadExam(examId)
  }
}
