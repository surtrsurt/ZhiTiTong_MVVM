/**
 * 网络层公共类型定义
 *
 * 这是整个网络层的"语言基础"，HttpClient、Interceptor、BaseService 都依赖这里定义的类型。
 *
 * 设计原则：
 *   - 只定义"形状"，不依赖任何具体实现
 *   - 字段命名贴近 HTTP 协议本身（url / method / headers / body / code），降低记忆负担
 *   - 接口最小化：实际项目用得着的才放进来，避免过度设计
 */

import { http } from '@kit.NetworkKit'

/**
 * 请求配置
 *
 * 业务侧调用 httpClient.get/post 时，框架内部会构造出 RequestConfig，
 * 然后传给请求拦截器链逐个加工，最终交给真正的 http.request。
 */
export interface RequestConfig {
  /** 完整请求 URL（拦截器可以在这里拼接 baseURL）*/
  url: string
  /** HTTP 方法 */
  method: http.RequestMethod
  /** 请求头（可被 Token 拦截器追加 Authorization 字段）*/
  headers?: Record<string, string>
  /** 请求体（POST/PUT 用，已序列化为 JSON 字符串）*/
  body?: string
}

/**
 * 响应结果
 *
 * 由 HttpClient 在收到 HttpResponse 后构造，再传给响应拦截器链。
 * 业务侧 (Service 层) 最终拿到的就是这个结构。
 */
export interface HttpResult {
  /** HTTP 状态码（200/401/404/500 等）*/
  code: number
  /** 响应原始字符串（业务侧自行 JSON.parse）*/
  raw: string
}

/**
 * 拦截器接口
 *
 * 两个钩子都是可选——
 *   - 只关心请求阶段：只实现 onRequest（如 TokenInterceptor）
 *   - 只关心响应阶段：只实现 onResponse（如 401 触发跳登录的拦截器）
 *   - 双向都关心：两个都实现（如 LoggingInterceptor）
 */
export interface Interceptor {
  onRequest?(config: RequestConfig): RequestConfig
  onResponse?(result: HttpResult): HttpResult
}
