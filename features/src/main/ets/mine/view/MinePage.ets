/**
 * 个人中心（V9）
 *
 * 结构：三个 Tab 之一，直接渲染用户中心内容（不再下钻到子页）
 *   - 蓝色渐变背景（user_bg）
 *   - 顶部：圆形头像（user_icon）+ 用户名
 *   - 中部：白色统计卡片（已答题目 / 错题数量），红色数字突出
 *   - 底部：字号大小选择 + 登出行（带 > 箭头），点击清栈回到登录页
 *
 * 项目5 接入字号大小设置：
 *   - 在登出行上方新增 Select 下拉框，5 档（极小/小/标准/大/极大）
 *   - 用户选择后通过 PersistenceV2 自动持久化，跨页面同步
 *   - 用户名、统计数字均通过 @Trace fontSize 实时刷新
 *   - 登出按钮、"字号大小"标签保持稳定字号（避免调节时整页文字抖动）
 *
 * 8.3.5 一多适配：所有档位统一走 centeredLayout（居中容器 + 垂直堆叠）
 */

import { CommonConstants } from '@zhititong/common'
import { showToast } from '@zhititong/common'
import { FontSetting, FONT_LEVELS, FontLevel, StateKeys, RouteConstants, SessionManager } from '@zhititong/common'
import { BreakpointSystem } from '@zhititong/common'
import { BreakpointState } from '@zhititong/common'
import { PersistenceV2 } from '@kit.ArkUI'
import { UserCenterViewModel } from '../viewModel/UserCenterViewModel'

@ComponentV2
export struct MinePage {
  // 消费根栈：登出时清栈回到登录页
  @Consumer('pageStack') pageStack: NavPathStack = new NavPathStack()

  // 持有 ViewModel
  @Local viewModel: UserCenterViewModel = new UserCenterViewModel()

  // 全局字号设置：拿到与 EntryAbility 同一个对象引用
  // @Trace 字段变化会自动触发本组件 UI 刷新 + 整个对象写盘
  @Local font: FontSetting = PersistenceV2.connect(
    FontSetting, StateKeys.FONT_SETTING, () => new FontSetting()
  )!

  // 单形态状态对象——所有档位都走 centeredLayout（统一居中容器）
  // 单一形态，layoutMode 始终调度 centeredLayout
  @Local layoutMode: BreakpointState<string> = BreakpointState.of({
    sm: 'centered',
    md: 'centered',
    lg: 'centered',
    xl: 'centered'
  })

  // Select 下拉选项（从 FONT_LEVELS 单一数据源派生）
  private fontOptions: SelectOption[] = FONT_LEVELS.map(
    (level: FontLevel): SelectOption => ({ value: level.label } as SelectOption)
  )

  // 页面首次创建时加载一次
  // 后续 V7 答题时 mockStore.submitAnswer 会直接改 UserStats 的 @Trace 字段，
  // 不需要在这里主动刷新——响应式框架自动把变更传播到 UI
  aboutToAppear(): void {
    this.viewModel.load()
    // 订阅断点
    BreakpointSystem.getInstance().attach(this.layoutMode)
  }

  aboutToDisappear(): void {
    // 解订阅
    BreakpointSystem.getInstance().detach(this.layoutMode)
  }

  build() {
    Column() {
      // 所有档位统一走 centeredLayout（居中容器 + 内部垂直堆叠）
      this.centeredLayout()
    }
    .width(CommonConstants.FULL_PARENT)
    .height(CommonConstants.FULL_PARENT)
    .alignItems(HorizontalAlign.Center)
    .backgroundImage($r('app.media.user_bg'))
    .backgroundImageSize(ImageSize.Cover)
  }

  // 头像 + 用户名 + 统计卡片
  @Builder
  private userInfoArea() {
    Column() {
      // 顶部：头像 + 用户名
      Column({ space: CommonConstants.ITEM_SPACE_SMALL }) {
        Image($r('app.media.user_icon'))
          .width(CommonConstants.USER_ICON_WIDTH)
          .aspectRatio(1)
        Text(this.viewModel.userStats.username)
          .fontSize(CommonConstants.USER_NAME_SIZE + this.font.fontSize)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Bold)
      }
      .margin({ top: CommonConstants.USER_INFO_TOP_MARGIN })

      // 中部：统计卡片
      Row() {
        // 左：已答题目
        Column({ space: CommonConstants.ITEM_SPACE_SMALL }) {
          Text(`${this.viewModel.userStats.totalAnswers}`)
            .fontSize(CommonConstants.ANSWER_COUNT_SIZE + this.font.fontSize)
            .fontWeight(FontWeight.Bold)
            .fontColor(CommonConstants.ANSWER_COUNT_COLOR)
          Text($r('app.string.answered_questions'))
            .fontSize(CommonConstants.ANSWER_COUNT_LABEL_SIZE + this.font.fontSize)
        }
        .layoutWeight(1)

        // 中：竖向分隔线
        Divider()
          .vertical(true)
          .width(CommonConstants.USER_DIVIDER_WIDTH)
          .height(CommonConstants.USER_DIVIDER_HEIGHT)
          .color($r('app.color.gray_color'))

        // 右：错题数量
        Column({ space: CommonConstants.ITEM_SPACE_SMALL }) {
          Text(`${this.viewModel.userStats.wrongAnswers}`)
            .fontSize(CommonConstants.ANSWER_COUNT_SIZE + this.font.fontSize)
            .fontWeight(FontWeight.Bold)
            .fontColor(CommonConstants.ANSWER_COUNT_COLOR)
          Text($r('app.string.wrong_questions'))
            .fontSize(CommonConstants.ANSWER_COUNT_LABEL_SIZE + this.font.fontSize)
        }
        .layoutWeight(1)
      }
      .width(CommonConstants.FULL_PARENT)
      .height(CommonConstants.ANSWER_COUNT_HEIGHT)
      .backgroundColor(Color.White)
      .borderRadius(CommonConstants.ANSWER_COUNT_RADIUS)
      .justifyContent(FlexAlign.SpaceAround)
      .margin({ top: CommonConstants.ANSWER_COUNT_TOP_MARGIN })
    }
    .width(CommonConstants.FULL_PARENT)
  }

  // 字号大小行 + 登出行
  @Builder
  private fontAndLogoutArea() {
    Column() {
      // 字号大小行
      Row() {
        Text('字号大小')
          .fontSize(CommonConstants.LOGOUT_FONT_SIZE)
          .fontColor(Color.White)
        Select(this.fontOptions)
          .selected(this.currentFontIndex())
          .value(this.currentFontLabel())
          .fontColor(Color.White)
          .selectedOptionFontColor('#007AFF')
          .optionFontColor('#333')
          .backgroundColor(Color.Transparent)
          .onSelect((index: number) => {
            this.font.fontSize = FONT_LEVELS[index].size
          })
      }
      .width(CommonConstants.FULL_PARENT)
      .justifyContent(FlexAlign.SpaceBetween)
      .padding({
        top: CommonConstants.LOGOUT_V_PADDING,
        bottom: CommonConstants.LOGOUT_V_PADDING
      })
      .border({
        width: {
          top: CommonConstants.USER_BORDER_WIDTH,
          bottom: CommonConstants.USER_BORDER_WIDTH
        },
        color: Color.White
      })
      .margin({ top: CommonConstants.LOGOUT_TOP_MARGIN })

      // 登出行
      Row() {
        Text('登出')
          .fontSize(CommonConstants.LOGOUT_FONT_SIZE)
          .fontColor(Color.White)
        Image($r('app.media.ic_arrow_right'))
          .width(CommonConstants.LOGOUT_ARROW_WIDTH)
          .aspectRatio(1)
      }
      .width(CommonConstants.FULL_PARENT)
      .justifyContent(FlexAlign.SpaceBetween)
      .padding({
        top: CommonConstants.LOGOUT_V_PADDING,
        bottom: CommonConstants.LOGOUT_V_PADDING
      })
      .border({
        width: { bottom: CommonConstants.USER_BORDER_WIDTH },
        color: Color.White
      })
      .onClick(() => this.handleLogout())
    }
    .width(CommonConstants.FULL_PARENT)
  }

  // 所有档位统一——居中容器 + 内部垂直堆叠
  // GridCol 同时声明 4 档：sm 4/0（满宽）、md 6/1（8 栅格居中）、lg 8/2（12 栅格居中）、xl 10/1（12 栅格居中）
  @Builder
  private centeredLayout() {
    GridRow({
      columns: { sm: 4, md: 8, lg: 12, xl: 12 },
      gutter: 0
    }) {
      GridCol({
        span: { sm: 4, md: 6, lg: 8, xl: 10 },
        offset: { sm: 0, md: 1, lg: 2, xl: 1 }
      }) {
        Column() {
          this.userInfoArea()
          this.fontAndLogoutArea()
        }
        .width(CommonConstants.FULL_PARENT)
      }
    }
    .width(CommonConstants.FULL_PARENT)
    .layoutWeight(1)
  }

  // ---- 私有方法 ----

  /**
   * 登出：清除登录态 → 清空导航栈 → 重新入栈 LoginPage
   *
   * 三步缺一不可：
   *   1. SessionManager.clear() —— 内存中的 token/userInfo 清空 + Preferences 磁盘清空，
   *      下次启动 App 才会判定为"未登录"，走 LoginPage 分支
   *   2. pageStack.clear() —— 清掉栈上所有页面（含当前 MinePage）
   *   3. pushPathByName(LOGIN) —— 重新入栈登录页，否则 Navigation 会显示空白
   */
  private async handleLogout(): Promise<void> {
    await SessionManager.clear()
    this.pageStack.clear()
    this.pageStack.pushPathByName(RouteConstants.LOGIN, null)
    showToast($r('app.string.logout_success'), this.getUIContext(), 1000)
  }

  /**
   * 根据当前 fontSize 反查 FONT_LEVELS 中的索引（用于 Select.selected）
   * 找不到匹配档位时回退到"标准"（索引 2）
   */
  private currentFontIndex(): number {
    for (let i = 0; i < FONT_LEVELS.length; i++) {
      if (FONT_LEVELS[i].size === this.font.fontSize) {
        return i
      }
    }
    return 2
  }

  /**
   * 当前选中档位的显示文字（用于 Select.value）
   */
  private currentFontLabel(): string {
    return FONT_LEVELS[this.currentFontIndex()].label
  }
}
