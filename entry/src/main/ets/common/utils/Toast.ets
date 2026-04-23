/**
 * Toast 工具类
 * View层使用的轻提示工具
 */
import { UIContext } from '@kit.ArkUI'
import { Logger } from '../log/Logger'

const logger = new Logger('[Toast]')

export function showToast(message: ResourceStr, context: UIContext, duration?: number) {
  try {
    context.getPromptAction().showToast({
      message: message || '请求错误',
      duration: duration ?? 2000
    })
  } catch (error) {
    const err: Error = error as Error
    logger.info(`showToast error: ${err.message}`)
  }
}
