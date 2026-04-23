/**
 * 个人中心（V9）
 *
 * 结构：三个 Tab 之一，直接渲染用户中心内容（不再下钻到子页）
 *   - 蓝色渐变背景（user_bg）
 *   - 顶部：圆形头像（user_icon）+ 用户名
 *   - 中部：白色统计卡片（已答题目 / 错题数量），红色数字突出
 *   - 底部：登出行（带 > 箭头），点击清栈回到登录页
 *
 * 教学简化：
 *   - 不做字体大小设置（AppStorageV2 是第 5 章内容，暂不引入）
 *   - 登出仅清空根栈，让默认的 LoginPage 重新露出；真实项目还会清 Token 等
 */
import CommonConstants from '../../../common/constants/CommonConstants'
import { showToast } from '../../../common/utils/Toast'
import { UserCenterViewModel } from '../viewModel/UserCenterViewModel'

@ComponentV2
export struct MinePage {
  // 消费根栈：登出时清栈回到登录页
  @Consumer('pageStack') pageStack: NavPathStack = new NavPathStack()

  // 持有 ViewModel
  @Local viewModel: UserCenterViewModel = new UserCenterViewModel()

  // 页面首次创建时加载一次
  // 后续 V7 答题时 mockStore.submitAnswer 会直接改 UserStats 的 @Trace 字段，
  // 不需要在这里主动刷新——响应式框架自动把变更传播到 UI
  aboutToAppear(): void {
    this.viewModel.load()
  }

  build() {
    Column() {
      // ---- 顶部：头像 + 用户名 ----
      Column({ space: CommonConstants.ITEM_SPACE_SMALL }) {
        Image($r('app.media.user_icon'))
          .width(CommonConstants.USER_ICON_WIDTH)
          .aspectRatio(1)
        Text(this.viewModel.userStats.username)
          .fontSize(CommonConstants.USER_NAME_SIZE)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Bold)
      }
      .margin({ top: CommonConstants.USER_INFO_TOP_MARGIN })

      // ---- 中部：统计卡片 ----
      Row() {
        // 左：已答题目
        Column({ space: CommonConstants.ITEM_SPACE_SMALL }) {
          Text(`${this.viewModel.userStats.totalAnswers}`)
            .fontSize(CommonConstants.ANSWER_COUNT_SIZE)
            .fontWeight(FontWeight.Bold)
            .fontColor(CommonConstants.ANSWER_COUNT_COLOR)
          Text($r('app.string.answered_questions'))
            .fontSize(CommonConstants.ANSWER_COUNT_LABEL_SIZE)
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
            .fontSize(CommonConstants.ANSWER_COUNT_SIZE)
            .fontWeight(FontWeight.Bold)
            .fontColor(CommonConstants.ANSWER_COUNT_COLOR)
          Text($r('app.string.wrong_questions'))
            .fontSize(CommonConstants.ANSWER_COUNT_LABEL_SIZE)
        }
        .layoutWeight(1)
      }
      .width(CommonConstants.USER_CENTER_WIDTH)
      .height(CommonConstants.ANSWER_COUNT_HEIGHT)
      .backgroundColor(Color.White)
      .borderRadius(CommonConstants.ANSWER_COUNT_RADIUS)
      .justifyContent(FlexAlign.SpaceAround)
      .margin({ top: CommonConstants.ANSWER_COUNT_TOP_MARGIN })

      // ---- 底部：登出行 ----
      // 与设计稿一致：顶部/底部各一条白色细线，中间左"登出"右">"箭头
      Row() {
        Text('登出')
          .fontSize(CommonConstants.LOGOUT_FONT_SIZE)
          .fontColor(Color.White)
        Image($r('app.media.ic_arrow_right'))
          .width(CommonConstants.LOGOUT_ARROW_WIDTH)
          .aspectRatio(1)
      }
      .width(CommonConstants.USER_CENTER_WIDTH)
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
      .onClick(() => this.handleLogout())
    }
    .width(CommonConstants.FULL_PARENT)
    .height(CommonConstants.FULL_PARENT)
    .alignItems(HorizontalAlign.Center)
    .backgroundImage($r('app.media.user_bg'))
    .backgroundImageSize(ImageSize.Cover)
  }

  // ---- 私有方法 ----

  /**
   * 登出：清空根导航栈，让 Navigation 的默认子组件（LoginPage）重新露出
   * 由于 AppNavigation 把 LoginPage 作为 Navigation 的直接子节点渲染，
   * 只要栈内所有 push 的页面被清空，就会自动回到登录页
   */
  private handleLogout(): void {
    this.pageStack.clear()
    showToast($r('app.string.logout_success'), this.getUIContext(), 1000)
  }
}
