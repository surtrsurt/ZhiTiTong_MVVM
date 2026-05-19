/**
 * SessionManager —— 登录态生命周期管理
 *
 * 职责：把"用户登录后产生的关键凭证"（Token + 用户信息）的获取、存储、读取、清除四个动作集中管理。
 * 业务侧（LoginViewModel / TokenInterceptor / 我的页面等）通过本类访问登录态，无需直接接触 Preferences。
 *
 * 数据流：
 *   登录成功
 *     ↓ saveToken / saveUserInfo
 *   内存缓存（cachedToken / cachedUserInfo）+ 磁盘（PreferencesUtil 持久化）
 *     ↓
 *   后续请求 TokenInterceptor 调用 SessionManager.getToken() —— 读内存,O(1)
 *     ↓
 *   应用冷启动 EntryAbility 调用 loadFromDisk() —— 把磁盘上的 Token 搬回内存
 *     ↓
 *   登出 clear() —— 内存清空 + 磁盘清空
 *
 * 设计要点：
 *   1. 内存缓存：TokenInterceptor 每次发请求都会调 getToken，走内存缓存避免重复 IO
 *   2. 同步 getter：getToken / getUserInfo 都是同步方法，业务调用没有 await 负担
 *   3. 异步 saver：saveToken / saveUserInfo 内部走 PreferencesUtil.putString，自动落盘
 *   4. UserInfo 用 JSON 序列化存储（Preferences 不直接支持对象，约定俗成的做法）
 */

import { PreferencesUtil } from '../utils/PreferencesUtil'

/**
 * 用户信息（与 exam-java 后端 LoginResponse.data 对齐）
 */
export interface UserInfo {
  id: number
  username: string
  avatar?: string
}

export class SessionManager {
  /** Preferences 实例名：本类的所有数据都存这一个文件下 */
  private static readonly PREF_NAME: string = 'user_session'

  /** Token 在 Preferences 里的 key */
  private static readonly KEY_TOKEN: string = 'token'

  /** 用户信息在 Preferences 里的 key（值为 JSON 字符串）*/
  private static readonly KEY_USER_INFO: string = 'user_info'

  /** 内存缓存：Token */
  private static cachedToken: string = ''

  /** 内存缓存：用户信息 */
  private static cachedUserInfo: UserInfo | undefined = undefined

  // ==================== 启动加载 ====================

  /**
   * 应用启动时调用一次：从 Preferences 把 Token / UserInfo 加载到内存缓存
   *
   * 此后所有 getToken / getUserInfo 都走内存，无需再读磁盘——
   * 这对每次 HTTP 请求都要查 Token 的 TokenInterceptor 性能尤其重要。
   *
   * 调用时机：EntryAbility.onCreate 中，必须在 PreferencesUtil.init() 之后。
   */
  static loadFromDisk(): void {
    SessionManager.cachedToken = PreferencesUtil.getString(
      SessionManager.PREF_NAME, SessionManager.KEY_TOKEN, ''
    )
    const userInfoJson: string = PreferencesUtil.getString(
      SessionManager.PREF_NAME, SessionManager.KEY_USER_INFO, ''
    )
    if (userInfoJson !== '') {
      try {
        SessionManager.cachedUserInfo = JSON.parse(userInfoJson) as UserInfo
      } catch (e) {
        // 磁盘里的 JSON 解析失败：可能是旧版本格式不兼容，丢弃即可
        SessionManager.cachedUserInfo = undefined
      }
    }
  }

  // ==================== Token ====================

  /**
   * 保存 Token（写内存 + 异步落盘）
   *
   * 通常在登录成功后由 LoginViewModel 调用：
   *   await SessionManager.saveToken(loginResp.token)
   */
  static async saveToken(token: string): Promise<void> {
    SessionManager.cachedToken = token
    await PreferencesUtil.putString(
      SessionManager.PREF_NAME, SessionManager.KEY_TOKEN, token
    )
  }

  /**
   * 同步获取当前 Token
   *
   * 主要供 TokenInterceptor 调用：
   *   setTokenProvider(() => SessionManager.getToken())
   *
   * @return 当前 Token 字符串；空字符串表示"未登录"
   */
  static getToken(): string {
    return SessionManager.cachedToken
  }

  /**
   * 判断当前是否已登录（Token 非空即视为已登录）
   */
  static isLoggedIn(): boolean {
    return SessionManager.cachedToken !== ''
  }

  // ==================== UserInfo ====================

  /**
   * 保存用户信息（自动 JSON 序列化）
   */
  static async saveUserInfo(userInfo: UserInfo): Promise<void> {
    SessionManager.cachedUserInfo = userInfo
    await PreferencesUtil.putString(
      SessionManager.PREF_NAME,
      SessionManager.KEY_USER_INFO,
      JSON.stringify(userInfo)
    )
  }

  /**
   * 同步获取当前用户信息
   *
   * @return UserInfo 对象；未登录时返回 undefined
   */
  static getUserInfo(): UserInfo | undefined {
    return SessionManager.cachedUserInfo
  }

  // ==================== 登出 ====================

  /**
   * 清除所有登录态：内存缓存 + 磁盘
   *
   * 调用时机：用户主动登出、Token 过期、收到 401 响应等。
   */
  static async clear(): Promise<void> {
    SessionManager.cachedToken = ''
    SessionManager.cachedUserInfo = undefined
    await PreferencesUtil.clear(SessionManager.PREF_NAME)
  }
}
