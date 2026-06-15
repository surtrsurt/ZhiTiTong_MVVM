/**
 * BreakpointSystem 工具类
 *
 * 来源：HarmonyOS 官方"一次开发多端部署 - 响应式布局"文档（适配到智题通 common 公共层）
 * 用途：监听窗口宽度变化，把窗口宽度翻译为断点（xs / sm / md / lg / xl），
 *       并把对应的值批量推送给所有订阅的 BreakpointState。
 *
 * 用法：
 *   1. 在页面 aboutToAppear 中调用 attach(state)、start()
 *   2. 在 aboutToDisappear 中调用 detach(state)、stop()
 *   3. 定义 BreakpointState<T>，给每个断点指定值，state.value 即当前值
 *
 * 本文件 4 个导出：
 *   - BreakpointType：断点枚举（5 档：xs / sm / md / lg / xl）
 *   - BreakpointConfig<T>：断点 → 值的映射接口
 *   - BreakpointState<T>：断点 → 值的封装对象（@ObservedV2 + @Trace）
 *   - BreakpointSystem：单例监听器
 *
 * 智题通适配要点：
 *   - 业务值常用 'single' / 'split'（答题页）、'vertical' / 'horizontal'（首页）、
 *     'centered' / 'wide'（个人中心）、'compact' / 'standard' / 'comfortable'（服务卡片）
 *   - 5 档是 3 档（sm / md / lg）的超集：xl 档缺失时回退到 lg，xs 档缺失时回退到 sm
 */

import { mediaquery } from '@kit.ArkUI';

/** 断点类型枚举：与鸿蒙官方 5 档断点一一对应 */
export enum BreakpointType {
  XS = 'xs',
  SM = 'sm',
  MD = 'md',
  LG = 'lg',
  XL = 'xl'
}

/** 断点 → 值的映射配置（用 interface 显式声明，避免 ArkTS 字面量类型推断问题）
 *  必填：sm / lg（手机 / 平板 主流档）
 *  可选：md（折叠屏，缺失时回退到 lg 值）/ xl（2in1 大屏，缺失时回退到 lg）/ xs（极小屏，缺失时回退到 sm）
 *  5 档是 3 档（sm / md / lg）的超集——只配 sm/lg 时，md/xl/xs 设备也能正常显示
 */
export interface BreakpointConfig<T> {
  sm: T;
  lg: T;
  md?: T;
  xl?: T;
  xs?: T;
}

/**
 * 断点状态对象：把"断点 → 值"的映射封装为对象，
 * 当 BreakpointSystem 检测到断点变化时调用 update() 写入新值。
 * value 字段加 @Trace 装饰，配合 V2 组件可自动触发 UI 刷新。
 */
@ObservedV2
export class BreakpointState<T> {
  @Trace public value: T;
  private values: Map<string, T> = new Map();
  // 是否已订阅（供外部查询订阅状态）
  public isAttached: boolean = false;

  constructor(config: BreakpointConfig<T>) {
    this.values.set(BreakpointType.SM, config.sm);
    if (config.md !== undefined) {
      this.values.set(BreakpointType.MD, config.md);
    }
    this.values.set(BreakpointType.LG, config.lg);
    if (config.xl !== undefined) {
      this.values.set(BreakpointType.XL, config.xl);
    }
    if (config.xs !== undefined) {
      this.values.set(BreakpointType.XS, config.xs);
    }
    // 默认取 sm 档值
    this.value = config.sm;
  }

  // 静态工厂方法，简化调用
  static of<T>(config: BreakpointConfig<T>): BreakpointState<T> {
    return new BreakpointState<T>(config);
  }

  // 由 BreakpointSystem 在断点变化时调用
  update(breakpoint: BreakpointType): void {
    let newValue: T | undefined = this.values.get(breakpoint);
    // 兜底：xl 缺失时回退到 lg；xs 缺失时回退到 sm；md 缺失时回退到 lg
    // 兑现"5 档是 3 档超集"承诺——只配 sm/lg 两档时，md/xl/xs 设备也能正常显示
    if (newValue === undefined) {
      if (breakpoint === BreakpointType.XL) {
        newValue = this.values.get(BreakpointType.LG);
      } else if (breakpoint === BreakpointType.XS) {
        newValue = this.values.get(BreakpointType.SM);
      } else if (breakpoint === BreakpointType.MD) {
        newValue = this.values.get(BreakpointType.LG);
      }
    }
    if (newValue !== undefined) {
      this.value = newValue;
    }
  }
}

/**
 * 断点系统：单例类，监听窗口宽度变化，通知所有订阅的 BreakpointState。
 * 用 Object 作为元素类型，允许 Set 持有任意 T 的 BreakpointState。
 */
export class BreakpointSystem {
  private static instance: BreakpointSystem = new BreakpointSystem();
  private listeners: mediaquery.MediaQueryListener[] = [];
  private states: Set<BreakpointState<Object>> = new Set();
  private currentBreakpoint: BreakpointType = BreakpointType.SM;

  // 单例
  static getInstance(): BreakpointSystem {
    return BreakpointSystem.instance;
  }

  // 订阅
  attach<T>(state: BreakpointState<T>): void {
    state.isAttached = true;
    this.states.add(state as BreakpointState<Object>);
    // 立即用当前断点更新一次
    state.update(this.currentBreakpoint);
  }

  // 取消订阅
  detach<T>(state: BreakpointState<T>): void {
    state.isAttached = false;
    this.states.delete(state as BreakpointState<Object>);
  }

  // 开始监听：为每个断点区间建立 mediaquery 监听器
  start(): void {
    if (this.listeners.length > 0) {
      return;
    }
    // 5 档断点的查询条件
    // lg/xl 边界用 1500vp 而非标准的 1440vp——2K 平板（DPR=2, 2880px）= 1440vp，
    // 正好踩在标准边界上被划到 xl，导致 lg 那一档的 3 列 / triple / split 永远到不了 2K 平板
    // 抬到 1500vp 后：2K 平板（1440vp）归 lg、2K+ 2in1（1560vp 起）归 xl
    const queries: string[] = [
      '(0vp<=width<320vp)',         // xs
      '(320vp<=width<600vp)',       // sm（手机）
      '(600vp<=width<840vp)',       // md（折叠屏）
      '(840vp<=width<1500vp)',      // lg（平板）
      '(1500vp<=width)'             // xl（2in1）
    ];
    const breakpoints: BreakpointType[] = [
      BreakpointType.XS, BreakpointType.SM, BreakpointType.MD,
      BreakpointType.LG, BreakpointType.XL
    ];
    for (let i = 0; i < queries.length; i++) {
      const listener: mediaquery.MediaQueryListener = mediaquery.matchMediaSync(queries[i]);
      listener.on('change', (result: mediaquery.MediaQueryResult) => {
        if (result.matches) {
          this.currentBreakpoint = breakpoints[i];
          this.notifyAll();
        }
      });
      // 启动时立即判断一次，找到当前断点
      if (listener.matches) {
        this.currentBreakpoint = breakpoints[i];
      }
      this.listeners.push(listener);
    }
    this.notifyAll();
  }

  // 停止监听：释放所有 mediaquery 监听器
  stop(): void {
    for (let i = 0; i < this.listeners.length; i++) {
      this.listeners[i].off('change');
    }
    this.listeners = [];
  }

  // 通知所有订阅者更新
  private notifyAll(): void {
    this.states.forEach((state) => {
      state.update(this.currentBreakpoint);
    });
  }

  // 获取当前断点（供调试或外部使用）
  getCurrentBreakpoint(): BreakpointType {
    return this.currentBreakpoint;
  }
}
