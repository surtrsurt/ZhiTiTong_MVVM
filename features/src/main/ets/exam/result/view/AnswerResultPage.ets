/**
 * 答题结果页（V8）
 *
 * 场景：V7 交卷 → 本页展示本次考试得分 + 答题卡
 *
 * 结构：NavDestination 子页，注册在 AppNavigation 的根栈上
 *   - 顶部：ExamTitleComp 自定义标题栏（白底、绿返回、绿标题"答题结果"）
 *   - 中部：得分面板 + 答题卡面板（按断点切形态：sm 上下堆叠 / lg-xl 左右分栏 5:7）
 *
 * 与 V7 的交互协议（由 V7 的 onPop 回调统一处理）：
 *   - 点击答题卡某一格 → pop({ previewMode: true, index })，V7 跳到指定题的预览模式
 *   - 点击"重新刷题" → 先 resetExam 清空作答，再 pop({ refresh: true })，V7 重新加载
 *   - 点击返回       → removeByName('ExamDetail') 跳过中间 V7，直接回到来源页（V4/V6）
 *
 * 8.3.4 一多适配：按断点切形态
 *   - sm/md 档走 stackLayout：得分 + 答题卡垂直堆叠
 *   - lg/xl 档走 splitLayout：得分 5/12、答题卡 7/12，居中容器内分栏
 */
import { CommonConstants } from '@zhititong/common'
import { ExamTitleComp } from '@zhititong/common'
import { RouteConstants } from '@zhititong/common'
import { AnswerResult } from '@zhititong/common'
import { QuestionItem } from '@zhititong/common'
import { BreakpointSystem } from '@zhititong/common'
import { BreakpointState } from '@zhititong/common'
import { AnswerResultViewModel } from '../viewModel/AnswerResultViewModel'

@ComponentV2
export struct AnswerResultPage {
  // 由父 Builder 显式注入的导航栈
  @Param @Require pageStack: NavPathStack

  // 列模式：'triple' = triple 模式的中列（窄列），强制 stackLayout 上下堆叠
  //   避免 splitLayout 的"5/7 二次切分 + 外层居中留边"把中列压成窄条、
  //   score panel 的 Row aspectRatio 让高度变矮、大号分数字溢出成竖排
  // 空字符串 = 全屏，由断点决定 stack / split
  @Param columnMode: string = ''

  // 详情栈——triple 模式（平板 lg 档）下用于清空右列 ExamDetail
  // Home Tab / 单列 / 双列入口走默认空栈：clear 时 no-op
  @Consumer('detailStack') detailStack: NavPathStack = new NavPathStack()

  // 持有 ViewModel
  @Local viewModel: AnswerResultViewModel = new AnswerResultViewModel()

  // 一多适配：形态业务值——'stack' = 上下堆叠，'split' = 左右分栏
  // sm/md/xl 走 stack（手机/折叠屏/2in1），lg 走 split（平板）
  // 2in1（xl）走 stack 而不是 split——避免 splitLayout 的 5/7 二次切分
  // 在 dual 模式 50% 右列宽度里把得分面板挤成竖条
  @Local layoutMode: BreakpointState<string> = BreakpointState.of({
    sm: 'stack',
    md: 'stack',
    lg: 'split',
    xl: 'stack'
  })

  // 8.3.4 一多改造：答题卡列数业务值——'4col' / '5col' / '8col'
  // 答题卡 Grid 的 columnsTemplate 按这个值选 'repeat(4, 1fr)' / 'repeat(5, 1fr)' / 'repeat(8, 1fr)'
  @Local gridColsMode: BreakpointState<string> = BreakpointState.of({
    sm: '4col',
    lg: '5col',
    xl: '8col'
  })

  // 8.3.4 一多改造：左右分栏 gutter 业务值——'g0' / 'g12' / 'g24'
  // splitLayout 内 GridRow 的 gutter 按这个值选 0 / 12 / 24
  @Local gridGutterMode: BreakpointState<string> = BreakpointState.of({
    sm: 'g0',
    lg: 'g12',
    xl: 'g24'
  })

  aboutToAppear(): void {
    // 与 V7 做法一致：as Object[] 脱 unknown，再取末尾最新参数
    const params = this.pageStack.getParamByName(RouteConstants.ANSWER_RESULT) as Object[]
    if (params.length > 0) {
      const result = params[params.length - 1] as AnswerResult
      this.viewModel.setAnswerResult(result)
    }
    // 订阅 3 个断点
    BreakpointSystem.getInstance().attach(this.layoutMode)
    BreakpointSystem.getInstance().attach(this.gridColsMode)
    BreakpointSystem.getInstance().attach(this.gridGutterMode)
  }

  aboutToDisappear(): void {
    // 取消 3 个断点订阅
    BreakpointSystem.getInstance().detach(this.layoutMode)
    BreakpointSystem.getInstance().detach(this.gridColsMode)
    BreakpointSystem.getInstance().detach(this.gridGutterMode)
  }

  build() {
    NavDestination() {
      Column() {
        // 顶部标题栏：白底、蓝返回、蓝字"答题结果"
        // （与 result_back 图标颜色保持一致，形成"结果页蓝色主题"）
        ExamTitleComp({
          titleText: $r('app.string.answer_result'),
          titleColor: $r('app.color.primary_color'),
          back: $r('app.media.result_back'),
          backAction: () => this.handleBack()
        })

        // Triple 模式中列（窄列）：强制 stackLayout 上下堆叠
        //   splitLayout 的"外层居中 GridCol + 内层 5/7 分栏"在窄列里把内容压成竖条、
        //   score panel 的 Row aspectRatio 让高度变矮、大号分数字溢出成"1/100/0"竖排
        // 全屏：仍按断点切 stack（sm/md）/ split（lg/xl）
        if (this.columnMode === 'triple' || this.layoutMode.value === 'stack') {
          this.stackLayout()
        } else {
          this.splitLayout()
        }
      }
      .width(CommonConstants.FULL_PARENT)
      .height(CommonConstants.FULL_PARENT)
      .backgroundColor($r('app.color.light_gray_color'))
      .padding(CommonConstants.ANSWER_RESULT_PAGE_PADDING)
    }
    .hideTitleBar(true)
  }

  //内容 Builder（1）—— 得分面板，两个形态都要展示
  @Builder
  private scoreArea() {
    Row() {
      // 左：得分圆圈
      Column() {
        Text('本次考试\n最终得分')
          .fontSize(CommonConstants.ANSWER_RESULT_SCORE_TITLE_SIZE)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.orange_color'))
          .textAlign(TextAlign.Center)

        // 圆底大分数
        Column() {
          Text(`${this.viewModel.answerResult.score}`)
            .fontSize(CommonConstants.ANSWER_RESULT_SCORE_FONT_SIZE)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.orange_color'))

          Text('/100分')
            .fontSize(CommonConstants.NORMAL_TEXT_FONT_SIZE)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.orange_color'))
        }
        .width(CommonConstants.ANSWER_RESULT_SCORE_CIRCLE_WIDTH)
        .aspectRatio(1)
        .justifyContent(FlexAlign.Center)
        .borderRadius('50%')
        .backgroundColor($r('app.color.light_orange_color'))
        .margin({ top: CommonConstants.ITEM_SPACE_LARGE })
      }
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)

      // 中：竖向分隔线
      Divider()
        .width(CommonConstants.ANSWER_RESULT_DIVIDER_WIDTH)
        .height(CommonConstants.ANSWER_RESULT_DIVIDER_HEIGHT)
        .vertical(true)
        .color($r('app.color.gray_color'))

      // 右：总题数 / 答对 / 答错
      Column({ space: CommonConstants.ITEM_SPACE_SMALL }) {
        Text($r('app.string.total_question'))
          .fontWeight(FontWeight.Bold)
        Text() {
          Span(`${this.viewModel.answerResult.totalCount}`)
            .fontSize(CommonConstants.ANSWER_RESULT_STATS_NUMBER_SIZE)
          Span('题')
        }
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: CommonConstants.ITEM_SPACE })

        Text($r('app.string.right_answer'))
          .fontWeight(FontWeight.Bold)
        Text() {
          Span(`${this.viewModel.answerResult.rightCount}`)
            .fontSize(CommonConstants.ANSWER_RESULT_STATS_NUMBER_SIZE)
          Span('题')
        }
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.green_color'))
        .margin({ bottom: CommonConstants.ITEM_SPACE })

        Text($r('app.string.wrong_answer'))
          .fontWeight(FontWeight.Bold)
        Text() {
          Span(`${this.viewModel.answerResult.wrongCount}`)
            .fontSize(CommonConstants.ANSWER_RESULT_STATS_NUMBER_SIZE)
          Span('题')
        }
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.red_color'))
      }
      .width(CommonConstants.ANSWER_RESULT_STATS_WIDTH)
      .alignItems(HorizontalAlign.Center)
    }
    .width(CommonConstants.FULL_PARENT)
    .aspectRatio(CommonConstants.ANSWER_RESULT_SCORE_ASPECT)
    .backgroundColor(Color.White)
    .borderRadius(CommonConstants.ANSWER_RESULT_PANEL_RADIUS)
  }

  //内容 Builder（2）—— 答题卡 + 重新刷题按钮，两个形态都要展示
  @Builder
  private answerCardArea() {
    Column() {
      // 答题卡标题
      Text($r('app.string.answer_card'))
        .fontWeight(FontWeight.Bold)
        .fontSize(CommonConstants.ANSWER_CARD_FONT_SIZE)
        .alignSelf(ItemAlign.Start)
        .margin({
          top: CommonConstants.ITEM_SPACE_LARGE,
          bottom: CommonConstants.ITEM_SPACE
        })

      // 顶栏：左"题目"文字 + 右题型小图标
      Row() {
        Text($r('app.string.question'))
          .fontWeight(FontWeight.Bold)
        Image($r('app.media.answer_type'))
          .height(CommonConstants.ANSWER_CARD_FONT_SIZE)
      }
      .width(CommonConstants.FULL_PARENT)
      .height(CommonConstants.ANSWER_CARD_TITLE_HEIGHT)
      .justifyContent(FlexAlign.SpaceBetween)

      // Grid：答题卡一格一题，颜色反映对错
      // 8.3.4 一多改造：按 gridColsMode.value 分发 3 套 Grid（columnsTemplate 不同）
      // Grid 不设 layoutWeight(1)：让 Grid 按"行数 × 格高 + 间距"自然撑高，
      // 避免在 lg 档 splitLayout 下 Grid 撑满 GridCol 把 Button 挤到屏幕外
      if (this.gridColsMode.value === '4col') {
        // sm 档手机：4 列
        Grid() {
          ForEach(this.viewModel.answerResult.questions, (item: QuestionItem, index: number) => {
            GridItem() {
              Text(`${index + 1}`)
                .fontColor(this.fontColorOf(item.isCorrect))
                .fontWeight(FontWeight.Bold)
            }
            .height(CommonConstants.ANSWER_CARD_ITEM_HEIGHT)
            .borderRadius(CommonConstants.ANSWER_CARD_ITEM_RADIUS)
            .backgroundColor(this.bgColorOf(item.isCorrect))
            .onClick(() => {
              this.pageStack.pop({ previewMode: true, index })
            })
          })
        }
        .width(CommonConstants.FULL_PARENT)
        .columnsTemplate('repeat(4, 1fr)')
        .columnsGap(CommonConstants.ANSWER_CARD_GRID_COLUMNS_GAP)
        .rowsGap(CommonConstants.ANSWER_CARD_GRID_ROWS_GAP)
      } else if (this.gridColsMode.value === '5col') {
        // lg 档平板：5 列
        Grid() {
          ForEach(this.viewModel.answerResult.questions, (item: QuestionItem, index: number) => {
            GridItem() {
              Text(`${index + 1}`)
                .fontColor(this.fontColorOf(item.isCorrect))
                .fontWeight(FontWeight.Bold)
            }
            .height(CommonConstants.ANSWER_CARD_ITEM_HEIGHT)
            .borderRadius(CommonConstants.ANSWER_CARD_ITEM_RADIUS)
            .backgroundColor(this.bgColorOf(item.isCorrect))
            .onClick(() => {
              this.pageStack.pop({ previewMode: true, index })
            })
          })
        }
        .width(CommonConstants.FULL_PARENT)
        .columnsTemplate('repeat(5, 1fr)')
        .columnsGap(CommonConstants.ANSWER_CARD_GRID_COLUMNS_GAP)
        .rowsGap(CommonConstants.ANSWER_CARD_GRID_ROWS_GAP)
      } else {
        // xl 档 2in1：8 列
        Grid() {
          ForEach(this.viewModel.answerResult.questions, (item: QuestionItem, index: number) => {
            GridItem() {
              Text(`${index + 1}`)
                .fontColor(this.fontColorOf(item.isCorrect))
                .fontWeight(FontWeight.Bold)
            }
            .height(CommonConstants.ANSWER_CARD_ITEM_HEIGHT)
            .borderRadius(CommonConstants.ANSWER_CARD_ITEM_RADIUS)
            .backgroundColor(this.bgColorOf(item.isCorrect))
            .onClick(() => {
              this.pageStack.pop({ previewMode: true, index })
            })
          })
        }
        .width(CommonConstants.FULL_PARENT)
        .columnsTemplate('repeat(8, 1fr)')
        .columnsGap(CommonConstants.ANSWER_CARD_GRID_COLUMNS_GAP)
        .rowsGap(CommonConstants.ANSWER_CARD_GRID_ROWS_GAP)
      }

      // 重新刷题按钮：清空 + 回到 V7 重新答
      Button($r('app.string.re_answer'))
        .width(CommonConstants.RETRY_BUTTON_WIDTH)
        .height(CommonConstants.RETRY_BUTTON_HEIGHT)
        .fontSize(CommonConstants.NORMAL_TEXT_FONT_SIZE)
        .backgroundColor($r('app.color.primary_color'))
        .margin({ top: CommonConstants.ITEM_SPACE })
        .onClick(() => {
          this.viewModel.reset(this.viewModel.answerResult.examId)
          this.pageStack.pop({ refresh: true })
        })
    }
    .width(CommonConstants.FULL_PARENT)
    .backgroundColor(Color.White)
    .borderRadius(CommonConstants.ANSWER_RESULT_PANEL_RADIUS)
    .padding(CommonConstants.ITEM_SPACE)
  }

  //形态 Builder（sm 档）—— 上下堆叠
  @Builder
  private stackLayout() {
    this.scoreArea()
    this.answerCardArea()
  }

  // 8.3.4 一多适配：形态 Builder（lg / xl 档）—— 居中 8/2（或 10/1）容器 + 内部 GridCol 5/7 分栏
  // 按 gridGutterMode.value 三元分发 gutter（g12 / g24），折叠 3 套 GridRow 为 1 套
  @Builder
  private splitLayout() {
    GridRow({
      columns: { sm: 4, md: 8, lg: 12, xl: 12 },
      gutter: this.gridGutterMode.value === 'g24' ? 24 : 12
    }) {
      // 居中 8/2（lg）或 10/1（xl）容器
      GridCol({
        span: { sm: 4, md: 6, lg: 8, xl: 10 },
        offset: { sm: 0, md: 1, lg: 2, xl: 1 }
      }) {
        // 内部 GridRow columns=12 + GridCol 5/7 分栏
        GridRow({
          columns: { sm: 4, md: 8, lg: 12, xl: 12 },
          gutter: this.gridGutterMode.value === 'g24' ? 24 : 12
        }) {
          // 左侧：得分面板（5/12）
          GridCol({ span: { sm: 4, lg: 5, xl: 5 } }) {
            this.scoreArea()
          }
          // 右侧：答题卡面板（7/12）
          GridCol({ span: { sm: 4, lg: 7, xl: 7 } }) {
            this.answerCardArea()
          }
        }
        .layoutWeight(1)
      }
    }
    .layoutWeight(1)
  }

  // ---- 私有方法 ----

  /**
   * 返回：跳过中间的 V7 答题详情，直接回到来源页（V4 首页或 V6 考卷列表）
   * 语义上"已经交过卷了"，再把 V7 压在中间会让体验变怪，因此用 removeByName 清理
   * triple 模式：subjectStack 没有 ExamDetail（在 detailStack），同步清掉 detailStack 右列
   */
  private handleBack(): void {
    this.pageStack.removeByName(RouteConstants.EXAM_DETAIL)
    this.pageStack.pop()
    if (this.detailStack.size() > 0) {
      this.detailStack.clear()
    }
  }

  // 答题卡格子背景色：正确=绿，错误=红，未判定=灰
  private bgColorOf(isCorrect: number): Resource {
    if (isCorrect === 1) {
      return $r('app.color.right_bg_color')
    }
    if (isCorrect === -1) {
      return $r('app.color.wrong_bg_color')
    }
    return $r('app.color.un_bg_color')
  }

  // 答题卡格子字色：与背景同色系，形成卡片外观
  private fontColorOf(isCorrect: number): Resource {
    if (isCorrect === 1) {
      return $r('app.color.right_font_color')
    }
    if (isCorrect === -1) {
      return $r('app.color.wrong_font_color')
    }
    return $r('app.color.un_font_color')
  }
}
