import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { PersistenceV2, window } from '@kit.ArkUI';
import { FontSetting, StateKeys } from '@zhititong/common';
// 项目6 任务二新增：Preferences 工具类、登录态管理、HttpClient 的 Token 注入点
import { PreferencesUtil, SessionManager, setTokenProvider } from '@zhititong/common';

const DOMAIN = 0x0000;

export default class EntryAbility extends UIAbility {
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
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    // Main window is created, set main page for this ability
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
    hilog.info(DOMAIN, 'testTag', 'onNewWant triggered, action: %{public}s', want.action ?? 'none');

    // 从 want.parameters 中提取卡片传递的路由信息
    // postCardAction 的 params 直接放在 want.parameters 顶层
    const targetPage = want.parameters?.['targetPage'] as string | undefined;
    const examId = want.parameters?.['examId'] as string | undefined;

    if (targetPage) {
      hilog.info(DOMAIN, 'testTag', 'router event: targetPage=%{public}s, examId=%{public}s',
        targetPage, examId ?? '');

      // 将路由信息写入 AppStorage，供 AppNavigation 在 build 时读取并执行
      AppStorage.setOrCreate('pendingRoute', targetPage);
      AppStorage.setOrCreate('pendingRouteParam', examId ?? '');
    }
  }
}