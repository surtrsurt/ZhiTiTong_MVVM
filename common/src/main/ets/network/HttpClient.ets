/**
 * HttpClient —— 智题通网络层的统一入口
 *
 * 设计定位：
 *   - 业务侧（Service / ViewModel）只需要调用 httpClient.get/post/put/delete，
 *     看不到 http.createHttp / destroy / responseCode 这些细节
 *   - 内部维护一条拦截器链，所有请求按顺序经过 onRequest → 真实请求 → onResponse
 *   - 自动从 AppConfig 拼接 baseURL；业务路径 '/api/login' 自动变成 'http://.../api/login'
 *
 * 使用方式（伪代码）：
 *   const client = new HttpClient()
 *   client.use(new TokenInterceptor())
 *   client.use(new LoggingInterceptor())
 *   const result = await client.post('/api/login', { username, password })
 */

import { http } from '@kit.NetworkKit'
import { Interceptor, RequestConfig, HttpResult } from './types'
import { AppConfig } from '../config/AppConfig'

export class HttpClient {
  /** 已注册的拦截器列表（按注册顺序执行）*/
  private interceptors: Interceptor[] = []

  /**
   * 注册一个拦截器
   *
   * 注册顺序决定执行顺序：
   *   - 请求阶段按"先注册先执行"顺序调用 onRequest
   *   - 响应阶段按"先注册先执行"顺序调用 onResponse
   */
  use(interceptor: Interceptor): void {
    this.interceptors.push(interceptor)
  }

  /**
   * 核心请求方法：经过完整拦截器链发起一次请求
   *
   * 这是所有便捷方法（get/post/put/delete）的最终落脚点。
   */
  async request(config: RequestConfig): Promise<HttpResult> {
    // 0) URL 预处理：相对路径自动拼接 baseURL
    let c: RequestConfig = {
      url: this.resolveUrl(config.url),
      method: config.method,
      headers: config.headers,
      body: config.body
    }

    // ① 请求阶段：依次过每个拦截器的 onRequest
    for (const it of this.interceptors) {
      if (it.onRequest) {
        c = it.onRequest(c)
      }
    }

    // ② 真正发起 HTTP 请求（finally 保证 destroy）
    const httpRequest = http.createHttp()
    let result: HttpResult
    try {
      const response = await httpRequest.request(c.url, {
        method: c.method,
        header: c.headers,
        extraData: c.body,
        expectDataType: http.HttpDataType.STRING,
        connectTimeout: AppConfig.CONNECT_TIMEOUT,
        readTimeout: AppConfig.READ_TIMEOUT
      })
      result = {
        code: response.responseCode,
        raw: response.result as string
      }
    } finally {
      httpRequest.destroy()
    }

    // ③ 响应阶段：依次过每个拦截器的 onResponse
    for (const it of this.interceptors) {
      if (it.onResponse) {
        result = it.onResponse(result)
      }
    }
    return result
  }

  // ==================== 便捷方法 ====================

  /**
   * GET 请求
   * @param url     业务路径（相对 baseURL，如 '/api/subjects'）或绝对 URL
   * @param query   可选的查询参数对象，会自动拼接成 ?k1=v1&k2=v2
   */
  async get(url: string, query?: Record<string, string>): Promise<HttpResult> {
    const fullUrl: string = this.appendQuery(url, query)
    return this.request({ url: fullUrl, method: http.RequestMethod.GET })
  }

  /**
   * POST 请求（JSON Body）
   * @param url   业务路径或绝对 URL
   * @param body  请求体对象，自动 JSON.stringify
   */
  async post(url: string, body?: object): Promise<HttpResult> {
    return this.request({
      url,
      method: http.RequestMethod.POST,
      headers: { 'Content-Type': 'application/json' },
      body: body !== undefined ? JSON.stringify(body) : undefined
    })
  }

  /**
   * PUT 请求（JSON Body）
   */
  async put(url: string, body?: object): Promise<HttpResult> {
    return this.request({
      url,
      method: http.RequestMethod.PUT,
      headers: { 'Content-Type': 'application/json' },
      body: body !== undefined ? JSON.stringify(body) : undefined
    })
  }

  /**
   * DELETE 请求
   */
  async delete(url: string): Promise<HttpResult> {
    return this.request({ url, method: http.RequestMethod.DELETE })
  }

  // ==================== 私有工具方法 ====================

  /**
   * 相对路径自动拼接 baseURL；绝对 URL 原样返回
   *   '/api/login'                  → 'http://localhost:3000/api/login'
   *   'https://other.com/api/x'     → 'https://other.com/api/x'（原样）
   */
  private resolveUrl(url: string): string {
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url
    }
    return AppConfig.BASE_URL + url
  }

  /**
   * 把 query 对象拼成 ?k1=v1&k2=v2 追加到 URL 后面
   */
  private appendQuery(url: string, query?: Record<string, string>): string {
    if (!query) {
      return url
    }
    const parts: string[] = []
    for (const key of Object.keys(query)) {
      parts.push(`${encodeURIComponent(key)}=${encodeURIComponent(query[key])}`)
    }
    if (parts.length === 0) {
      return url
    }
    const sep: string = url.includes('?') ? '&' : '?'
    return url + sep + parts.join('&')
  }
}
