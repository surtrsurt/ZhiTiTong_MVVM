/**
 * 科目网格中的单个科目卡片
 * 点击"开始做题"按钮跳转到该科目下的考卷列表页（EXAM_LIST）
 *
 * 选中态高亮（跨 Tab 跳转优化）：
 *   - 父组件传入 selectedId 和 onSelect 回调
 *   - 当 item.id === selectedId 时，卡片显示 3vp 蓝色边框作为高亮
 *   - 点击卡片任意位置（按钮除外）触发 onSelect 回调，父组件更新 selectedSubjectId
 *     并 pushPath 到 subjectStack——避免用户必须精确点按钮才能切科目
 */
import { CommonConstants } from '@zhititong/common'
import { SubjectItem } from '@zhititong/common'
import { RouteConstants } from '@zhititong/common'

@ComponentV2
export struct SubjectItemComp {
  // 导航栈由父组件显式注入，避免子组件内 @Consumer 耦合到特定域栈
  @Param @Require pageStack: NavPathStack
  // 科目数据
  @Param @Require item: SubjectItem
  // 当前选中科目 ID（父组件传入，用于高亮态显示）
  @Param selectedId: number = 0
  // 选中回调——父组件用此更新 selectedSubjectId 并触发后续 pushPath
  @Event onSelect: (id: number) => void = () => {}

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
            // 选中 + 跳转
            this.onSelect(this.item.id)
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
    // 选中态：3vp 蓝色边框作为高亮；非选中态：0 边框不显示
    .border({
      width: this.item.id === this.selectedId ? 3 : 0,
      color: $r('app.color.primary_color')
    })
    .backgroundColor(Color.White)
    .padding(CommonConstants.SUBJECT_ITEM_PADDING)
    .backgroundImage($r('app.media.badge_bg'))
    .backgroundImagePosition(Alignment.TopEnd)
    // 整卡片也可点击（按钮之外的区域）——同样触发选中 + 跳转
    .onClick(() => {
      this.onSelect(this.item.id)
      this.pageStack.pushPath({
        name: RouteConstants.EXAM_LIST,
        param: this.item.id
      })
    })
  }

  // 完成进度百分比（保留整数）
  private progressPercent(): number {
    if (this.item.totalExams === 0) {
      return 0
    }
    return Math.floor(this.item.finishedCount / this.item.totalExams * 100)
  }
}
