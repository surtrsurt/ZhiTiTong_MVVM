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

  // Tabs 控制器：服务卡片跳转场景下用它延迟切 Tab
  // 不能在 aboutToAppear 直接改 currentIndex = 1——
  // 那会让 Tabs 在初始化帧就 layout 三列 + 推 NavDestination，
  // GridCol 还没 measure 完，NavDestination 拿不到正确宽度就会"全屏化"挡住点击
  // 用 TabsController.changeIndex 走"先稳定再切换"路径，和推荐页跳转的时序一致
  private tabsController: TabsController = new TabsController()

  // 刷题 Tab 激活回调：ExamSubjectPage 在 aboutToAppear 里注册，
  // 当用户切到刷题 Tab 时（无论 emit 触发还是手动点击 TabBar）都调它，
  // 让 ExamSubjectPage 消费 AppStorage 的 pendingSubjectId / pendingExamId
  private activateHandler: ((tabIndex: number) => void) | null = null

  aboutToAppear(): void {
    // 8.3.6：服务卡片跳转场景——如果 AppStorage 有 pendingSubjectId，
    // 说明是从服务卡片点试卷跳过来的。
    // 用 TabsController + setTimeout(0) 延迟一帧切到刷题 Tab：
    //   - 让 Tabs 先以 index=0 稳定完成第一帧布局（三列 GridCol measure 完毕）
    //   - 再走正常的"切换"流程 → Tabs.onChange → ExamSubjectPage 首次可见 → 推栈
    //   - 此时 NavDestination 能拿到正确的 40% 宽度，不会溢出
    if ((AppStorage.get<number>('pendingSubjectId') ?? 0) > 0) {
      setTimeout(() => {
        this.tabsController.changeIndex(1)
      }, 0)
    }

    // 监听跨 Tab 跳转事件（如首页"开始做题" → 切到刷题 Tab）
    NavigationEvents.onSwitchToTab((tabIndex: number) => {
      this.currentIndex = tabIndex
      // emit 路径：直接调 ExamSubjectPage 注册的回调，
      // 避免依赖 Tabs.onChange 在 emit 后才异步触发
      if (tabIndex === 1 && this.activateHandler) {
        this.activateHandler(tabIndex)
      }
    })

    // 8.3.6：主动检查 AppStorage 里的 pending 数据
    // 处理冷启动场景——EntryAbility 在 onCreate 里 emit 事件时，MainPage 还没注册监听，
    // 事件会丢；现在改用 AppStorage 持久化 + 启动时主动消费，能稳定工作
    if (this.activateHandler) {
      this.activateHandler(1)
    }
  }

  aboutToDisappear(): void {
    // 注销监听，避免泄漏
    NavigationEvents.offSwitchToTab()
  }

  build() {
    NavDestination() {
      Tabs({
        controller: this.tabsController,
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
        // 服务卡片冷启动用 setTimeout(0) 延一拍——程序化 changeIndex 触发 onChange 时，
        // TabContent(1) 的 aboutToAppear 还没跑完，handler 还是 null
        // 延到下一帧，aboutToAppear 注册完 handler 再调，push 才生效
        if (index === 1) {
          setTimeout(() => {
            if (this.activateHandler) {
              this.activateHandler(index)
            }
          }, 0)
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
