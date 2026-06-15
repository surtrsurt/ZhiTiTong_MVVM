/**
 * 单题渲染组件（V7 内部使用）
 *
 * 职责：
 *   - 根据 QuestionItem.type（single/true-false）显示对应的小图标
 *   - 渲染题干文本，前面带"1."/"2."题号
 *   - 渲染选项列表，并根据作答状态改变背景色与字色：
 *       未作答：全部灰底黑字
 *       已作答：正确选项绿底绿字；用户选错的选项红底红字；
 *              其它选项保持灰底黑字
 *   - 作答后，底部显示「正确答案 vs 已选答案」字母对照
 *   - 选项点击通过 @Event 上抛给父组件（ExamDetailPage）处理
 *
 * 观测链路：
 *   question 是一个 @ObservedV2 类实例，其中 userAnswer / isCorrect 带 @Trace。
 *   mockStore.submitAnswer 改字段 → @Trace 触发本组件重建 → bgColorOf / fontColorOf
 *   重新求值，实现选项颜色的实时变化
 */
import { CommonConstants } from '@zhititong/common'
import { QuestionItem } from '@zhititong/common'
import { FontSetting, StateKeys } from '@zhititong/common'
import { PersistenceV2 } from '@kit.ArkUI'

@ComponentV2
export struct QuestionComp {
  // 当前题目
  @Param @Require question: QuestionItem
  // 题目在考卷中的索引（用于显示"1."、"2."）
  @Param @Require index: number
  // 预览模式：V8 回跳时为 true，此时选项不可点击
  @Param previewMode: boolean = false
  // 选项点击回调（仅未作答、非预览模式时派发）
  @Event onSelectOption: (option: string) => void = () => {}

  // 全局字号设置：题干/选项/反馈/解析均叠加 this.font.fontSize 实时响应
  @Local font: FontSetting = PersistenceV2.connect(
    FontSetting, StateKeys.FONT_SETTING, () => new FontSetting()
  )!

  // 选项字母前缀：A B C D …
  private readonly alphabet: string = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'

  build() {
    Column({ space: CommonConstants.ITEM_SPACE }) {
      // 题型小图标（单选/判断）
      Image(this.question.type === 'true-false'
        ? $r('app.media.true_false')
        : $r('app.media.single'))
        .width(CommonConstants.QUESTION_TYPE_ICON_WIDTH)

      // 题干
      Text(`${this.index + 1}. ${this.question.question}`)
        .fontSize(CommonConstants.QUESTION_TEXT_SIZE + this.font.fontSize)
        .width(CommonConstants.FULL_PARENT)

      // 选项列表
      ForEach(this.question.options, (option: string, i: number) => {
        Text(`${this.alphabet[i]}. ${option}`)
          .width(CommonConstants.FULL_PARENT)
          .height(CommonConstants.QUESTION_OPTION_HEIGHT)
          .padding({ left: CommonConstants.QUESTION_OPTION_PADDING })
          .borderRadius(CommonConstants.QUESTION_OPTION_RADIUS)
          .fontSize(CommonConstants.QUESTION_OPTION_TEXT_SIZE + this.font.fontSize)
          .fontColor(this.fontColorOf(option))
          .backgroundColor(this.bgColorOf(option))
          .onClick(() => this.onOptionClick(option))
      })

      // 已作答：底部显示「正确答案 vs 已选答案」字母对照 + 解析
      if (this.question.userAnswer !== '') {
        Row() {
          Text() {
            Span('正确答案：')
              .fontWeight(FontWeight.Bold)
            Span(this.letterOf(this.question.correctAnswer))
              .fontColor($r('app.color.right_answer_font_color'))
              .fontWeight(FontWeight.Bold)
          }
          .fontSize(CommonConstants.QUESTION_FEEDBACK_TEXT_SIZE + this.font.fontSize)

          Text() {
            Span('已选答案：')
              .fontWeight(FontWeight.Bold)
            Span(this.letterOf(this.question.userAnswer))
              .fontColor(this.question.isCorrect === 1
                ? $r('app.color.right_answer_font_color')
                : $r('app.color.wrong_answer_font_color'))
              .fontWeight(FontWeight.Bold)
          }
          .fontSize(CommonConstants.QUESTION_FEEDBACK_TEXT_SIZE + this.font.fontSize)
        }
        .width(CommonConstants.FULL_PARENT)
        .justifyContent(FlexAlign.SpaceBetween)
        .padding({ top: CommonConstants.ITEM_SPACE_SMALL })

        // 解析行：题目作答后显示，灰色小字，两行展示
        if (this.question.analysis !== '') {
          Text() {
            Span('解析：\n')
              .fontColor($r('app.color.un_font_color'))
            Span(this.question.analysis)
              .fontColor($r('app.color.un_font_color'))
          }
          .fontSize(CommonConstants.QUESTION_ANALYSIS_TEXT_SIZE + this.font.fontSize)
          .width(CommonConstants.FULL_PARENT)
          .padding({ top: CommonConstants.ITEM_SPACE_SMALL })
        }
      }
    }
    .width(CommonConstants.FULL_PARENT)
    .padding(CommonConstants.ITEM_SPACE)
    .alignItems(HorizontalAlign.Start)
  }

  // ---- 私有工具方法 ----

  // 选项点击：预览模式忽略；已作答后也不允许改动
  private onOptionClick(option: string): void {
    if (this.previewMode) {
      return
    }
    if (this.question.userAnswer !== '') {
      return
    }
    this.onSelectOption(option)
  }

  // 把选项内容映射回字母（A/B/C…）
  private letterOf(option: string): string {
    const idx = this.question.options.indexOf(option)
    return idx >= 0 ? this.alphabet[idx] : option
  }

  // 选项背景色：未答全灰；已答时正确项绿，错选项红，其余仍为灰
  private bgColorOf(option: string): Resource {
    if (this.question.userAnswer === '') {
      return $r('app.color.un_bg_color')
    }
    if (option === this.question.correctAnswer) {
      return $r('app.color.right_answer_bg_color')
    }
    if (option === this.question.userAnswer) {
      return $r('app.color.wrong_bg_color')
    }
    return $r('app.color.un_bg_color')
  }

  // 选项字色：未答黑色；已答时正确项绿字、错选项红字、其余黑字
  private fontColorOf(option: string): Resource {
    if (this.question.userAnswer === '') {
      return $r('app.color.black_color')
    }
    if (option === this.question.correctAnswer) {
      return $r('app.color.right_answer_font_color')
    }
    if (option === this.question.userAnswer) {
      return $r('app.color.wrong_answer_font_color')
    }
    return $r('app.color.black_color')
  }
}
