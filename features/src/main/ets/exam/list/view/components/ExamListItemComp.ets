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
 *
 * 8.3.x 平板/2in1 适配：标题和"已学习/暂未学习"字号按断点缩放
 *   - sm 档（手机）原值不动
 *   - lg 档（平板）标题 +4vp / 状态 +3vp
 *   - xl 档（2in1）标题 +8vp / 状态 +7vp
 *   sm 档基础值仍按 CommonConstants，叠加 userSetting.fontSize 实时响应用户字号设置
 */
import { CommonConstants } from '@zhititong/common'
import { RouteConstants } from '@zhititong/common'
import { ExamItem } from '@zhititong/common'
import { FontSetting, StateKeys, BreakpointSystem, BreakpointState } from '@zhititong/common'
import { PersistenceV2 } from '@kit.ArkUI'

@ComponentV2
export struct ExamListItemComp {
  // 当前栈：单列 / 双列模式下 ExamDetail 也走这里
  @Param @Require pageStack: NavPathStack
  // 详情栈：triple 模式（平板 lg 档）下推 ExamDetail 进右列
  @Param detailStack: NavPathStack = new NavPathStack()
  // 一多形态：'triple' 推 detailStack；其它（'single' / 'dual' / Home Tab 默认 ''）推 pageStack
  @Param layoutMode: string = ''
  // 考卷数据
  @Param @Require exam: ExamItem

  // 全局字号设置：考卷标题字号叠加 this.font.fontSize 实时响应
  @Local font: FontSetting = PersistenceV2.connect(
    FontSetting, StateKeys.FONT_SETTING, () => new FontSetting()
  )!

  // 8.3.x 平板/2in1 字号缩放：标题基础字号 16vp 的增量偏移量
  //   sm 0 / lg +4 / xl +8——平板 2in1 比手机标题大 8vp，更"顶得起来"
  @Local titleScale: BreakpointState<number> = BreakpointState.of({
    sm: 0, lg: 4, xl: 8
  })

  // 8.3.x 平板/2in1 字号缩放："已学习/暂未学习"基础字号 13vp 的增量偏移量
  //   sm 0 / lg +3 / xl +7——状态文字也跟标题同比放大，避免出现"标题大但右侧小字很小"
  @Local statusScale: BreakpointState<number> = BreakpointState.of({
    sm: 0, lg: 3, xl: 7
  })

  aboutToAppear(): void {
    BreakpointSystem.getInstance().attach(this.titleScale)
    BreakpointSystem.getInstance().attach(this.statusScale)
  }

  aboutToDisappear(): void {
    BreakpointSystem.getInstance().detach(this.titleScale)
    BreakpointSystem.getInstance().detach(this.statusScale)
  }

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
          .fontSize(CommonConstants.EXAM_LIST_ITEM_TITLE_SIZE + this.font.fontSize + this.titleScale.value)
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
              .fontSize(CommonConstants.EXAM_LIST_STATUS_FONT_SIZE + this.statusScale.value)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.primary_color'))
            Text('已学习')
              .fontSize(CommonConstants.EXAM_LIST_STATUS_FONT_SIZE + this.statusScale.value)
              .fontColor($r('app.color.primary_color'))
          }
        } else {
          Text('暂未学习')
            .fontSize(CommonConstants.EXAM_LIST_STATUS_FONT_SIZE + this.statusScale.value)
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
      // 按 layoutMode 选目标栈：
      //   triple（平板 lg 档三列）→ detailStack 进右列，与中列 ExamList 并列显示
      //   其它（single 手机 / dual 2in1 / Home Tab）→ pageStack，盖在当前列上
      if (this.layoutMode === 'triple') {
        this.detailStack.pushPath({
          name: RouteConstants.EXAM_DETAIL,
          param: this.exam.id
        })
      } else {
        this.pageStack.pushPath({
          name: RouteConstants.EXAM_DETAIL,
          param: this.exam.id
        })
      }
    })
  }
}
