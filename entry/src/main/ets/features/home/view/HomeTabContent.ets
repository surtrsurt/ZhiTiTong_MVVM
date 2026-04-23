/**
 * 首页 Tab 内容区
 * 布局：顶部 Swiper 轮播图 + 随机试卷标题 + 推荐试卷列表
 *
 * 注意：本组件是 Tab 容器的内容，不是 NavDestination 子页
 * 点击推荐试卷后需要跳转到答题详情页，而答题详情页注册在根栈，
 * 所以这里 @Consumer 的是 AppNavigation 持有的根栈 pageStack
 */
import CommonConstants from '../../../common/constants/CommonConstants'
import { ExamItem } from '../../../common/mock/dto/ExamItem'
import { HomeViewModel } from '../viewModel/HomeViewModel'
import { ExamListItemComp } from './components/ExamListItemComp'

@ComponentV2
export struct HomeTabContent {
  // 消费根栈，push 详情页会覆盖整个 MainPage（含 Tabs）
  @Consumer('pageStack') pageStack: NavPathStack = new NavPathStack()

  // 持有 ViewModel 实例
  @Local viewModel: HomeViewModel = new HomeViewModel()

  // 轮播图资源列表（UI 资源属于 View 层）
  private swiperList: Resource[] = [
    $r('app.media.swiper1'),
    $r('app.media.swiper2'),
    $r('app.media.swiper3'),
    $r('app.media.swiper4'),
    $r('app.media.swiper5'),
    $r('app.media.swiper6')
  ]

  aboutToAppear(): void {
    // 加载随机推荐试卷
    this.viewModel.loadRecommend(5)
  }

  build() {
    Column({ space: CommonConstants.ITEM_SPACE_LARGE }) {
      // 顶部：轮播图
      Swiper() {
        ForEach(this.swiperList, (swiper: Resource) => {
          Image(swiper)
            .width(CommonConstants.FULL_PARENT)
            .height(CommonConstants.SWIPER_IMAGE_HEIGHT)
        })
      }
      .itemSpace(CommonConstants.ITEM_SPACE_LARGE)
      .autoPlay(true)
      .displayCount(1)

      // 中间：随机试卷标题
      Text($r('app.string.random_exam_title'))
        .width(CommonConstants.FULL_PARENT)
        .fontSize(CommonConstants.HOME_EXAM_TITLE_SIZE)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
        .margin({ left: CommonConstants.HOME_EXAM_TITLE_MARGIN })

      // 底部：推荐试卷列表
      List({ space: CommonConstants.ITEM_SPACE }) {
        Repeat<ExamItem>(this.viewModel.examList)
          .each((item: RepeatItem<ExamItem>) => {
            ListItem() {
              ExamListItemComp({
                exam: item.item,
                pageStack: this.pageStack
              })
            }
          })
      }
      .width(CommonConstants.FULL_PARENT)
      .layoutWeight(1)
      .backgroundColor($r('app.color.tab_bg_color'))
      .padding(CommonConstants.EXAM_LIST_PADDING)
    }
    .width(CommonConstants.FULL_PARENT)
    .height(CommonConstants.FULL_PARENT)
    .backgroundColor($r('app.color.home_bg_color'))
  }
}
