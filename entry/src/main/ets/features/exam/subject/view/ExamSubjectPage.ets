// ExamSubjectPage：刷题 Tab 的内容
// 本身不是 NavDestination 子页，只是 Tabs 的 TabContent 直接子组件
//
// 架构说明：
//   早期设计由本组件自持 examStack 并注册 EXAM_LIST 路由，
//   但方案 B 决定把所有详情页统一挂到根栈（AppNavigation），
//   所以这里只做 UI 展示，点击科目时 push 到根栈上的 EXAM_LIST

import CommonConstants from '../../../../common/constants/CommonConstants'
import { SubjectItem } from '../../../../common/mock/dto/SubjectItem'
import { SubjectListViewModel } from '../viewModel/SubjectListViewModel'
import { SubjectItemComp } from './components/SubjectItemComp'

@ComponentV2
export struct ExamSubjectPage {
  // 消费根栈；子组件通过 @Param 继续往下传
  @Consumer('pageStack') pageStack: NavPathStack = new NavPathStack()

  // 持有 ViewModel 实例
  @Local viewModel: SubjectListViewModel = new SubjectListViewModel()

  aboutToAppear(): void {
    // 进入刷题 Tab 时加载全部科目
    this.viewModel.loadSubjects()
  }

  build() {
    Column() {
      // 顶部：科目列表大标题
      Text($r('app.string.exam_subject_list'))
        .width(CommonConstants.FULL_PARENT)
        .fontSize(CommonConstants.SUBJECT_TITLE_FONT_SIZE)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
        .textAlign(TextAlign.Center)
        .margin({
          top: CommonConstants.SUBJECT_TITLE_MARGIN,
          bottom: CommonConstants.SUBJECT_TITLE_MARGIN
        })

      // 科目网格（2 列等宽）
      Grid() {
        Repeat<SubjectItem>(this.viewModel.subjectList)
          .each((subject: RepeatItem<SubjectItem>) => {
            GridItem() {
              SubjectItemComp({
                item: subject.item,
                pageStack: this.pageStack
              })
            }
          })
      }
      .width(CommonConstants.FULL_PARENT)
      .columnsTemplate('1fr 1fr')
      .columnsGap(CommonConstants.GRID_COLUMNS_GAP)
      .rowsGap(CommonConstants.GRID_ROWS_GAP)
      .padding({
        left: CommonConstants.SUBJECT_GRID_PADDING,
        right: CommonConstants.SUBJECT_GRID_PADDING
      })
    }
    .width(CommonConstants.FULL_PARENT)
    .height(CommonConstants.FULL_PARENT)
    .backgroundColor($r('app.color.exam_subject_background'))
  }
}
