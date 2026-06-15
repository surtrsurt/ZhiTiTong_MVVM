/**
 * WindowUtil 窗口工具类
 *
 * 用途：查询当前窗口尺寸（宽度 / 高度 / 方向 / 设备类型），并提供"上次缓存"避免每次都发起系统调用。
 *       解决"需要精确窗口像素尺寸"的场景——例如首页要算"一行放几个功能卡片"时，
 *       BreakpointSystem 的 3 档断点粒度不够用，需要精确的窗口宽度。
 *
 * 关键设计：
 *   - getWindowSize() 异步查询（首次调用），px 转 vp
 *   - getCachedSize() 同步读缓存（断点变化回调里快速读，避免再次发起 IPC）
 *   - 单例：WindowUtil.getInstance()
 *
 * 工程价值：
 *   - 8.3.3 首页功能卡片按列均分、8.3.4 答题页分栏宽度计算等场景可精确按窗口像素切布局
 *   - 缓存机制避免在断点变化回调里多次调 IPC，提升性能
 */

import { window } from '@kit.ArkUI';

/** 当前窗口尺寸的快照（width / height 单位都是 vp） */
export class WindowSize {
  width: number = 0;
  height: number = 0;

  constructor(width: number, height: number) {
    this.width = width;
    this.height = height;
  }
}

/**
 * 窗口工具类：单例类，对外暴露"查询当前窗口尺寸"和"上次缓存"。
 * 之所以要缓存：window.getLastWindow() 是异步调用，每次都发起 IPC 开销大，
 * BreakpointSystem 的断点变化回调里如果同时调它，会造成多次冗余调用。
 */
export class WindowUtil {
  private static instance: WindowUtil = new WindowUtil();
  private cachedSize: WindowSize = new WindowSize(0, 0);

  static getInstance(): WindowUtil {
    return WindowUtil.instance;
  }

  /**
   * 查询当前窗口尺寸（异步）
   * 返回 WindowSize 对象，包含 width 和 height 字段（vp 单位）
   */
  async getWindowSize(): Promise<WindowSize> {
    const win: window.Window = await window.getLastWindow(getContext());
    const rect: window.Rect = win.getWindowProperties().windowRect;
    // windowRect 用 px 单位；通过 getWindowDensityInfo() 拿 systemDensity 把 px 转 vp
    const densityInfo: window.WindowDensityInfo = win.getWindowDensityInfo();
    const size: WindowSize = new WindowSize(
      rect.width / densityInfo.systemDensity,
      rect.height / densityInfo.systemDensity
    );
    this.cachedSize = size;
    return size;
  }

  /**
   * 获取"上次缓存"的窗口尺寸（同步）
   * 适合在断点变化的回调里快速读，避免再次发起 IPC
   * 注意：首次调用返回 (0, 0)，需先调一次 getWindowSize() 才有真实值
   */
  getCachedSize(): WindowSize {
    return this.cachedSize;
  }
}
