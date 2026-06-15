// 应用唯一入口页面（唯一 @Entry）
// RootDomain 只负责：创建根栈 pageStack + 刷题域栈 subjectStack + 注册根路由
//
// 架构说明（V4 起调整）：
//   早期设计是每个 Tab 自持域栈（homeStack/examStack/mineStack），
//   但详情页（习题列表/答题详情/答题结果/用户中心）的体验要求"覆盖 Tabs"，
//   所以统一上提到根栈。MainPage 本身是根栈上的一个 NavDestination，
//   push 详情页时会直接盖住 MainPage（含 Tabs），形成沉浸式体验。
//
// 8.3.3/8.3.4 一多适配（V4 起新增双栈）：
//   pageStack   — 根栈，承载 LoginPage / MainPage / 全屏详情（用户中心、答题结果等需要覆盖 Tabs 的页面）
//   subjectStack— 刷题域栈，由 ExamSubjectPage 持有并用 NavigationMode.Auto 包裹，
//                 在 sm 档单列、md/lg/xl 档自动转双列（左侧科目列表、右侧习题列表/答题详情）

import { RouteConstants, SessionManager, NavigationEvents } from '@zhititong/common'
import { BreakpointSystem, BreakpointType } from '@zhititong/common'
import { MainPage } from './MainPage'
import { LoginPage, ExamListPage, ExamDetailPage, AnswerResultPage } from '@zhititong/features'
import { hilog } from '@kit.PerformanceAnalysisKit';

const TAG = 'AppNavigation';

@Entry
@ComponentV2
struct AppNavigation {
  // 根栈（RootDomain）。全局级导航统一操作这一个栈
  @Provider('pageStack') pageStack: NavPathStack = new NavPathStack()

  // 刷题域栈（SubjectDomain）。由 ExamSubjectPage 持有，sm 档单列、md/lg/xl 档双列
  @Provider('subjectStack') subjectStack: NavPathStack = new NavPathStack()

  // 刷题详情栈（DetailDomain）。由 ExamSubjectPage 在 lg/xl 三列模式下右列持有，
  // 承载 ExamDetail。上提到根组件@Provider——保证 Tab 切换/组件重建时栈实例不丢
  @Provider('detailStack') detailStack: NavPathStack = new NavPathStack()

  // 任务二新增：检查并执行卡片传递的待处理路由
  aboutToAppear(): void {
    // 启动断点监听——attach 内部用的是 currentBreakpoint，
    // 不调 start() 它永远是默认值 SM（手机档），所有 BreakpointState.value 都被错填成 sm 档值
    // 调一次 start() 让它订阅 mediaquery、把 currentBreakpoint 修正为真实窗口宽度对应的档
    BreakpointSystem.getInstance().start()

    // 卡片点试卷跳转——EntryAbility.onCreate / onNewWant 已把 examId / subjectId 暂存到 AppStorage，
    // 在这里按真实窗口档位分流（卡片内 mediaquery 测的是 widget 自己的渲染尺寸，
    // 不能信——所以分流下移到 AppNavigation）：
    //   sm/xs（手机）：写 pendingRoute='ExamDetail'，下方 pendingRoute 处理会推到 MAIN 之上整屏
    //   md/lg/xl（折叠屏/平板/2in1）：写 NavigationEvents，MainPage.aboutToAppear 检测 pendingSubjectId
    //     后切到刷题 Tab，Tabs.onChange 触发 ExamSubjectPage 推 EXAM_LIST + EXAM_DETAIL，
    //     layoutMode 决定列数（md=dual / lg=triple / xl=dual）
    const cardClickExamId = AppStorage.get<number>('cardClickExamId') ?? 0;
    const cardClickSubjectId = AppStorage.get<number>('cardClickSubjectId') ?? 0;
    if (cardClickExamId > 0) {
      hilog.info(0xFF00, TAG, 'Card click detected: examId=%{public}s, subjectId=%{public}s',
        cardClickExamId, cardClickSubjectId);
      const bp = BreakpointSystem.getInstance().getCurrentBreakpoint();
      // 立即清掉，避免下次进入 AppNavigation 误消费
      AppStorage.set<number>('cardClickExamId', 0);
      AppStorage.set<number>('cardClickSubjectId', 0);

      if (bp === BreakpointType.SM || bp === BreakpointType.XS) {
        AppStorage.setOrCreate('pendingRoute', 'ExamDetail');
        AppStorage.setOrCreate('pendingRouteParam', String(cardClickExamId));
      } else {
        NavigationEvents.setPendingSubjectId(cardClickSubjectId);
        NavigationEvents.setPendingExamId(cardClickExamId);
      }
    }

    // 如果栈为空，根据登录状态决定初始页面
    // 不再无脑入栈 LoginPage——已登录时入栈 MainPage，避免返回时回到登录页
    if (this.pageStack.size() === 0) {
      if (SessionManager.isLoggedIn()) {
        this.pageStack.pushPathByName(RouteConstants.MAIN, null);
      } else {
        this.pageStack.pushPathByName(RouteConstants.LOGIN, null);
      }
    }

    const pendingRoute = AppStorage.get<string>('pendingRoute');
    const pendingParam = AppStorage.get<string>('pendingRouteParam');

    if (pendingRoute) {
      hilog.info(0xFF00, TAG, 'Processing pending route: %{public}s, param: %{public}s',
        pendingRoute, pendingParam ?? 'none');

      // 清除待处理路由（只执行一次）
      AppStorage.set('pendingRoute', '');
      AppStorage.set('pendingRouteParam', '');

      // 根据路由名称执行对应的导航
      if (pendingRoute === 'ExamDetail' && pendingParam) {
        this.pageStack.pushPathByName(RouteConstants.EXAM_DETAIL, Number(pendingParam));
      } else if (pendingRoute === 'ExamList') {
        this.pageStack.pushPathByName(RouteConstants.EXAM_LIST, Number(pendingParam ?? '0'));
      } else if (pendingRoute === 'Main') {
        this.pageStack.pushPathByName(RouteConstants.MAIN, null);
      }
    }
  }

  // 根路由注册
  // 注意：页面组件只能在 @Builder 的 UI 上下文创建
  @Builder
  RootRouter(name: string, param: Object) {
    if (name === RouteConstants.MAIN) {
      MainPage()
    } else if (name === RouteConstants.LOGIN) {
      LoginPage()
    } else if (name === RouteConstants.EXAM_LIST) {
      // V6：习题列表（按科目）
      ExamListPage({ pageStack: this.pageStack })
    } else if (name === RouteConstants.EXAM_DETAIL) {
      // V7：答题详情
      ExamDetailPage({ pageStack: this.pageStack })
    } else if (name === RouteConstants.ANSWER_RESULT) {
      // V8：答题结果
      AnswerResultPage({ pageStack: this.pageStack })
    } else if (name === RouteConstants.USER_CENTER) {
      // TODO(V9)：替换为 UserCenterPage({ pageStack: this.pageStack })
      NavDestination() {
        Column() {
          Text('用户中心页（V9 将实现）')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
      }
      .title('用户中心')
    }
  }

  build() {
    // LoginPage 改为通过 pushPathByName 入栈（不再是背景初始内容），
    // 这样它会成为导航栈上的一个 NavDestination，pop 时能正确返回到它
    Navigation(this.pageStack) {
      // 初始内容为空，LoginPage 在 aboutToAppear 中入栈
    }
    .mode(NavigationMode.Stack)
    .navDestination(this.RootRouter)
    .hideTitleBar(true)
  }
}
