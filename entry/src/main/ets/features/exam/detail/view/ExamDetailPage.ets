/**
 * 答题详情页（V7）
 *
 * 场景：V4 首页推荐列表 或 V6 考卷列表 → 点击考卷 → 进入本页
 *
 * 结构：NavDestination 子页，注册在 AppNavigation 的根栈上，
 *      push 后直接盖住 MainPage（含 Tabs），实现沉浸式答题
 *   - 顶部：ExamTitleComp 自定义标题栏（V6/V7/V8 共用）
 *   - 中部：白色面板
 *       · 顶栏：剩余题数提示
 *       · 中部：QuestionComp 渲染「当前题」一道
 *       · 底部：上一题 / 下一题 / 交卷 三合一控制区
 *
 * 状态：
 *   currentIndex → 当前显示第几题（0-based）
 *   previewMode  → 是否处于 V8 回跳的"题目回顾"模式（只读，不再触发作答）
 */
import CommonConstants from '../../../../common/constants/CommonConstants'
import { ExamTitleComp } from '../../../../common/components/ExamTitleComp'
import { RouteConstants } from '../../../../common/constants/RouteConstants'
import { ExamDetailViewModel } from '../viewModel/ExamDetailViewModel'
import { QuestionComp } from './components/QuestionComp'
import { showToast } from '../../../../common/utils/Toast'

// V8 通过 pop 回传的结果对象结构
interface ExamDetailPopResult {
  previewMode?: boolean
  index?: number
  refresh?: boolean
}

@ComponentV2
export struct ExamDetailPage {
  // 由父 Builder 显式注入的导航栈
  @Param @Require pageStack: NavPathStack

  // 持有 ViewModel
  @Local viewModel: ExamDetailViewModel = new ExamDetailViewModel()

  // 当前题目索引
  @Local currentIndex: number = 0
  // 预览模式（由 V8 回跳设置）
  @Local previewMode: boolean = false

  // 当前考卷ID（从路由参数解析）
  private examId: number = 0

  aboutToAppear(): void {
    // 与 V6 做法一致：as Object[] 脱 unknown，再取末尾最新参数
    const params = this.pageStack.getParamByName(RouteConstants.EXAM_DETAIL) as Object[]
    if (params.length > 0) {
      this.examId = params[params.length - 1] as number
    }
    this.viewModel.loadExam(this.examId)
  }

  build() {
    NavDestination() {
      Column() {
        // 顶部标题栏（与 V6 共用，显示「习题列表」，使用绿色主题返回按钮）
        ExamTitleComp({
          titleText: $r('app.string.exam_list'),
          back: $r('app.media.back_green'),
          backAction: () => {
            this.pageStack.pop()
          }
        })

        // 答题面板（白底圆角）
        Column() {
          // 剩余题数提示条：整行加粗；当前题号橙色突出，总题数灰色弱化
          Text() {
            Span($r('app.string.remaining_questions'))
            Span(` ${this.currentIndex + 1}`)
              .fontColor($r('app.color.orange_color'))
            Span(` / ${this.viewModel.questionList.length}`)
              .fontColor($r('app.color.gray_color'))
          }
          .fontSize(CommonConstants.NORMAL_TEXT_FONT_SIZE)
          .fontWeight(FontWeight.Bold)
          .textAlign(TextAlign.Center)
          .width(CommonConstants.FULL_PARENT)
          .height(CommonConstants.EXAM_DETAIL_SUBTITLE_HEIGHT)
          .backgroundColor($r('app.color.light_gray_yellow'))
          .borderRadius({
            topLeft: CommonConstants.EXAM_LIST_PANEL_RADIUS,
            topRight: CommonConstants.EXAM_LIST_PANEL_RADIUS
          })

          // 当前题目（只渲染 currentIndex 指向的那一道）
          if (this.viewModel.questionList.length > this.currentIndex) {
            QuestionComp({
              question: this.viewModel.questionList[this.currentIndex],
              index: this.currentIndex,
              previewMode: this.previewMode,
              onSelectOption: (option: string) => {
                const q = this.viewModel.questionList[this.currentIndex]
                this.viewModel.answer(this.examId, q.id, option)
              }
            })
          }

          // 底部：上一题 / 下一题 / 交卷
          // 注意：prev.png / next.png 本身已经是"双箭头"图标，不要再叠加
          Row() {
            // 上一题：第1题时隐藏但保留占位
            Image($r('app.media.prev'))
              .width(CommonConstants.EXAM_DETAIL_ARROW_WIDTH)
              .visibility(this.currentIndex > 0 ? Visibility.Visible : Visibility.Hidden)
              .onClick(() => {
                if (this.currentIndex > 0) {
                  this.currentIndex--
                }
              })

            // 非最后一题：下一题箭头
            // 最后一题：展示交卷按钮（预览模式下不展示）
            if (this.currentIndex < this.viewModel.questionList.length - 1) {
              Image($r('app.media.next'))
                .width(CommonConstants.EXAM_DETAIL_ARROW_WIDTH)
                .onClick(() => {
                  this.currentIndex++
                })
            } else if (!this.previewMode) {
              Button($r('app.string.submit'))
                .width(CommonConstants.EXAM_DETAIL_SUBMIT_WIDTH)
                .height(CommonConstants.EXAM_DETAIL_SUBMIT_HEIGHT)
                .fontSize(CommonConstants.NORMAL_TEXT_FONT_SIZE)
                .backgroundColor($r('app.color.submit_button_bgc'))
                .onClick(() => this.handleSubmit())
            }
          }
          .width(CommonConstants.FULL_PARENT)
          .height(CommonConstants.EXAM_DETAIL_ARROW_WIDTH)
          .justifyContent(FlexAlign.SpaceAround)
          .padding({ top: CommonConstants.ITEM_SPACE_LARGE })
        }
        .width(CommonConstants.FULL_PARENT)
        .layoutWeight(1)
        .backgroundColor(Color.White)
        .borderRadius({
          topLeft: CommonConstants.EXAM_LIST_PANEL_RADIUS,
          topRight: CommonConstants.EXAM_LIST_PANEL_RADIUS
        })
      }
      .width(CommonConstants.FULL_PARENT)
      .height(CommonConstants.FULL_PARENT)
      .backgroundColor($r('app.color.exam_detail_background'))
    }
    .hideTitleBar(true)
  }

  // ---- 私有方法 ----

  // 交卷：先做完整性校验，再生成结果并跳转 V8
  private handleSubmit(): void {
    if (!this.viewModel.isAllAnswered()) {
      showToast('还有题目未作答，不能交卷', this.getUIContext())
      return
    }
    const result = this.viewModel.submit(this.examId)

    this.pageStack.pushPath({
      name: RouteConstants.ANSWER_RESULT,
      param: result,
      onPop: (info: PopInfo) => {
        // V8 通过 info.result 回传状态（Object 类型，需要断言）
        const r = info.result as ExamDetailPopResult
        if (r.refresh === true) {
          // V8 选择"重做"：mockStore 已经重置了答案，这里重新加载题目
          this.viewModel.refresh(this.examId)
          this.currentIndex = 0
          this.previewMode = false
        } else {
          // V8 选择"题目回顾"：跳到指定题、进入只读预览
          this.currentIndex = r.index ?? 0
          this.previewMode = r.previewMode === true
        }
      }
    })
  }
}
