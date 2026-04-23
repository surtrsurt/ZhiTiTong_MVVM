/**
 * 轻量日志封装，避免业务代码直接依赖 hilog 的细节
 */
import { hilog } from '@kit.PerformanceAnalysisKit'

export class Logger {
  // hilog 的 domain 可按业务线区分；这里给一个默认值
  private static readonly DOMAIN: number = 0x0000

  private tag: string

  constructor(tag: string) {
    this.tag = tag
  }

  info(msg: string): void {
    hilog.info(Logger.DOMAIN, this.tag, '%{public}s', msg)
  }

  warn(msg: string): void {
    hilog.warn(Logger.DOMAIN, this.tag, '%{public}s', msg)
  }

  error(msg: string): void {
    hilog.error(Logger.DOMAIN, this.tag, '%{public}s', msg)
  }
}
