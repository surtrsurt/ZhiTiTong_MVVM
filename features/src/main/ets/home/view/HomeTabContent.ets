/**
 * 首页 Tab 内容区
 * 布局：顶部 Swiper 轮播图 + 居中白色卡片（推荐标题 / 推荐试卷列表 / 刷新按钮）+ 底部"智题通"页脚
 *
 * 8.3.3 一多适配：按断点动态调整容器组件的展示能力
 *   - Swiper.displayCount：sm=1 / md=2 / lg=3 / xl=3 张轮播图
 *   - 居中卡片容器：sm 满 / md 居中 6+1 / lg 居中 8+2 / xl 居中 10+1
 *   - 卡片内"刷新"按钮固定在卡片底部（layoutWeight 让 List 自适应，Button 不被遮挡）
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

  // 8.3.3 一多适配：轮播图一次展示数量——sm 1 / md 2 / lg 3 / xl 3
  @Local swiperCount: BreakpointState<number> = BreakpointState.of({
    sm: 1, md: 2, lg: 3, xl: 3
  })

  // 8.3.3 一多适配：居中卡片容器
  //   sm/md 小屏居中（4/4 / 6+1）；lg/xl 大屏满铺（12/12 offset 0）
  // 大屏不再"8+2 / 10+1 留边"——参考图 3 整张白卡撑到屏宽，5 张推荐卡横排铺满不留空
  @Local cardColumns: BreakpointState<number> = BreakpointState.of({
    sm: 4, md: 8, lg: 12, xl: 12
  })
  @Local cardSpan: BreakpointState<number> = BreakpointState.of({
    sm: 4, md: 6, lg: 12, xl: 12
  })
  @Local cardOffset: BreakpointState<number> = BreakpointState.of({
    sm: 0, md: 1, lg: 0, xl: 0
  })

  // 8.3.3 一多适配：推荐试卷网格列数（Grid.columnsTemplate 字符串）
  //   sm 1 列竖排 / md 2 列横排 / lg 3 列横排 / xl 3 列横排
  // 一行 3 张让 2in1 桌面"横着排过去"——不再每张占满全宽
  @Local examColumns: BreakpointState<string> = BreakpointState.of({
    sm: '1fr',
    md: '1fr 1fr',
    lg: '1fr 1fr 1fr',
    xl: '1fr 1fr 1fr'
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
    BreakpointSystem.getInstance().attach(this.cardColumns)
    BreakpointSystem.getInstance().attach(this.cardSpan)
    BreakpointSystem.getInstance().attach(this.cardOffset)
    BreakpointSystem.getInstance().attach(this.examColumns)
  }

  aboutToDisappear(): void {
    // 取消订阅
    BreakpointSystem.getInstance().detach(this.swiperCount)
    BreakpointSystem.getInstance().detach(this.cardColumns)
    BreakpointSystem.getInstance().detach(this.cardSpan)
    BreakpointSystem.getInstance().detach(this.cardOffset)
    BreakpointSystem.getInstance().detach(this.examColumns)
  }

  build() {
    Column() {
      // 顶部：轮播图（displayCount 按断点切 1/2/3）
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

      // 居中卡片容器（GridRow + GridCol 按断点切 6+1 / 8+2 / 10+1）
      GridRow({
        columns: this.cardColumns.value,
        gutter: 0
      }) {
        GridCol({
          span: this.cardSpan.value,
          offset: this.cardOffset.value
        }) {
          // 白色卡片
          Column() {
            // 推荐标题
            Text($r('app.string.recommend'))
              .width(CommonConstants.FULL_PARENT)
              .fontSize(CommonConstants.HOME_EXAM_TITLE_SIZE)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.Black)
              .padding({
                left: CommonConstants.HOME_EXAM_TITLE_MARGIN,
                top: CommonConstants.HOME_EXAM_TITLE_MARGIN
              })

            // 推荐试卷列表——8.3.3 一多改造：List 换 Grid，按断点切列数（sm 1 / md 2 / lg 3 / xl 3）
            // 一行 3 张让大屏桌面"横着排过去"——每张卡片自然变窄，更符合宽屏阅读节奏
            // 不设 layoutWeight(1)：让 Grid 按"行数 × 格高 + 间距"自然撑高，
            // 避免在 lg/xl 档下 Grid 撑满列把底部"智题通"页脚挤到屏幕外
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

      // 底部：智题通页脚
      Text($r('app.string.EntryAbility_label'))
        .width(CommonConstants.FULL_PARENT)
        .textAlign(TextAlign.Center)
        .fontSize(14)
        .fontColor(Color.Gray)
        .padding(CommonConstants.ITEM_SPACE)
    }
    .width(CommonConstants.FULL_PARENT)
    .height(CommonConstants.FULL_PARENT)
    .backgroundColor($r('app.color.home_bg_color'))
  }
}
