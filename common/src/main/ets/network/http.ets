/**
 * 全局 HttpClient 单例
 *
 * 这个文件做一件事：在模块加载时构造唯一的 HttpClient 实例并注册好拦截器，
 * 业务代码通过 `import { httpClient } from '@zhititong/common'` 直接拿到使用。
 *
 * 为什么用全局单例而不是每个 Service 自建？
 *   - 拦截器列表全局一致：Token 注入策略 / 日志策略改一处即可
 *   - 避免重复构造：HttpClient 不持有重资源，但每个实例都重新执行一遍拦截器注册没意义
 *   - 工程惯例：Axios / Retrofit / OkHttp 等主流网络库都鼓励"应用级单例"模式
 */

import { HttpClient } from './HttpClient'
import { TokenInterceptor, LoggingInterceptor, TokenProvider } from './interceptors'
import { AppConfig } from '../config/AppConfig'

/**
 * Token 提供者占位符
 *
 * 任务一阶段：返回空字符串，表示当前还没接入 Token 存储。
 * 任务二阶段：6.3.2 任务二把这里改为 `() => SessionManager.getToken()`，
 *             届时 TokenInterceptor 会自动从 Preferences 持久化的 Token 取值。
 */
let currentTokenProvider: TokenProvider = () => ''

/**
 * 提供给任务二的"注入点"：用 SessionManager 替换默认 TokenProvider
 *
 * 调用方式（任务二中）：
 *   setTokenProvider(() => SessionManager.getToken())
 */
export function setTokenProvider(provider: TokenProvider): void {
  currentTokenProvider = provider
}

// ==================== 构造全局 HttpClient ====================

/**
 * 全局唯一的 HttpClient 实例
 *
 * 拦截器注册顺序（按 push 顺序执行）：
 *   1. TokenInterceptor —— 加 Authorization 头
 *   2. LoggingInterceptor —— 打日志（受 AppConfig 开关控制）
 */
export const httpClient: HttpClient = new HttpClient()

// 拦截器①：Token 注入（注意 TokenInterceptor 内部每次 onRequest 都会调用一次 currentTokenProvider，
// 因此任务二阶段调用 setTokenProvider 后，已注册的拦截器仍能拿到最新的 Token——无需重新构造拦截器）
httpClient.use(new TokenInterceptor(() => currentTokenProvider()))

// 拦截器②：日志（仅当 AppConfig.ENABLE_HTTP_LOG 为 true 时注册）
if (AppConfig.ENABLE_HTTP_LOG) {
  httpClient.use(new LoggingInterceptor())
}
