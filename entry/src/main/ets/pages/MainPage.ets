// 主页面（Tab 容器）
// 本身是根栈上的一个 NavDestination；当 root 栈 push 详情页时，
// 详情页会盖住整个 MainPage（含 Tabs），形成沉浸式体验
//
// 三个 Tab 内容直接是 @ComponentV2 子组件，不再各自嵌套 Navigation，
// 所有跨 Tab 的详情页统一由 AppNavigation 的根栈接管

import CommonConstants from '../common/constants/CommonConstants'
import { HomeTabContent } from '../features/home/view/HomeTabContent'
import { ExamSubjectPage } from '../features/exam/subject/view/ExamSubjectPage'
import { MinePage } from '../features/mine/view/MinePage'

@Entry
@ComponentV2
export struct MainPage {
  // 根栈（RootDomain），用于应用级跳转
  @Consumer('pageStack') pageStack: NavPathStack = new NavPathStack()

  // Tab 选中下标
  @Local currentIndex: number = 0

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
          ExamSubjectPage()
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
