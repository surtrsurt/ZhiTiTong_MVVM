/**
 * 首页推荐列表中的试卷卡片子组件
 * 点击后跳转到答题详情页（EXAM_DETAIL）
 *
 * 跨 Tab 跳转优化（首页 → 刷题 Tab）：
 *   不再 push 根栈直接进答题页，而是通过 NavigationEvents 把目标 subjectId/examId
 *   写入 AppStorage 并 emit 切 Tab 事件，由 MainPage 切到刷题 Tab 后
 *   由 ExamSubjectPage 自动选中科目 + 展示该科目考卷列表 + 平板 triple 模式下右列直接打开答题
 */
import { CommonConstants } from '@zhititong/common'
import { ExamItem } from '@zhititong/common'
import { RouteConstants } from '@zhititong/common'
import { FontSetting, StateKeys, NavigationEvents, BreakpointSystem, BreakpointType } from '@zhititong/common'
import { PersistenceV2 } from '@kit.ArkUI'

@ComponentV2
export struct ExamListItemComp {
  // 导航栈由父组件注入（避免在子组件内 @Consumer 捕获不明栈）
  @Param @Require pageStack: NavPathStack
  // 试卷数据
  @Param @Require exam: ExamItem

  // 全局字号设置：标题字号叠加 this.font.fontSize 实时响应
  @Local font: FontSetting = PersistenceV2.connect(
    FontSetting, StateKeys.FONT_SETTING, () => new FontSetting()
  )!

  build() {
    Row() {
      // 左侧：试卷图标
      Image($r('app.media.exam_icon'))
        .height(CommonConstants.FULL_PARENT)
        .aspectRatio(1)

      // 中间：标题 + 进度
      Column() {
        Text(this.exam.title)
          .fontSize(CommonConstants.EXAM_ITEM_TITLE_FONT_SIZE + this.font.fontSize)
          .fontWeight(FontWeight.Bold)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Column({ space: CommonConstants.ITEM_SPACE_SMALL }) {
          Text(
            `${this.exam.answeredQuestions}/${this.exam.totalQuestions}题 | ` +
            `已做进度：${this.progressPercent()}%`
          )
            .fontColor($r('app.color.progress_text_color'))
            .fontSize(CommonConstants.EXAM_ITEM_PROGRESS_FONT_SIZE)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .width(CommonConstants.FULL_PARENT)

          Progress({
            value: this.exam.answeredQuestions,
            total: this.exam.totalQuestions === 0 ? 1 : this.exam.totalQuestions
          })
            .width(CommonConstants.FULL_PARENT)
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .justifyContent(FlexAlign.SpaceBetween)
      .height(CommonConstants.FULL_PARENT)
      .margin({
        left: CommonConstants.EXAM_ITEM_MARGIN,
        right: CommonConstants.EXAM_ITEM_MARGIN
      })

      // 右侧：开始做题按钮
      Button($r('app.string.begin_exam'))
        .width(CommonConstants.EXAM_ITEM_BUTTON_WIDTH)
        .height(CommonConstants.EXAM_ITEM_BUTTON_HEIGHT)
        .fontSize(CommonConstants.EXAM_ITEM_BUTTON_FONT_SIZE)
        .backgroundColor($r('app.color.exam_button_bgc'))
        .onClick(() => {
          // 按设备分流：
          //   sm 档手机：直接 push 根栈进答题页，保持"首页 → 答题"单页栈体验
          //   md/lg/xl 档：跨 Tab 切到刷题 Tab（平板 triple 模式右列直接打开答题）
          const bp = BreakpointSystem.getInstance().getCurrentBreakpoint()
          if (bp === BreakpointType.SM || bp === BreakpointType.XS) {
            this.pageStack.pushPathByName(RouteConstants.EXAM_DETAIL, this.exam.id)
          } else {
            NavigationEvents.setPendingSubjectId(this.exam.subjectId)
            NavigationEvents.setPendingExamId(this.exam.id)
            NavigationEvents.emitSwitchToTab(1)
          }
        })
    }
    .width(CommonConstants.FULL_PARENT)
    .height(CommonConstants.EXAM_LIST_ITEM_HEIGHT)
    .alignItems(VerticalAlign.Center)
    .padding(CommonConstants.EXAM_LIST_ITEM_PADDING)
    .backgroundColor(Color.White)
    .borderRadius(CommonConstants.EXAM_ITEM_BORDER_RADIUS)
  }

  // 计算完成进度百分比
  private progressPercent(): number {
    if (this.exam.totalQuestions === 0) {
      return 0
    }
    return Math.floor(this.exam.answeredQuestions / this.exam.totalQuestions * 100)
  }
}
