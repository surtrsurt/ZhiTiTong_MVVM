/**
 * V6 考卷列表项
 *
 * 与 V4 首页的 ExamListItemComp 对比：
 *   - V4 是带"开始做题"按钮的大卡片（单独强调单个试卷）
 *   - V6 是紧凑行布局：锁图标 + 标题 + 学习状态文字（列表整体呈现）
 *
 * 设计要点：
 *   - 点击整行触发跳转，不再单独放按钮，交互更直觉
 *   - 左侧 lock/unlock 图标：区分"锁定/可做题"状态
 *     教学版所有考卷都配了题目，全部显示 unlock
 *   - 右侧用文字展示学习状态：
 *       answeredQuestions > 0 → 蓝色"✓ 已学习"
 *       否则                   → 灰色"暂未学习"
 */
import { CommonConstants } from '@zhititong/common'
import { RouteConstants } from '@zhititong/common'
import { ExamItem } from '@zhititong/common'
import { FontSetting, StateKeys } from '@zhititong/common'
import { PersistenceV2 } from '@kit.ArkUI'

@ComponentV2
export struct ExamListItemComp {
  // 导航栈由父组件注入
  @Param @Require pageStack: NavPathStack
  // 考卷数据
  @Param @Require exam: ExamItem

  // 全局字号设置：考卷标题字号叠加 this.font.fontSize 实时响应
  @Local font: FontSetting = PersistenceV2.connect(
    FontSetting, StateKeys.FONT_SETTING, () => new FontSetting()
  )!

  build() {
    Column() {
      Row() {
        // 左侧：锁定状态图标
        Image(this.exam.totalQuestions > 0
          ? $r('app.media.unlock')
          : $r('app.media.lock'))
          .width(CommonConstants.EXAM_LIST_ITEM_ICON_SIZE)
          .height(CommonConstants.EXAM_LIST_ITEM_ICON_SIZE)

        // 中间：考卷标题（占据剩余空间）
        Text(this.exam.title)
          .fontSize(CommonConstants.EXAM_LIST_ITEM_TITLE_SIZE + this.font.fontSize)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
          .margin({
            left: CommonConstants.ITEM_SPACE,
            right: CommonConstants.ITEM_SPACE
          })
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        // 右侧：学习状态文字（带打勾图标）
        if (this.exam.answeredQuestions > 0) {
          Row({ space: CommonConstants.ITEM_SPACE_SMALL }) {
            Text('✓')
              .fontSize(CommonConstants.EXAM_LIST_STATUS_FONT_SIZE)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.primary_color'))
            Text('已学习')
              .fontSize(CommonConstants.EXAM_LIST_STATUS_FONT_SIZE)
              .fontColor($r('app.color.primary_color'))
          }
        } else {
          Text('暂未学习')
            .fontSize(CommonConstants.EXAM_LIST_STATUS_FONT_SIZE)
            .fontColor($r('app.color.gray_color'))
        }
      }
      .width(CommonConstants.FULL_PARENT)
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)

      // 底部分隔线：用较深的灰色 + 加粗 2vp，让列表条目之间的边界更清晰
      Divider()
        .color($r('app.color.gray_color'))
        .strokeWidth(CommonConstants.EXAM_LIST_DIVIDER_HEIGHT)
    }
    .width(CommonConstants.FULL_PARENT)
    .padding({
      left: CommonConstants.EXAM_LIST_ITEM_H_PADDING,
      right: CommonConstants.EXAM_LIST_ITEM_H_PADDING,
      top: CommonConstants.EXAM_LIST_ITEM_V_PADDING,
      bottom: CommonConstants.EXAM_LIST_ITEM_V_PADDING
    })
    .onClick(() => {
      // 点击整行跳转到答题详情页（V7 将注册真实路由）
      this.pageStack.pushPath({
        name: RouteConstants.EXAM_DETAIL,
        param: this.exam.id
      })
    })
  }
}
