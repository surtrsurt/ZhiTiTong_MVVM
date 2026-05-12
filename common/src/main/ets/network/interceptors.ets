/**
 * 智题通内置拦截器实现
 *
 * 包含两个拦截器：
 *   - TokenInterceptor   ：自动注入 Authorization: Bearer xxx 头
 *   - LoggingInterceptor ：把请求/响应关键信息打印到 HiLog
 *
 * 设计要点：
 *   TokenInterceptor 不直接依赖具体的 Token 存储（如 SessionManager / Preferences），
 *   而是通过构造时传入的 TokenProvider 函数读 Token——这种"依赖注入"让本类:
 *     • 任务一阶段：传 () => '' 占位，Token 永远空，先把架构跑起来
 *     • 任务二阶段：传 () => SessionManager.getToken()，接入持久化 Token
 *     • 单元测试：传 () => 'fake-token'，无需启动整个应用
 */

import { Interceptor, RequestConfig, HttpResult } from './types'
import { Logger } from '../log/Logger'

/**
 * Token 提供者类型
 * 返回当前要使用的 Token 字符串；返回空字符串表示"未登录/不注入"
 */
export type TokenProvider = () => string

/**
 * Token 注入拦截器
 *
 * 只实现 onRequest 钩子：在请求发出前读取 Token 并加到 Authorization 头里。
 */
export class TokenInterceptor implements Interceptor {
  private tokenProvider: TokenProvider

  constructor(tokenProvider: TokenProvider) {
    this.tokenProvider = tokenProvider
  }

  onRequest(config: RequestConfig): RequestConfig {
    const token: string = this.tokenProvider()
    if (token !== '') {
      config.headers = config.headers ?? {}
      // JWT Bearer 标准格式
      config.headers['Authorization'] = `Bearer ${token}`
    }
    return config
  }
}

/**
 * 日志拦截器
 *
 * 同时实现 onRequest 与 onResponse 钩子，把每次请求/响应的关键信息打印到 HiLog。
 * 通过 AppConfig.ENABLE_HTTP_LOG 控制是否注册到 HttpClient——开发期开、生产环境关。
 */
export class LoggingInterceptor implements Interceptor {
  private logger: Logger = new Logger('[HTTP]')

  onRequest(config: RequestConfig): RequestConfig {
    this.logger.info(`→ ${config.method} ${config.url}`)
    return config
  }

  onResponse(result: HttpResult): HttpResult {
    this.logger.info(`← HTTP ${result.code} (body ${result.raw.length} bytes)`)
    return result
  }
}
