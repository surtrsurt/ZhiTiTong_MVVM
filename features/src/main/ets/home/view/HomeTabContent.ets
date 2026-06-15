/**
 * 首页 Tab 内容区
 * 布局：顶部 Swiper 轮播图 + 标题/列表 + 底部"智题通"页脚
 *
 * 一多适配：按断点切形态——
 *   sm 档（手机）：参考 20260614 存档项目，淡蓝 List + 白底圆角 item，
 *                 List 自带滚动不被 swiper 挤扁（之前一多改造里 swiper+Grid 不滚动
 *                 导致第一条标题被裁、第三条被页脚盖住）
 *   md/lg/xl 档（折叠屏/平板/2in1）：保留当前一多改造，GridRow 满铺 + 大白卡 +
 *                                    Grid 按断点切列数（md 2 / lg 3 / xl 2）
 *
 * Swiper.displayCount：sm 1 / md 2 / lg 3 / xl 2
 *
 * 注意：本组件是 Tab 容器的内容，不是 NavDestination 子页
 * 点击推荐试卷后需要跳转到答题详情页，而答题详情页注册在根栈，
 * 所以这里 @Consumer 的是 AppNavigation 持有的根栈 pageStack
 */
import { CommonConstants } from '@zhititong/common'
import { ExamItem } from '@zhititong/common'
import { BreakpointSystem } from '@zhititong/common'
import { BreakpointState } from '@zhititong/common'
import { HomeViewModel } from '../viewModel/HomeViewModel'
import { ExamListItemComp } from './components/ExamListItemComp'

@ComponentV2
export struct HomeTabContent {
  // 消费根栈，push 详情页会覆盖整个 MainPage（含 Tabs）
  @Consumer('pageStack') pageStack: NavPathStack = new NavPathStack()

  // 持有 ViewModel 实例
  @Local viewModel: HomeViewModel = new HomeViewModel()

  // 一多适配：轮播图一次展示数量——sm 1 / md 2 / lg 3 / xl 2
  // 2in1（xl）与折叠屏（md）共用 2 张
  @Local swiperCount: BreakpointState<number> = BreakpointState.of({
    sm: 1, md: 2, lg: 3, xl: 2
  })

  // 一多适配：手机端走 List 分支（参考 20260614 存档项目，淡蓝 List + 白底圆角 item，
  // List 自带滚动能力不被 swiper 挤扁），平板/2in1 走 Grid 分支（一多改造的 2/3/2 列）
  @Local phoneMode: BreakpointState<boolean> = BreakpointState.of({
    sm: true, md: false, lg: false, xl: false
  })

  // 一多适配：推荐卡片容器——全部断点满铺（cardSpan=cardColumns, cardOffset=0）
  // 不居中留边：满铺让 2in1 横屏看着更舒展、避免居中卡片在宽屏显得"挤中间"
  @Local cardColumns: BreakpointState<number> = BreakpointState.of({
    sm: 4, md: 12, lg: 12, xl: 12
  })
  @Local cardSpan: BreakpointState<number> = BreakpointState.of({
    sm: 4, md: 12, lg: 12, xl: 12
  })
  @Local cardOffset: BreakpointState<number> = BreakpointState.of({
    sm: 0, md: 0, lg: 0, xl: 0
  })

  // 一多适配：推荐试卷网格列数（Grid.columnsTemplate 字符串）
  //   sm 1 列竖排 / md 2 列横排 / lg 3 列横排 / xl 2 列横排（与 md 一致）
  @Local examColumns: BreakpointState<string> = BreakpointState.of({
    sm: '1fr',
    md: '1fr 1fr',
    lg: '1fr 1fr 1fr',
    xl: '1fr 1fr'
  })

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
    // 订阅断点：断点变化时 BreakpointSystem 自动调 state.update()
    BreakpointSystem.getInstance().attach(this.swiperCount)
    BreakpointSystem.getInstance().attach(this.phoneMode)
    BreakpointSystem.getInstance().attach(this.cardColumns)
    BreakpointSystem.getInstance().attach(this.cardSpan)
    BreakpointSystem.getInstance().attach(this.cardOffset)
    BreakpointSystem.getInstance().attach(this.examColumns)
  }

  aboutToDisappear(): void {
    // 取消订阅
    BreakpointSystem.getInstance().detach(this.swiperCount)
    BreakpointSystem.getInstance().detach(this.phoneMode)
    BreakpointSystem.getInstance().detach(this.cardColumns)
    BreakpointSystem.getInstance().detach(this.cardSpan)
    BreakpointSystem.getInstance().detach(this.cardOffset)
    BreakpointSystem.getInstance().detach(this.examColumns)
  }

  build() {
    Column() {
      // 顶部：轮播图（displayCount 按断点切 1/2/3/2）
      Swiper() {
        ForEach(this.swiperList, (swiper: Resource) => {
          Image(swiper)
            .width(CommonConstants.FULL_PARENT)
            .height(CommonConstants.SWIPER_IMAGE_HEIGHT)
        })
      }
      .itemSpace(CommonConstants.ITEM_SPACE_LARGE)
      .autoPlay(true)
      .displayCount(this.swiperCount.value)

      // 中间：按断点分发——sm 走 List 分支（参考 20260614 存档项目），
      // md/lg/xl 走 Grid 分支（保留一多改造的大白卡 + 多列）
      if (this.phoneMode.value) {
        this.phoneBody()
      } else {
        this.cardBody()
      }

      // 底部：智题通页脚（仅平板/2in1 显示，手机端不显示——存档项目本就没有此页脚）
      if (!this.phoneMode.value) {
        Text($r('app.string.EntryAbility_label'))
          .width(CommonConstants.FULL_PARENT)
          .textAlign(TextAlign.Center)
          .fontSize(14)
          .fontColor(Color.Gray)
          .padding(CommonConstants.ITEM_SPACE)
      }
    }
    .width(CommonConstants.FULL_PARENT)
    .height(CommonConstants.FULL_PARENT)
    .backgroundColor($r('app.color.home_bg_color'))
  }

  // sm 档手机端：参考 20260614 存档项目——淡蓝 List 背景 + 白底圆角 item，
  // List 自带滚动能力，330vp swiper + 标题 + 5 条 100vp item 超出屏幕部分可滚，
  // 不再被 Grid 不滚动"挤扁"导致第一条标题被裁、第三条被页脚盖住
  @Builder
  phoneBody() {
    Text($r('app.string.recommend'))
      .width(CommonConstants.FULL_PARENT)
      .fontSize(CommonConstants.HOME_EXAM_TITLE_SIZE)
      .fontWeight(FontWeight.Bold)
      .fontColor(Color.Black)
      .padding({
        left: CommonConstants.HOME_EXAM_TITLE_MARGIN,
        top: CommonConstants.HOME_EXAM_TITLE_MARGIN
      })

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

  // md/lg/xl 档：保留当前一多改造——GridRow + GridCol 居中容器 + 大白卡 + 按断点切列数 Grid
  // 不设 layoutWeight(1)：让 Grid 按"行数 × 格高 + 间距"自然撑高，
  // 避免在 lg/xl 档下 Grid 撑满列把底部"智题通"页脚挤到屏幕外
  @Builder
  cardBody() {
    GridRow({
      columns: this.cardColumns.value,
      gutter: 0
    }) {
      GridCol({
        span: this.cardSpan.value,
        offset: this.cardOffset.value
      }) {
        Column() {
          Text($r('app.string.recommend'))
            .width(CommonConstants.FULL_PARENT)
            .fontSize(CommonConstants.HOME_EXAM_TITLE_SIZE)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.Black)
            .padding({
              left: CommonConstants.HOME_EXAM_TITLE_MARGIN,
              top: CommonConstants.HOME_EXAM_TITLE_MARGIN
            })

          Grid() {
            Repeat<ExamItem>(this.viewModel.examList)
              .each((item: RepeatItem<ExamItem>) => {
                GridItem() {
                  ExamListItemComp({
                    exam: item.item,
                    pageStack: this.pageStack
                  })
                }
              })
          }
          .width(CommonConstants.FULL_PARENT)
          .columnsTemplate(this.examColumns.value)
          .columnsGap(CommonConstants.ITEM_SPACE)
          .rowsGap(CommonConstants.ITEM_SPACE)
          .padding(CommonConstants.EXAM_LIST_PADDING)
        }
        .width(CommonConstants.FULL_PARENT)
        .height(CommonConstants.FULL_PARENT)
        .backgroundColor(Color.White)
        .borderRadius(CommonConstants.ANSWER_RESULT_PANEL_RADIUS)
      }
    }
    .layoutWeight(1)
    .padding({
      left: CommonConstants.ITEM_SPACE_LARGE,
      right: CommonConstants.ITEM_SPACE_LARGE,
      top: CommonConstants.ITEM_SPACE_LARGE
    })
  }
}
