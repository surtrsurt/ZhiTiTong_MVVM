/**
 * 考卷列表页
 *
 * 一多适配说明：
 *   本页是单列 NavDestination——不做内嵌双列。
 *   平板/2in1 上的"左科目 + 中习题列表 + 右在线答题"三列布局由 ExamSubjectPage 持有 subjectStack/detailStack 双栈 + GridRow 实现，
 *   本页只负责被 subjectStack 渲染到中列。
 *   sm/md 档（NavigationMode.Stack 单列）下，本页通过 pageStack 直接 push ExamDetail 盖住 MainPage。
 */
import { CommonConstants } from '@zhititong/common'
import { ExamTitleComp } from '@zhititong/common'
import { RouteConstants } from '@zhititong/common'
import { ExamItem } from '@zhititong/common'
import { ExamListViewModel } from '../viewModel/ExamListViewModel'
import { ExamListItemComp } from './components/ExamListItemComp'

@ComponentV2
export struct ExamListPage {
  // 当前所在栈（subjectStack 或 pageStack）——用于 pop 返回科目网格
  @Param @Require pageStack: NavPathStack
  // 详情栈——平板 lg 档 triple 模式下点击试卷推 ExamDetail 到此栈进右列
  // Home Tab 入口默认传空栈（不会用到）
  @Consumer('detailStack') detailStack: NavPathStack = new NavPathStack()
  // 一多形态：'triple' 时 ExamListItemComp 推 detailStack（右列）；其它推 pageStack
  // Home Tab 入口默认 '' 走 pageStack
  @Param layoutMode: string = ''

  // 持有 ViewModel
  @Local viewModel: ExamListViewModel = new ExamListViewModel()

  // 当前科目ID（从路由参数中解析）
  private subjectId: number = 0

  aboutToAppear(): void {
    // 从路由参数解析当前科目ID
    const params = this.pageStack.getParamByName(RouteConstants.EXAM_LIST) as Object[]
    if (params.length > 0) {
      this.subjectId = params[params.length - 1] as number
    }
    this.viewModel.loadExams(this.subjectId)
  }

  build() {
    NavDestination() {
      Column() {
        // 顶部：自定义标题栏
        ExamTitleComp({
          titleText: $r('app.string.exam_list'),
          back: $r('app.media.back'),
          backAction: () => {
            this.pageStack.pop()
          }
        })

        // 公共列表区
        this.listArea()
      }
      .width(CommonConstants.FULL_PARENT)
      .height(CommonConstants.FULL_PARENT)
      .backgroundColor($r('app.color.exam_subject_background'))
    }
    .hideTitleBar(true)
  }

  // 公共列表区
  @Builder
  private listArea() {
    List({ space: CommonConstants.ITEM_SPACE_SMALL }) {
      Repeat<ExamItem>(this.viewModel.examList)
        .each((item: RepeatItem<ExamItem>) => {
          ListItem() {
            ExamListItemComp({
              exam: item.item,
              pageStack: this.pageStack,
              detailStack: this.detailStack,
              layoutMode: this.layoutMode
            })
          }
        })
    }
    .width(CommonConstants.FULL_PARENT)
    .layoutWeight(1)
    .backgroundColor(Color.White)
    .borderRadius({
      topLeft: CommonConstants.EXAM_LIST_PANEL_RADIUS,
      topRight: CommonConstants.EXAM_LIST_PANEL_RADIUS
    })
    .padding({ top: CommonConstants.EXAM_LIST_PANEL_PADDING })
  }
}
