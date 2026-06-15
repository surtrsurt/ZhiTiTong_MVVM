import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { PersistenceV2, window } from '@kit.ArkUI';
import { FontSetting, StateKeys } from '@zhititong/common';
// 项目6 任务二新增：Preferences 工具类、登录态管理、HttpClient 的 Token 注入点
import { PreferencesUtil, SessionManager, setTokenProvider } from '@zhititong/common';
// 8.3.6：卡片点试卷后需要把 subjectId/examId 通过 NavigationEvents 传给刷题 Tab
import { NavigationEvents } from '@zhititong/common';

const DOMAIN = 0x0000;

export default class EntryAbility extends UIAbility {
  // 保存 windowStage 引用，供 onNewWant 在热启动时重新加载页面
  private windowStage: window.WindowStage | null = null;

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'Failed to set colorMode. Cause: %{public}s', JSON.stringify(err));
    }
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onCreate');

    // ========== 项目6 任务二：网络层 + 登录态初始化（顺序敏感） ==========
    // ① 初始化 Preferences 工具类——必须最先，后续 SessionManager 依赖它读写磁盘
    PreferencesUtil.init(this.context);
    // ② 把磁盘上次保存的 Token + UserInfo 加载到 SessionManager 的内存缓存
    //    冷启动后只要这一步执行了，Token 拦截器立刻就能拿到 Token 自动注入
    SessionManager.loadFromDisk();
    // ③ 激活任务一在 HttpClient 里埋的"TokenProvider 注入点"
    //    传入一个箭头函数：每次拦截器调用时实时查询 SessionManager 拿最新 Token
    setTokenProvider(() => SessionManager.getToken());

    // ========== 任务二：处理卡片 router 事件（冷启动时 onNewWant 不会触发）==========
    // 从 want.parameters.params 中提取卡片传递的路由信息（postCardAction 的 params 被序列化为 JSON 字符串）
    try {
      const paramsStr = want.parameters?.['params'] as string | undefined;
      if (paramsStr) {
        const paramsObj = JSON.parse(paramsStr) as Record<string, Object>;
        const targetPage = paramsObj['targetPage'] as string | undefined;
        const examId = Number(paramsObj['examId'] ?? 0);
        const subjectId = Number(paramsObj['subjectId'] ?? 0);
        if (targetPage) {
          hilog.info(DOMAIN, 'testTag', 'onCreate router event: targetPage=%{public}s, examId=%{public}s, subjectId=%{public}s',
            targetPage, examId, subjectId);

          // 8.3.6：卡片点试卷来（targetPage='Main' 且 subjectId>0）—— 通过 NavigationEvents
          // 把"切到刷题 Tab + 显示对应 subject"的指令传给主进程的 MainPage
          // 注意：这里 emit 时 MainPage 还没 aboutToAppear，所以事件会丢，
          // 但 AppStorage 里的 pendingSubjectId/ExamId 会被 MainPage.aboutToAppear 主动消费
          if (targetPage === 'Main' && subjectId > 0) {
            NavigationEvents.setPendingSubjectId(subjectId);
            if (examId > 0) {
              NavigationEvents.setPendingExamId(examId);
            }
            NavigationEvents.emitSwitchToTab(1);
          }

          AppStorage.setOrCreate('pendingRoute', targetPage);
          AppStorage.setOrCreate('pendingRouteParam', String(examId));
        }
      }
    } catch (e) {
      hilog.error(DOMAIN, 'testTag', 'onCreate router event: parse params failed');
    }
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    // 保存 windowStage 引用，供热启动时重新加载页面
    this.windowStage = windowStage;
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

    windowStage.loadContent('pages/AppNavigation', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, 'testTag', 'Succeeded in loading the content.');
      // V2 应用级状态：建立全局字号设置的"内存单例 + 自动持久化"
      // 必须放在 loadContent 回调内调用——此时 UI 实例已就绪，PersistenceV2 才允许操作
      PersistenceV2.connect(FontSetting, StateKeys.FONT_SETTING, () => new FontSetting());
    });
  }

  onWindowStageDestroy(): void {
    // Main window is destroyed, release UI related resources
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    // Ability has brought to foreground
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    // Ability has back to background
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onBackground');
  }

  // 任务二新增：接收卡片 router 事件
  onNewWant(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, 'testTag', 'onNewWant triggered');

    // 从 want.parameters.params 中提取卡片传递的路由信息（官方文档确认的格式）
    // postCardAction 的 params 对象会被序列化为 JSON 字符串放在 want.parameters.params
    try {
      const paramsStr = want.parameters?.['params'] as string | undefined;
      if (paramsStr) {
        const paramsObj = JSON.parse(paramsStr) as Record<string, Object>;
        const targetPage = paramsObj['targetPage'] as string | undefined;
        const examId = Number(paramsObj['examId'] ?? 0);
        const subjectId = Number(paramsObj['subjectId'] ?? 0);
        if (targetPage) {
          hilog.info(DOMAIN, 'testTag', 'router event: targetPage=%{public}s, examId=%{public}s, subjectId=%{public}s',
            targetPage, examId, subjectId);

          // 8.3.6：卡片点试卷来——同 onCreate 逻辑，把 pending 写入 NavigationEvents
          if (targetPage === 'Main' && subjectId > 0) {
            NavigationEvents.setPendingSubjectId(subjectId);
            if (examId > 0) {
              NavigationEvents.setPendingExamId(examId);
            }
            NavigationEvents.emitSwitchToTab(1);
          }

          // 将路由信息写入 AppStorage，供 AppNavigation 的 aboutToAppear 读取并执行
          AppStorage.setOrCreate('pendingRoute', targetPage);
          AppStorage.setOrCreate('pendingRouteParam', String(examId));

          // 热启动时 windowStage 已存在，需要重新加载页面让 AppNavigation 重新触发 aboutToAppear
          // 这与第一版的 dealCardParams 中 this.onWindowStageCreate(this.windowStage) 逻辑一致
          if (this.windowStage !== null) {
            hilog.info(DOMAIN, 'testTag', 'hot launch: reloading AppNavigation with pending route');
            this.windowStage.loadContent('pages/AppNavigation', (err) => {
              if (err.code) {
                hilog.error(DOMAIN, 'testTag', 'Failed to reload content. Cause: %{public}s', JSON.stringify(err));
              }
            });
          }
        }
      }
    } catch (e) {
      hilog.error(DOMAIN, 'testTag', 'router event: parse params failed');
    }
  }
}