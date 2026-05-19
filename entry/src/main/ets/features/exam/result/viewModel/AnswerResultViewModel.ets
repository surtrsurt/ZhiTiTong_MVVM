/**
 * 答题结果 ViewModel(V8)
 *
 * 项目6 扩展任务改造:把 mockStore.resetExam 替换为 AnswerResultService 真后端调用。
 *
 * 业务流程不变:
 *   - 持有由 V7 通过路由参数传入的 AnswerResult(得分/对错/题目清单)
 *   - reset 调后端 DELETE /api/userexams/{examId},清空作答记录
 *   - 之后由 V7 在 onPop 回调里 refresh 重新加载题目
 */
import { BaseViewModel, AnswerResult } from '@zhititong/common'
import { AnswerResultService } from '../service/AnswerResultService'

@ObservedV2
export class AnswerResultViewModel extends BaseViewModel {
  // 当前考卷的答题结果(V7 交卷后传入)
  @Trace answerResult: AnswerResult = new AnswerResult()

  // 持有 Service 实例
  private answerResultService: AnswerResultService = new AnswerResultService()

  /** 由页面 aboutToAppear 注入,从路由参数拿到的结果对象 */
  setAnswerResult(result: AnswerResult): void {
    this.answerResult = result
    this.logger.info(`答题结果加载成功:得分 ${result.score},对 ${result.rightCount},错 ${result.wrongCount}`)
  }

  /**
   * 重做:调后端清空考卷的所有作答记录
   * 调用后 V8 会 pop({ refresh: true }),V7 的 onPop 回调会触发 viewModel.refresh
   * 重新加载题目,实现"回到第一题、所有选项未作答"的初始状态
   */
  async reset(examId: number): Promise<void> {
    try {
      await this.answerResultService.resetExam(examId)
      this.logger.info(`考卷 ${examId} 作答记录已重置`)
    } catch (e) {
      const errorMsg: string = (e as Error).message !== '' ? (e as Error).message : '重置考试失败'
      this.setError(errorMsg)
      this.logger.error(`重置考试异常:${errorMsg}`)
    }
  }
}
