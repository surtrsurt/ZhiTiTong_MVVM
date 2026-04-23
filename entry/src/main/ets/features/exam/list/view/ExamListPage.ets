/**
 * 考卷列表页（V6）
 *
 * 场景：刷题 Tab → 科目卡片"开始做题" → 进入本页
 *
 * 结构：NavDestination 子页，注册在 AppNavigation 的根栈上，
 *      push 后直接盖住 MainPage（含 Tabs），实现沉浸式浏览
 *   - 顶部：自定义标题栏（蓝底白字 + 返回按钮），视觉延续 V5 科目页
 *   - 中部：白色面板（顶部圆角），内部用 List 展示考卷项
 *
 * 导航栈：通过 @Param 从父 Builder（AppNavigation.RootRouter）注入根栈，
 *        与 V4/V5 保持"子组件由上级显式注入栈"的一致风格
 */
import CommonConstants from '../../../../common/constants/CommonConstants'
import { ExamTitleComp } from '../../../../common/components/ExamTitleComp'
import { RouteConstants } from '../../../../common/constants/RouteConstants'
import { ExamItem } from '../../../../common/mock/dto/ExamItem'
import { ExamListViewModel } from '../viewModel/ExamListViewModel'
import { ExamListItemComp } from './components/ExamListItemComp'

@ComponentV2
export struct ExamListPage {
  // 由父 Builder 显式注入的导航栈
  @Param @Require pageStack: NavPathStack

  // 持有 ViewModel
  @Local viewModel: ExamListViewModel = new ExamListViewModel()

  // 当前科目ID（从路由参数中解析）
  private subjectId: number = 0

  aboutToAppear(): void {
    // getParamByName 返回 unknown[]，as Object[] 脱 unknown
    // 取末尾元素（最新一次 push 的参数），断言为 number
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

        // 中部：白色面板承载考卷列表，顶部带圆角
        List({ space: CommonConstants.ITEM_SPACE_SMALL }) {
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
        .backgroundColor(Color.White)
        .borderRadius({
          topLeft: CommonConstants.EXAM_LIST_PANEL_RADIUS,
          topRight: CommonConstants.EXAM_LIST_PANEL_RADIUS
        })
        .padding({ top: CommonConstants.EXAM_LIST_PANEL_PADDING })
      }
      .width(CommonConstants.FULL_PARENT)
      .height(CommonConstants.FULL_PARENT)
      .backgroundColor($r('app.color.exam_subject_background'))
    }
    .hideTitleBar(true)
  }
}
