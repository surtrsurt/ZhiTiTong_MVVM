// 主页面（Tab 容器）
// 本身是根栈上的一个 NavDestination；当 root 栈 push 详情页时，
// 详情页会盖住整个 MainPage（含 Tabs），形成沉浸式体验
//
// 三个 Tab 内容直接是 @ComponentV2 子组件，不再各自嵌套 Navigation，
// 所有跨 Tab 的详情页统一由 AppNavigation 的根栈接管
//
// 跨 Tab 跳转：通过 NavigationEvents 监听 switchToTab 事件，
// 首页 ExamListItemComp 点击"开始做题"时触发，MainPage 把 currentIndex 改成目标 Tab

import { CommonConstants, NavigationEvents } from '@zhititong/common'
import { HomeTabContent, ExamSubjectPage, MinePage } from '@zhititong/features'

@Entry
@ComponentV2
export struct MainPage {
  // 根栈（RootDomain），用于应用级跳转
  @Consumer('pageStack') pageStack: NavPathStack = new NavPathStack()

  // Tab 选中下标
  @Local currentIndex: number = 0

  // 刷题 Tab 激活回调：ExamSubjectPage 在 aboutToAppear 里注册，
  // 当用户切到刷题 Tab 时（无论 emit 触发还是手动点击 TabBar）都调它，
  // 让 ExamSubjectPage 消费 AppStorage 的 pendingSubjectId / pendingExamId
  private activateHandler: ((tabIndex: number) => void) | null = null

  aboutToAppear(): void {
    // 监听跨 Tab 跳转事件（如首页"开始做题" → 切到刷题 Tab）
    NavigationEvents.onSwitchToTab((tabIndex: number) => {
      this.currentIndex = tabIndex
      // emit 路径：直接调 ExamSubjectPage 注册的回调，
      // 避免依赖 Tabs.onChange 在 emit 后才异步触发
      if (tabIndex === 1 && this.activateHandler) {
        this.activateHandler(tabIndex)
      }
    })
  }

  aboutToDisappear(): void {
    // 注销监听，避免泄漏
    NavigationEvents.offSwitchToTab()
  }

  build() {
    NavDestination() {
      Tabs({
        barPosition: BarPosition.End,
        index: this.currentIndex!!
      }) {
        TabContent() {
          // 首页 Tab 内容（Swiper + 推荐列表）
          HomeTabContent()
        }
        .tabBar(this.TabBuilder($r('app.string.recommend'), $r('app.media.home'), $r('app.media.home_active'), 0))

        TabContent() {
          // 刷题 Tab 内容（科目网格）
          // 把"激活回调"注册钩子传给 ExamSubjectPage，它在 aboutToAppear 时反向注册 handler
          ExamSubjectPage({
            registerActivateHandler: (handler: (tabIndex: number) => void) => {
              this.activateHandler = handler
            }
          })
        }
        .tabBar(this.TabBuilder($r('app.string.exam'), $r('app.media.exam'), $r('app.media.exam_active'), 1))

        TabContent() {
          // 个人中心 Tab 内容
          MinePage()
        }
        .tabBar(this.TabBuilder($r('app.string.user_center'), $r('app.media.user'), $r('app.media.user_active'), 2))
      }
      .width(CommonConstants.FULL_PARENT)
      .height(CommonConstants.FULL_PARENT)
      .backgroundColor($r('app.color.tab_bg_color'))
      .onChange((index: number) => {
        this.currentIndex = index
        // Tabs.onChange 路径：用户手动切到刷题 Tab 也调回调（不只是 emit 触发的情况）
        if (index === 1 && this.activateHandler) {
          this.activateHandler(index)
        }
      })
    }
    .hideTitleBar(true)
  }

  @Builder
  TabBuilder(title: ResourceStr, icon: ResourceStr, activeIcon: ResourceStr, index: number) {
    Row() {
      if (this.currentIndex === index) {
        // 选中状态：只显示图标，占满整个高度
        Image(activeIcon)
          .objectFit(ImageFit.Contain)
          .width('100%')
          .height('100%')
      } else {
        // 未选中状态：显示图标+文字
        Column({ space: CommonConstants.ITEM_SPACE_SMALL }) {
          Image(icon)
            .objectFit(ImageFit.Contain)
            .aspectRatio(1)
            .layoutWeight(1)
          Text(title)
            .fontColor($r('app.color.tab_text_color'))
            .fontSize(CommonConstants.TAB_TEXT_SIZE)
        }
        .width('100%')
      }
    }
    .height(CommonConstants.TAB_HEIGHT)
  }
}
