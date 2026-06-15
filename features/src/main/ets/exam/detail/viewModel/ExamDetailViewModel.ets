/**
 * 答题详情 ViewModel(V7)
 *
 * 项目6 扩展任务改造:把 4 处 mockStore 调用全部替换为 ExamDetailService 真后端调用。
 *
 * 改造要点:
 *   - 删除 currentExam 字段(项目4 一直没人用,后端也无对应单查接口)
 *   - loadExam 改 async,通过 service.getQuestions 拉真题目
 *   - answer 采用"本地立即改字段 + 异步通知后端"双轨策略:
 *       本地立即设置 userAnswer / isCorrect → @Trace 触发 UI 即时刷新
 *       同时 fire-and-forget 调 service.submitAnswer 让后端记录(失败仅日志)
 *   - submit 改 async,通过 service.submitExam 由后端综合所有答案计算分数
 *   - refresh 改 async
 *
 * 观测要点不变:QuestionItem 是 @ObservedV2 类,userAnswer / isCorrect 是 @Trace,
 * 直接改字段就能触发使用它的组件刷新。
 */
import { BaseViewModel, AnswerResult, QuestionItem } from '@zhititong/common'
import { ExamDetailService } from '../service/ExamDetailService'

@ObservedV2
export class ExamDetailViewModel extends BaseViewModel {
  // 当前考卷下的题目列表
  @Trace questionList: QuestionItem[] = []

  // 持有 Service 实例
  private examDetailService: ExamDetailService = new ExamDetailService()

  /** 加载某张考卷的题目 */
  async loadExam(examId: number): Promise<void> {
    this.setLoading(true)
    this.clearError()
    try {
      this.questionList = await this.examDetailService.getQuestions(examId)
      this.logger.info(`加载考卷 ${examId} 题目 ${this.questionList.length} 道`)
    } catch (e) {
      const errorMsg: string = (e as Error).message !== '' ? (e as Error).message : '加载题目失败'
      this.setError(errorMsg)
      this.logger.error(`加载题目异常:${errorMsg}`)
    } finally {
      this.setLoading(false)
    }
  }

  /**
   * 记录用户对某题的选择
   *
   * 双轨策略:
   *   ① 本地立即改 QuestionItem 的 @Trace 字段 → UI 即时刷新(零延迟)
   *   ② 异步 fire-and-forget 通知后端 → 服务端记录(失败仅日志,不阻塞用户)
   *
   * isCorrect 前端自己计算:userAnswer === correctAnswer ? 1 : -1
   */
  answer(questionId: number, userAnswer: string): void {
    // ① 本地立即更新(零延迟刷新 UI)
    const q: QuestionItem | undefined = this.questionList.find(
      (item: QuestionItem): boolean => item.id === questionId
    )
    if (q !== undefined) {
      q.userAnswer = userAnswer
      q.isCorrect = userAnswer === q.correctAnswer ? 1 : -1
    }

    // ② 异步通知后端(fire-and-forget,失败仅记日志)
    this.examDetailService.submitAnswer(questionId, userAnswer).catch((e: Error): void => {
      this.logger.error(`单题作答上报失败(本地已生效):${e.message}`)
    })
  }

  /** 当前考卷是否所有题目都作答完成(用于交卷前的前置校验) */
  isAllAnswered(): boolean {
    return this.questionList.length > 0
      && this.questionList.every((q: QuestionItem): boolean => q.userAnswer !== '')
  }

  /** 交卷:后端综合所有答案计算分数,返回完整答题结果 */
  async submit(examId: number): Promise<AnswerResult> {
    return await this.examDetailService.submitExam(examId)
  }

  /** V8「重做」返回本页后重新加载(清空答案由 AnswerResultViewModel.reset 完成) */
  async refresh(examId: number): Promise<void> {
    await this.loadExam(examId)
  }
}
