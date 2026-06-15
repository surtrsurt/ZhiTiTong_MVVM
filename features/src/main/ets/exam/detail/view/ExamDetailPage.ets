/**
 * 答题详情页
 *
 * 一多适配说明：
 *   本页是单列 NavDestination——始终"标题+当前题+控件"三段式。
 *   不做内嵌分列（去掉 8.3.4 之前加的 splitLayout/navigatorArea）。
 *
 * 双模式入口（由父组件决定）：
 *   - NavDestination 模式（sm/md 档，pageStack.pushPath）：
 *       仅传 pageStack，其他 @Param 用默认值；onBack 默认 pageStack.pop()
 *   - 子组件模式（lg/xl 档 ExamSubjectPage 右列，detailStack.pushPath）：
 *       父组件传 pageStack + subjectStack + examId + isShow + currentIndexProp + onBack；
 *       examId 变化时 @Monitor 触发 loadExam 重载；
 *       返回时调 onBack() 由父组件决定行为（detailStack.pop）
 *
 * 关键设计：isShow 控"交卷按钮"显隐
 *   - isShow=false：完整答题页（显示交卷按钮）
 *   - isShow=true：答题结果页"题目预览"模式（隐藏交卷按钮）
 *   与参考文档 `visibility(previewMode || isShow ? Hidden : Visible)` 同型
 */
import { CommonConstants } from '@zhititong/common'
import { ExamTitleComp } from '@zhititong/common'
import { RouteConstants } from '@zhititong/common'
import { QuestionItem } from '@zhititong/common'
import { ExamDetailViewModel } from '../viewModel/ExamDetailViewModel'
import { QuestionComp } from './components/QuestionComp'
import { showToast } from '@zhititong/common'

// V8 通过 pop 回传的结果对象结构
interface ExamDetailPopResult {
  previewMode?: boolean
  index?: number
  refresh?: boolean
}

@ComponentV2
export struct ExamDetailPage {
  // 父组件显式注入的导航栈（两种模式都必须有 pageStack）
  @Param @Require pageStack: NavPathStack
  // 答题域栈（子组件模式由 ExamSubjectPage 注入；NavDestination 模式保留默认空栈）
  @Param subjectStack: NavPathStack = new NavPathStack()

  // 双模式入口：
  //   NavDestination 模式：不传这 3 个 @Param，用默认（examId=-1 走 pageStack 解析）
  //   子组件模式（ExamSubjectPage 右列）：由父组件传入 examId / isShow / currentIndex
  @Param examId: number = -1
  @Param isShow: boolean = false
  @Param currentIndexProp: number = 0

  // 返回事件——默认走 pageStack.pop()（NavDestination 模式）
  // 子组件模式由父组件（ExamSubjectPage）覆盖为 detailStack.pop()
  @Event onBack: () => void = () => {
    this.currentRouterStack.pop()
  }

  // 持有 ViewModel
  @Local viewModel: ExamDetailViewModel = new ExamDetailViewModel()

  // 当前题目索引（NavDestination 模式本地维护；子组件模式由父组件通过 currentIndexProp 覆盖）
  @Local currentIndex: number = 0
  // 预览模式（由 V8 回跳设置）
  @Local previewMode: boolean = false

  // 当前考卷ID——从路由参数解析或由父组件 @Param 注入
  private currentExamId: number = 0

  // 按"子组件模式 vs NavDestination 模式"切栈（不用断点）：
  //   examId > 0 → 子组件模式（被父组件 subjectStack 注入）走 subjectStack
  //   examId == -1 → NavDestination 模式走 pageStack
  private get currentRouterStack(): NavPathStack {
    return this.examId > 0 ? this.subjectStack : this.pageStack
  }

  aboutToAppear(): void {
    // 双模式入口分支
    //   子组件模式：@Param examId 已注入（>0），直接用
    //   NavDestination 模式：@Param examId 仍是 -1（默认值），从 currentRouterStack 路由参数解析
    if (this.examId > 0) {
      this.currentExamId = this.examId
      this.currentIndex = this.currentIndexProp
    } else {
      // 先查 currentRouterStack，再查另一个栈，无论被谁 push 都能找到参数
      const params = this.currentRouterStack.getParamByName(RouteConstants.EXAM_DETAIL) as Object[]
      if (params.length > 0) {
        this.currentExamId = params[params.length - 1] as number
      } else {
        const fallback = this.examId > 0 ? this.pageStack : this.subjectStack
        const fbParams = fallback.getParamByName(RouteConstants.EXAM_DETAIL) as Object[]
        if (fbParams.length > 0) {
          this.currentExamId = fbParams[fbParams.length - 1] as number
        }
      }
    }
    this.viewModel.loadExam(this.currentExamId)
  }

  // @Monitor——子组件模式下 @Param examId 变化时重新加载题目
  @Monitor('examId')
  onExamIdChange(monitor: IMonitor): void {
    if (this.examId > 0 && this.examId !== this.currentExamId) {
      this.currentExamId = this.examId
      this.currentIndex = 0
      this.previewMode = false
      this.viewModel.loadExam(this.currentExamId)
    }
  }

  build() {
    NavDestination() {
      Column() {
        // 顶部标题栏
        // backAction 调 onBack（默认 currentRouterStack.pop；
        // 子组件模式由 ExamSubjectPage 覆盖为 detailStack.pop）
        ExamTitleComp({
          titleText: $r('app.string.exam_list_detail'),
          back: $r('app.media.back_green'),
          backAction: () => {
            this.onBack()
          }
        })

        // 题目+控件公共区（始终"标题+当前题+控件"三段式，无内嵌分列）
        this.questionArea()
      }
      .width(CommonConstants.FULL_PARENT)
      .height(CommonConstants.FULL_PARENT)
      .backgroundColor($r('app.color.exam_detail_background'))
    }
    .hideTitleBar(true)
  }

  // 题目+控件公共区
  @Builder
  private questionArea() {
    Column() {
      // 剩余题数提示条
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

      // 当前题目
      if (this.viewModel.questionList.length > this.currentIndex) {
        QuestionComp({
          question: this.viewModel.questionList[this.currentIndex],
          index: this.currentIndex,
          previewMode: this.previewMode,
          onSelectOption: (option: string) => {
            const q = this.viewModel.questionList[this.currentIndex]
            this.viewModel.answer(q.id, option)
          }
        })
      }

      // 底部：上一题 / 下一题 / 交卷
      Row() {
        // 上一题
        Image($r('app.media.prev'))
          .width(CommonConstants.EXAM_DETAIL_ARROW_WIDTH)
          .visibility(this.currentIndex > 0 ? Visibility.Visible : Visibility.Hidden)
          .onClick(() => {
            if (this.currentIndex > 0) {
              this.currentIndex--
            }
          })

        // 交卷按钮显隐条件加 `!this.isShow`
        //   isShow=true（AnswerResult 预览模式）或 previewMode=true 都隐藏
        if (this.currentIndex < this.viewModel.questionList.length - 1) {
          Image($r('app.media.next'))
            .width(CommonConstants.EXAM_DETAIL_ARROW_WIDTH)
            .onClick(() => {
              this.currentIndex++
            })
        } else if (!this.previewMode && !this.isShow) {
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
    .borderRadius(CommonConstants.EXAM_LIST_PANEL_RADIUS)
  }

  // ---- 私有方法 ----

  // 交卷:先做完整性校验,再调后端计算结果并跳转 V8
  private async handleSubmit(): Promise<void> {
    if (!this.viewModel.isAllAnswered()) {
      showToast('还有题目未作答，不能交卷', this.getUIContext())
      return
    }
    // 项目6 扩展任务:submit 已改 async,后端综合所有答案计算分数
    const result = await this.viewModel.submit(this.currentExamId)

    // 跳到 V8 时走 currentRouterStack（子组件模式 → subjectStack，平板答题结果会出现在中列）
    this.currentRouterStack.pushPath({
      name: RouteConstants.ANSWER_RESULT,
      param: result,
      onPop: (info: PopInfo) => {
        // V8 通过 info.result 回传状态（Object 类型，需要断言）
        const r = info.result as ExamDetailPopResult
        if (r.refresh === true) {
          // V8 选择"重做"：mockStore 已经重置了答案，这里重新加载题目
          this.viewModel.refresh(this.currentExamId)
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
