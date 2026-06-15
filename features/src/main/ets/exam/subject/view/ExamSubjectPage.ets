// 刷题 Tab 的内容
// 本身不是 NavDestination 子页，而是被 MainPage 的 Tabs 包成 TabContent
//
// 架构：
//   sm 档（手机）单列：subject 网格占满，点开 push 到 subjectStack 走单页栈
//   md/xl 档 2in1 双列 50/50：左 subject 网格 + 右 detailStack（无则 subjectStack）
//   lg 档 平板 3 列 20/40/40：左 subject 网格 + 中 subjectStack + 右 detailStack（条件渲染）
//
// 双栈分工：
//   subjectStack：ExamList / AnswerResult（科目→习题列表→答题结果）
//   detailStack：ExamDetail（独立的"在线答题"列）
//
// 底部 Tab 始终满宽——由 MainPage 的 Tabs 持有，本组件只渲染上半屏

import { CommonConstants, NavigationEvents } from '@zhititong/common'
import { SubjectItem } from '@zhititong/common'
import { RouteConstants } from '@zhititong/common'
import { BreakpointSystem } from '@zhititong/common'
import { BreakpointState } from '@zhititong/common'
import { SubjectListViewModel } from '../viewModel/SubjectListViewModel'
import { SubjectItemComp } from './components/SubjectItemComp'
import { ExamListPage } from '../../list/view/ExamListPage'
import { ExamDetailPage } from '../../detail/view/ExamDetailPage'
import { AnswerResultPage } from '../../result/view/AnswerResultPage'

@ComponentV2
export struct ExamSubjectPage {
  // 消费根栈外的"刷题域栈"（AppNavigation 注入）——承载 ExamList / AnswerResult
  @Consumer('subjectStack') subjectStack: NavPathStack = new NavPathStack()
  // 消费 AppNavigation 注入的"详情栈"——承载 ExamDetail
  // 上提到 AppNavigation 与 subjectStack 同层@Provider——避免 ExamSubjectPage 重建时栈实例被替换导致内容丢失
  @Consumer('detailStack') detailStack: NavPathStack = new NavPathStack()

  // 持有 ViewModel
  @Local viewModel: SubjectListViewModel = new SubjectListViewModel()

  // 当前选中科目 ID（用于左列科目网格高亮 + 中列展示对应列表）
  // 0 = 无选中（默认初始态）；用户在 subjectStack 推送 ExamList 时也会更新
  @Local selectedSubjectId: number = 0

  // 一多形态业务值
  //   'single' = sm 档单列（手机）
  //   'dual'   = md/xl 档双列 50/50（折叠屏 / 2in1）
  //   'triple' = lg 档三列 20/40/40（平板）
  // 2in1 设备走 dual 而不是 triple——与推荐页 2 列横排保持一致
  @Local layoutMode: BreakpointState<string> = BreakpointState.of({
    sm: 'single',
    md: 'dual',
    lg: 'triple',
    xl: 'dual'
  })

  // 8.3.x 跨 Tab 跳转注册：把"切到本 Tab 时要做什么"的回调暴露给 MainPage
  //   - MainPage 在 emit switchToTab / Tabs.onChange 时调它，触发 pending 消费
  //   - 比 emitter 更直接：MainPage → ExamSubjectPage 单向调用，无中间 broker
  @Event registerActivateHandler: (handler: (tabIndex: number) => void) => void = () => {}

  aboutToAppear(): void {
    this.viewModel.loadSubjects()
    BreakpointSystem.getInstance().attach(this.layoutMode)

    // 向 MainPage 注册激活回调
    this.registerActivateHandler(this.handleSwitchToTab)
  }

  aboutToDisappear(): void {
    BreakpointSystem.getInstance().detach(this.layoutMode)
  }

  /**
   * 跨 Tab 跳转处理：被 MainPage 在切到本 Tab 时调用
   *   - 消费 AppStorage 的 pendingSubjectId / pendingExamId
   *   - subjectStack push ExamList（dual/triple 模式生效）
   *   - triple 模式：detailStack 再 push ExamDetail（右列直接打开答题）
   *   - dual 模式：subjectStack 再 push ExamDetail（覆盖 ExamList 在右列展示答题）
   *   - single 模式不推 ExamList：避免整屏盖住科目网格导致用户无法切其他科目
   */
  private handleSwitchToTab = (tabIndex: number): void => {
    if (tabIndex !== 1) {
      return
    }
    const pendingSubjectId = NavigationEvents.consumePendingSubjectId()
    const pendingExamId = NavigationEvents.consumePendingExamId()
    if (pendingSubjectId > 0) {
      this.selectedSubjectId = pendingSubjectId
      if (this.layoutMode.value === 'triple') {
        this.subjectStack.pushPathByName(RouteConstants.EXAM_LIST, pendingSubjectId)
        if (pendingExamId > 0) {
          this.detailStack.pushPathByName(RouteConstants.EXAM_DETAIL, pendingExamId)
        }
      } else if (this.layoutMode.value === 'dual') {
        this.subjectStack.pushPathByName(RouteConstants.EXAM_LIST, pendingSubjectId)
        if (pendingExamId > 0) {
          this.subjectStack.pushPathByName(RouteConstants.EXAM_DETAIL, pendingExamId)
        }
      }
      // single 模式不推 ExamList——subject 网格保留在最上层（整屏），
      // 用户可直接点选其他科目（点中目标科目再进 ExamList）
    }
  }

  build() {
    if (this.layoutMode.value === 'triple') {
      this.tripleLayout()
    } else if (this.layoutMode.value === 'dual') {
      this.dualLayout()
    } else {
      this.singleLayout()
    }
  }

  // 单列（sm 档手机）：subjectStack 包一层 Navigation，默认显示科目网格
  // 点开科目卡片 push 到 subjectStack，栈顶页盖住网格
  @Builder
  private singleLayout() {
    Navigation(this.subjectStack) {
      this.subjectArea('1fr 1fr')
    }
    .mode(NavigationMode.Stack)
    .navDestination(this.SubjectRouter)
    .hideTitleBar(true)
  }

  // 双列（md/xl 档折叠屏 / 2in1）：左 subject 网格 50% + 右 subjectStack 50%
  // dual 模式下 ExamDetail 也走 subjectStack（与 ExamList / AnswerResult 同列轮替）
  // 不用 detailStack——dual 只有右一列，detail 与 list/result 互斥显示
  // Navigation 直接放 Row 子（不再裹 Column）——让 subjectStack pushPath 后 Navigation 立即响应
  // 左列内部 2 列（'1fr 1fr'）：2 张科目卡横排展示——参考图 1
  @Builder
  private dualLayout() {
    Row() {
      // 左列：科目网格（内部 2 列）
      Column() {
        this.subjectArea('1fr 1fr')
      }
      .layoutWeight(1)
      .height(CommonConstants.FULL_PARENT)
      .backgroundColor($r('app.color.exam_subject_background'))

      // 右列：Navigation 直接当 Row 子，layoutWeight 1 占 50%
      Navigation(this.subjectStack) {
        this.emptyHint()
      }
      .layoutWeight(1)
      .height(CommonConstants.FULL_PARENT)
      .mode(NavigationMode.Stack)
      .navDestination(this.SubjectRouter)
      .hideTitleBar(true)
    }
    .width(CommonConstants.FULL_PARENT)
    .height(CommonConstants.FULL_PARENT)
  }

  // 三列（lg 档平板）：左 subject 20% + 中 subjectStack 40% + 右 detailStack 40%
  // triple 模式下 ExamDetail 单独走 detailStack，与 list / result 并列显示
  @Builder
  private tripleLayout() {
    GridRow({ columns: 5, gutter: 0 }) {
      // 左列：subject 网格（span=1，占 20%）
      GridCol({ span: 1 }) {
        Column() {
          this.subjectArea('1fr')
        }
        .width(CommonConstants.FULL_PARENT)
        .height(CommonConstants.FULL_PARENT)
        .backgroundColor($r('app.color.exam_subject_background'))
      }

      // 中列：subjectStack（span=2，占 40%）——习题列表 / 答题结果
      GridCol({ span: 2 }) {
        Navigation(this.subjectStack) {
          this.emptyHint()
        }
        .width(CommonConstants.FULL_PARENT)
        .height(CommonConstants.FULL_PARENT)
        .mode(NavigationMode.Stack)
        .navDestination(this.SubjectRouter)
        .hideTitleBar(true)
      }

      // 右列：detailStack（span=2，占 40%）——在线答题
      // 空时显示提示，有内容时 NavDestination 自动覆盖
      GridCol({ span: 2 }) {
        Navigation(this.detailStack) {
          this.emptyHint()
        }
        .width(CommonConstants.FULL_PARENT)
        .height(CommonConstants.FULL_PARENT)
        .mode(NavigationMode.Stack)
        .navDestination(this.DetailRouter)
        .hideTitleBar(true)
      }
    }
    .width(CommonConstants.FULL_PARENT)
    .height(CommonConstants.FULL_PARENT)
  }

  // 科目网格区——参数化 columnsTemplate 适配不同列数
  @Builder
  private subjectArea(columnsTemplate: string) {
    Column() {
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

      Grid() {
        Repeat<SubjectItem>(this.viewModel.subjectList)
          .each((subject: RepeatItem<SubjectItem>) => {
            GridItem() {
              SubjectItemComp({
                item: subject.item,
                pageStack: this.subjectStack,
                selectedId: this.selectedSubjectId,
                onSelect: (id: number) => {
                  this.selectedSubjectId = id
                }
              })
            }
          })
      }
      .width(CommonConstants.FULL_PARENT)
      .layoutWeight(1)
      .columnsTemplate(columnsTemplate)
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

  // 空列提示——双列 / 三列模式下中列或右列暂无内容时的占位
  @Builder
  private emptyHint() {
    Column() {
      Text('请从左侧选择科目')
        .fontSize(CommonConstants.NORMAL_TEXT_FONT_SIZE)
        .fontColor($r('app.color.gray_color'))
    }
    .width(CommonConstants.FULL_PARENT)
    .height(CommonConstants.FULL_PARENT)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(Color.White)
  }

  // subjectStack 路由：ExamList / ExamDetail（dual 模式同栈）/ AnswerResult
  // detailStack 不显式传——@Consumer 在父链上自动拿 ExamSubjectPage 的 @Provider
  // layoutMode 显式传（是 V2 @Local BreakpointState 解构后的 .value 字符串）
  @Builder
  SubjectRouter(name: string, param: Object) {
    if (name === RouteConstants.EXAM_LIST) {
      ExamListPage({
        pageStack: this.subjectStack,
        layoutMode: this.layoutMode.value
      })
    } else if (name === RouteConstants.EXAM_DETAIL) {
      // dual / single 模式下 ExamDetail 也在 subjectStack
      ExamDetailPage({
        pageStack: this.subjectStack,
        subjectStack: this.subjectStack,
        examId: -1
      })
    } else if (name === RouteConstants.ANSWER_RESULT) {
      // Triple 模式：传 'triple' 让 AnswerResultPage 在窄列里走 stackLayout
      AnswerResultPage({
        pageStack: this.subjectStack,
        columnMode: this.layoutMode.value
      })
    }
  }

  // detailStack 路由：ExamDetail（独立的"在线答题"列）
  @Builder
  DetailRouter(name: string, param: Object) {
    if (name === RouteConstants.EXAM_DETAIL) {
      ExamDetailPage({
        pageStack: this.detailStack,
        subjectStack: this.subjectStack,
        examId: param as number,
        onBack: () => {
          this.detailStack.pop()
        }
      })
    }
  }
}
