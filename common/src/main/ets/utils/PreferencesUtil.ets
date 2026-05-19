/**
 * PreferencesUtil —— 用户首选项工具类
 *
 * 6.2.2 节同学们已经能"裸用" preferences.getPreferencesSync / putSync / flush，
 * 但每次都要 4~5 步代码、还容易漏 flush 导致数据丢失。本工具类把这些细节统一收拢，
 * 业务侧只需要一行 PreferencesUtil.putString(prefName, key, value) 即可完成读写。
 *
 * 设计要点：
 *   1. 单例缓存：相同 prefName 复用同一个 Preferences 对象，避免每次都重新创建
 *   2. 应用启动时一次 init(context) 注入 UIAbilityContext，业务侧后续调用零参数
 *   3. 写操作内部自动 flush，业务侧不再关心持久化时机
 *   4. 读操作使用同步 API（内存读取无 IO 开销），写操作使用异步 API（避免阻塞 UI）
 *
 * 工程价值：
 *   - 应用内任何位置（ViewModel / Service / Page）都可直接调用，无需重复获取实例
 *   - 让 6.2.2 的 5 步繁琐写法变成 1 行清爽 API：单一职责，便于测试
 */

import { preferences } from '@kit.ArkData'
import { common } from '@kit.AbilityKit'

export class PreferencesUtil {
  /** 应用上下文（由 EntryAbility.onCreate 通过 init() 注入）*/
  private static appContext?: common.UIAbilityContext

  /** 实例缓存：相同 prefName 复用同一个 Preferences 对象 */
  private static cache: Map<string, preferences.Preferences> = new Map()

  /**
   * 初始化工具类（必须在 EntryAbility.onCreate 中调用一次）
   *
   * @param context UIAbilityContext，用于解析沙箱目录路径
   */
  static init(context: common.UIAbilityContext): void {
    PreferencesUtil.appContext = context
  }

  /**
   * 获取（或新建并缓存）指定名字的 Preferences 实例
   * 同一个 prefName 对应一个磁盘文件，多次调用复用同一对象
   */
  private static getPrefs(prefName: string): preferences.Preferences {
    let prefs: preferences.Preferences | undefined = PreferencesUtil.cache.get(prefName)
    if (prefs === undefined) {
      prefs = preferences.getPreferencesSync(
        PreferencesUtil.appContext!, { name: prefName }
      )
      PreferencesUtil.cache.set(prefName, prefs)
    }
    return prefs
  }

  // ==================== 字符串读写 ====================

  /**
   * 写入字符串（内部自动 flush 落盘）
   *
   * @param prefName Preferences 实例名
   * @param key      数据键
   * @param value    字符串值
   */
  static async putString(prefName: string, key: string, value: string): Promise<void> {
    const prefs: preferences.Preferences = PreferencesUtil.getPrefs(prefName)
    await prefs.put(key, value)
    await prefs.flush()
  }

  /**
   * 同步读取字符串
   *
   * @param prefName     Preferences 实例名
   * @param key          数据键
   * @param defaultValue key 不存在时返回的默认值
   * @return             读取到的字符串值
   */
  static getString(prefName: string, key: string, defaultValue: string = ''): string {
    return PreferencesUtil.getPrefs(prefName).getSync(key, defaultValue) as string
  }

  // ==================== 删除 ====================

  /**
   * 删除指定 key 的数据（内部自动 flush 落盘）
   */
  static async remove(prefName: string, key: string): Promise<void> {
    const prefs: preferences.Preferences = PreferencesUtil.getPrefs(prefName)
    await prefs.delete(key)
    await prefs.flush()
  }

  /**
   * 清空整个 Preferences 实例的所有数据（内部自动 flush 落盘）
   */
  static async clear(prefName: string): Promise<void> {
    const prefs: preferences.Preferences = PreferencesUtil.getPrefs(prefName)
    await prefs.clear()
    await prefs.flush()
  }
}
