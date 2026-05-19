/**
 * LoginService —— 登录/注册接口的业务封装
 *
 * 职责：把 LoginViewModel 与 exam-java 后端的 /api/login、/api/register 两个接口之间
 * 那段"构造请求体 → 发 HTTP → 解析响应"的链路统一封装。
 *
 * 继承 BaseService 后获得的能力：
 *   - protected this.postJson<T>(path, body) 一行发 POST
 *   - 自动经过 HttpClient 的拦截器链（Token 注入 + 日志打印）
 *   - 自动 JSON.parse、HTTP 错误自动抛
 *
 * 业务侧（LoginViewModel）只需要 new 一个 LoginService 实例后调用 login / register 即可。
 */

import { BaseService, ApiResponse, UserInfo } from '@zhititong/common'

// ==================== API 类型定义 ====================

/**
 * 登录请求体（对应 exam-java LoginRequest）
 */
export interface LoginRequest {
  username: string
  password: string
}

/**
 * 登录响应（对应 exam-java LoginResponse）
 *
 * 注意结构：顶层除了 message / code 之外，还有 token 与 data（用户信息）两个并列字段。
 * 这与项目里通用的 ApiResponse<T> { message, code, data } 略有不同——因为登录接口
 * 需要把 token 单独放在顶层方便业务侧取。
 */
export interface LoginResponse {
  message: string
  code: number
  token?: string       // 业务成功（code=200）时返回
  data?: UserInfo      // 业务成功时返回用户信息
}

/**
 * 注册请求体（对应 exam-java RegisterRequest）
 */
export interface RegisterRequest {
  username: string
  password: string
  avatar?: string
}

// ==================== Service 类 ====================

export class LoginService extends BaseService {
  /**
   * 登录
   *
   * @return 后端 LoginResponse 顶层对象（业务侧自行判断 code === 200 是否成功）
   * @throws HTTP 4xx/5xx 或 JSON 解析失败时由 BaseService 抛 Error
   */
  async login(req: LoginRequest): Promise<LoginResponse> {
    return this.postJson<LoginResponse>('/api/login', req)
  }

  /**
   * 注册
   *
   * @return 后端 ApiResponse<UserInfo>（业务侧自行判断 code === 201 是否成功）
   * @throws HTTP 4xx/5xx 或 JSON 解析失败时由 BaseService 抛 Error
   */
  async register(req: RegisterRequest): Promise<ApiResponse<UserInfo>> {
    return this.postJson<ApiResponse<UserInfo>>('/api/register', req)
  }
}
