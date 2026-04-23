/**
 * 科目网格中的单个科目卡片
 * 点击"开始做题"按钮跳转到该科目下的考卷列表页（EXAM_LIST）
 */
import CommonConstants from '../../../../../common/constants/CommonConstants'
import { SubjectItem } from '../../../../../common/mock/dto/SubjectItem'
import { RouteConstants } from '../../../../../common/constants/RouteConstants'

@ComponentV2
export struct SubjectItemComp {
  // 导航栈由父组件显式注入，避免子组件内 @Consumer 耦合到特定域栈
  @Param @Require pageStack: NavPathStack
  // 科目数据
  @Param @Require item: SubjectItem

  build() {
    Column() {
      // 顶部：科目图标 + 开始做题按钮
      Row() {
        Image($r('app.media.exam_icon'))
          .width(CommonConstants.SUBJECT_ITEM_ICON_SIZE)
          .height(CommonConstants.SUBJECT_ITEM_ICON_SIZE)
          .borderRadius(CommonConstants.SUBJECT_ITEM_ICON_RADIUS)

        Button($r('app.string.begin_exam'))
          .fontSize(CommonConstants.SUBJECT_ITEM_BUTTON_FONT_SIZE)
          .fontColor(Color.White)
          .backgroundColor($r('app.color.exam_button_bgc'))
          .type(ButtonType.Normal)
          .width(CommonConstants.SUBJECT_ITEM_BUTTON_WIDTH)
          .height(CommonConstants.SUBJECT_ITEM_BUTTON_HEIGHT)
          .borderRadius(CommonConstants.SUBJECT_ITEM_ICON_RADIUS)
          .padding({ top: 1, bottom: 1, left: 2, right: 2 })
          .onClick(() => {
            // 跳转到对应科目的考卷列表页，携带科目ID
            this.pageStack.pushPath({
              name: RouteConstants.EXAM_LIST,
              param: this.item.id
            })
          })
      }
      .width(CommonConstants.FULL_PARENT)
      .alignItems(VerticalAlign.Bottom)
      .justifyContent(FlexAlign.SpaceBetween)

      // 科目名称
      Text(this.item.name)
        .fontSize(CommonConstants.SUBJECT_ITEM_TITLE_FONT_SIZE)
        .fontWeight(FontWeight.Bold)

      // 进度提示文字
      Text(
        `${this.item.finishedCount}/${this.item.totalExams}卷 | ` +
        `已做进度：${this.progressPercent()}%`
      )
        .fontSize(CommonConstants.SUBJECT_ITEM_PROGRESS_FONT_SIZE)
        .fontColor($r('app.color.progress_text_color'))

      // 进度条
      Progress({
        value: this.item.finishedCount,
        total: this.item.totalExams === 0 ? 1 : this.item.totalExams
      })
        .height(2)
    }
    .width(CommonConstants.FULL_PARENT)
    .height(CommonConstants.FULL_PARENT)
    .justifyContent(FlexAlign.SpaceBetween)
    .alignItems(HorizontalAlign.Start)
    .aspectRatio(1.1)
    .borderRadius(CommonConstants.SUBJECT_ITEM_RADIUS)
    .backgroundColor(Color.White)
    .padding(CommonConstants.SUBJECT_ITEM_PADDING)
    .backgroundImage($r('app.media.badge_bg'))
    .backgroundImagePosition(Alignment.TopEnd)
  }

  // 完成进度百分比（保留整数）
  private progressPercent(): number {
    if (this.item.totalExams === 0) {
      return 0
    }
    return Math.floor(this.item.finishedCount / this.item.totalExams * 100)
  }
}
