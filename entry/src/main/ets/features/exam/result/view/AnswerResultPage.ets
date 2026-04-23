/**
 * 答题结果页（V8）
 *
 * 场景：V7 交卷 → 本页展示本次考试得分 + 答题卡
 *
 * 结构：NavDestination 子页，注册在 AppNavigation 的根栈上
 *   - 顶部：ExamTitleComp 自定义标题栏（白底、绿返回、绿标题"答题结果"）
 *   - 中部上：圆角白色面板 —— 左"得分圆圈"+ 分隔线 + 右"统计数字列"
 *   - 中部下：圆角白色面板 —— "答题卡"网格 + 底部"重新刷题"按钮
 *
 * 与 V7 的交互协议（由 V7 的 onPop 回调统一处理）：
 *   - 点击答题卡某一格 → pop({ previewMode: true, index })，V7 跳到指定题的预览模式
 *   - 点击"重新刷题" → 先 resetExam 清空作答，再 pop({ refresh: true })，V7 重新加载
 *   - 点击返回       → removeByName('ExamDetail') 跳过中间 V7，直接回到来源页（V4/V6）
 */
import CommonConstants from '../../../../common/constants/CommonConstants'
import { ExamTitleComp } from '../../../../common/components/ExamTitleComp'
import { RouteConstants } from '../../../../common/constants/RouteConstants'
import { AnswerResult } from '../../../../common/mock/dto/AnswerResult'
import { QuestionItem } from '../../../../common/mock/dto/QuestionItem'
import { AnswerResultViewModel } from '../viewModel/AnswerResultViewModel'

@ComponentV2
export struct AnswerResultPage {
  // 由父 Builder 显式注入的导航栈
  @Param @Require pageStack: NavPathStack

  // 持有 ViewModel
  @Local viewModel: AnswerResultViewModel = new AnswerResultViewModel()

  aboutToAppear(): void {
    // 与 V7 做法一致：as Object[] 脱 unknown，再取末尾最新参数
    const params = this.pageStack.getParamByName(RouteConstants.ANSWER_RESULT) as Object[]
    if (params.length > 0) {
      const result = params[params.length - 1] as AnswerResult
      this.viewModel.setAnswerResult(result)
    }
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

        // ---- 得分面板（上）----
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

        // ---- 答题卡标题 ----
        Text($r('app.string.answer_card'))
          .fontWeight(FontWeight.Bold)
          .fontSize(CommonConstants.ANSWER_CARD_FONT_SIZE)
          .alignSelf(ItemAlign.Start)
          .margin({
            top: CommonConstants.ITEM_SPACE_LARGE,
            bottom: CommonConstants.ITEM_SPACE
          })

        // ---- 答题卡面板（下）----
        Column() {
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
                // 点格子 → 回到 V7 的预览模式，定位到该题
                this.pageStack.pop({ previewMode: true, index })
              })
            })
          }
          .width(CommonConstants.FULL_PARENT)
          .layoutWeight(1)
          .columnsTemplate(CommonConstants.ANSWER_CARD_GRID_COLUMNS)
          .columnsGap(CommonConstants.ANSWER_CARD_GRID_COLUMNS_GAP)
          .rowsGap(CommonConstants.ANSWER_CARD_GRID_ROWS_GAP)

          // 重新刷题按钮：清空 + 回到 V7 重新答
          // 蓝色与顶部返回/标题保持一致，强化"结果页蓝色主题"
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
        .layoutWeight(1)
        .backgroundColor(Color.White)
        .borderRadius(CommonConstants.ANSWER_RESULT_PANEL_RADIUS)
        .padding(CommonConstants.ITEM_SPACE)
      }
      .width(CommonConstants.FULL_PARENT)
      .height(CommonConstants.FULL_PARENT)
      .backgroundColor($r('app.color.light_gray_color'))
      .padding(CommonConstants.ANSWER_RESULT_PAGE_PADDING)
    }
    .hideTitleBar(true)
  }

  // ---- 私有方法 ----

  /**
   * 返回：跳过中间的 V7 答题详情，直接回到来源页（V4 首页或 V6 考卷列表）
   * 语义上"已经交过卷了"，再把 V7 压在中间会让体验变怪，因此用 removeByName 清理
   */
  private handleBack(): void {
    this.pageStack.removeByName(RouteConstants.EXAM_DETAIL)
    this.pageStack.pop()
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
