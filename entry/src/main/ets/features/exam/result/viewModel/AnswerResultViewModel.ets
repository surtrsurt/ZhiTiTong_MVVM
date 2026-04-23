/**
 * 答题结果 ViewModel（V8）
 *
 * 负责：
 *   - 持有由 V7 通过路由参数传入的 AnswerResult（得分/对错/题目清单）
 *   - 代理"重做"动作：调 mockStore.resetExam 清空作答记录，
 *     之后由 V7 在 onPop 回调里重新加载题目
 *
 * 说明：
 *   与 V7 不同，本页本身不再从 mockStore 拉取题目——因为 AnswerResult
 *   在交卷那一刻就已经是"历史快照"。这里把 answerResult 作为 @Trace 字段
 *   放在 ViewModel 里，方便后续视图层读取得分、题目数组等信息。
 */
import { BaseViewModel } from '../../../../common/base/BaseViewModel'
import { AnswerResult } from '../../../../common/mock/dto/AnswerResult'
import { mockStore } from '../../../../common/mock/MockStore'

@ObservedV2
export class AnswerResultViewModel extends BaseViewModel {
  // 当前考卷的答题结果（V7 交卷后传入）
  @Trace answerResult: AnswerResult = new AnswerResult()

  /** 由页面 aboutToAppear 注入，从路由参数拿到的结果对象 */
  setAnswerResult(result: AnswerResult): void {
    this.answerResult = result
    this.logger.info(`答题结果加载成功：得分 ${result.score}，对 ${result.rightCount}，错 ${result.wrongCount}`)
  }

  /**
   * 重做：清空考卷的所有作答记录
   * 调用后 V8 会 pop({ refresh: true })，V7 的 onPop 回调会触发 viewModel.refresh
   * 重新加载题目，实现"回到第一题、所有选项未作答"的初始状态
   */
  reset(examId: number): void {
    mockStore.resetExam(examId)
    this.logger.info(`考卷 ${examId} 作答记录已重置`)
  }
}
