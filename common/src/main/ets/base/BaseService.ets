/**
 * BaseService —— 业务 Service 的基类
 *
 * 智题通的后端约定所有响应都是统一的 ApiResponse 格式：
 *   { message: string, code: number, data?: T, ...其他扩展字段 }
 *
 * BaseService 提供 getJson / postJson 两个 protected 方法，封装：
 *   - 调用全局 httpClient
 *   - HTTP 状态码检查（非 2xx 抛异常）
 *   - JSON.parse 反序列化
 *
 * 业务 Service（如 LoginService / HomeService）继承 BaseService 后：
 *   - 只需调 this.getJson<LoginResponse>('/api/login')
 *   - 不用关心 createHttp / destroy / 序列化 / 错误处理这些底层细节
 *   - 业务码（response.code === 200/201）检查留给具体 Service 处理——
 *     因为不同接口对"成功"的定义可能不同（登录 200、注册 201）
 */

import { httpClient } from '../network/http'
import { HttpResult } from '../network/types'

/**
 * 后端统一响应格式（智题通约定）
 */
export interface ApiResponse<T> {
  message: string
  code: number
  data?: T
}

export abstract class BaseService {
  /**
   * 发起 GET 请求并解析为业务响应对象
   *
   * @param path   业务路径（如 '/api/subjects'）
   * @param query  可选 query 参数对象
   * @return       后端响应反序列化后的 T 类型对象
   * @throws       HTTP 4xx/5xx 或 JSON 解析失败时抛 Error
   */
  protected async getJson<T>(path: string, query?: Record<string, string>): Promise<T> {
    const result: HttpResult = await httpClient.get(path, query)
    return BaseService.parseBody<T>(result)
  }

  /**
   * 发起 POST 请求并解析为业务响应对象
   *
   * @param path   业务路径（如 '/api/login'）
   * @param body   可选请求体对象（自动 JSON.stringify）
   * @return       后端响应反序列化后的 T 类型对象
   */
  protected async postJson<T>(path: string, body?: object): Promise<T> {
    const result: HttpResult = await httpClient.post(path, body)
    return BaseService.parseBody<T>(result)
  }

  /**
   * 把 HttpResult 转成业务对象的统一逻辑
   *
   * 这里只做"HTTP 层成功"与"JSON 解析"两件事；
   * "业务码（code === 200/201）是否成功"由具体 Service 自己判断，
   * 因为不同接口的成功码可能不同（如 register 返回 201、login 返回 200）。
   */
  private static parseBody<T>(result: HttpResult): T {
    // HTTP 层错误：直接抛
    if (result.code < 200 || result.code >= 300) {
      throw new Error(`HTTP ${result.code}`)
    }
    // 业务层 JSON 解析
    try {
      return JSON.parse(result.raw) as T
    } catch (e) {
      throw new Error('响应解析失败: ' + (e as Error).message)
    }
  }
}
