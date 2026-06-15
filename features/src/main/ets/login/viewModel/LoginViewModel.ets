/**
 * 登录/注册 ViewModel
 *
 * 项目6 任务二改造：
 *   - 删除 mockLoginCheck / mockRegisterCheck / delay 三个 mock 方法
 *   - 引入 LoginService 调用 exam-java 后端真实接口
 *   - 登录成功后通过 SessionManager 保存 Token + UserInfo 到 Preferences
 *
 * 业务流程：
 *   登录： submit() → LoginService.login() → 检查 code===200 →
 *          SessionManager.saveToken/saveUserInfo → 返回 Result
 *   注册： submit() → LoginService.register() → 检查 code===201 → 自动 login（同上）
 *          （后端 register 接口不返回 token,所以必须再调一次 login 才能拿到登录凭证）
 */

import { BaseViewModel } from '@zhititong/common'
import { Result, ValidationUtil, SessionManager } from '@zhititong/common'
import { LoginResponseModel, UserInfoModel } from '../model/LoginResponseModel'
import { LoginService, LoginRequest, RegisterRequest } from '../service/LoginService'

@ObservedV2
export class LoginViewModel extends BaseViewModel {
  // 表单输入字段
  // 注意：开发调试期间预填默认账号，避免每次登录都要手动输入
  // 教材正式发布前应改回空字符串
  @Trace username: string = 'admin'
  @Trace password: string = '123456'
  @Trace confirmPwd: string = ''  // 确认密码（注册时使用）

  // 登录/注册切换状态
  @Trace isReg: boolean = false  // false=登录，true=注册

  // 登录/注册成功后的用户信息（业务层模型，供 UI 显示）
  @Trace userInfo?: UserInfoModel

  // 持有 Service 实例：发起真实 HTTP 请求
  private loginService: LoginService = new LoginService()

  /**
   * 提交登录或注册操作
   * 注册成功后会自动再调一次登录，确保拿到 Token 后再返回。
   */
  async submit(): Promise<Result<LoginResponseModel>> {
    // 1. 清除之前的错误信息
    this.clearError()

    // 2. 用户名验证
    const usernameValidation = ValidationUtil.validateUsername(this.username)
    if (!usernameValidation.isValid) {
      this.setError(usernameValidation.message ?? '用户名不合法')
      return Result.fail(-1, usernameValidation.message ?? '用户名不合法')
    }

    // 3. 密码验证
    const passwordValidation = ValidationUtil.validatePassword(this.password)
    if (!passwordValidation.isValid) {
      this.setError(passwordValidation.message ?? '密码不合法')
      return Result.fail(-1, passwordValidation.message ?? '密码不合法')
    }

    // 4. 注册时需要验证确认密码
    if (this.isReg) {
      const confirmValidation = ValidationUtil.validateConfirmPassword(this.password, this.confirmPwd)
      if (!confirmValidation.isValid) {
        this.setError(confirmValidation.message ?? '确认密码不一致')
        return Result.fail(-1, confirmValidation.message ?? '确认密码不一致')
      }
    }

    // 5. 显示加载状态
    this.setLoading(true)

    try {
      // 6. 如果是注册流程：先调 register,成功后再走 login
      if (this.isReg) {
        const registerReq: RegisterRequest = {
          username: this.username,
          password: this.password
        }
        const registerResp = await this.loginService.register(registerReq)
        if (registerResp.code !== 201) {
          this.setError(registerResp.message)
          this.logger.error(`注册失败：${registerResp.message}`)
          return Result.fail(registerResp.code, registerResp.message)
        }
        this.logger.info(`注册成功，开始自动登录：${this.username}`)
      }

      // 7. 登录流程（无论是单独登录还是注册后自动登录,这一段都要走）
      const loginReq: LoginRequest = {
        username: this.username,
        password: this.password
      }
      const loginResp = await this.loginService.login(loginReq)

      if (loginResp.code !== 200) {
        this.setError(loginResp.message)
        this.logger.error(`登录失败：${loginResp.message}`)
        return Result.fail(loginResp.code, loginResp.message)
      }

      // 8. 登录成功：保存 Token + UserInfo 到 Preferences 实现持久化
      if (loginResp.token !== undefined && loginResp.token !== '') {
        await SessionManager.saveToken(loginResp.token)
      }
      if (loginResp.data !== undefined) {
        await SessionManager.saveUserInfo(loginResp.data)
      }

      // 9. 构造业务层模型供 UI 显示
      const userModel: UserInfoModel = new UserInfoModel()
      userModel.id = loginResp.data?.id ?? 0
      userModel.username = loginResp.data?.username ?? this.username
      userModel.nickname = loginResp.data?.username ?? this.username
      this.userInfo = userModel

      this.logger.info(`${this.isReg ? '注册并登录' : '登录'}成功：${userModel.username}`)

      // 10. 包装为 Result<LoginResponseModel> 返回给 View
      const responseModel: LoginResponseModel = new LoginResponseModel()
      responseModel.success = true
      responseModel.message = loginResp.message
      responseModel.userInfo = userModel

      return Result.ok<LoginResponseModel>(responseModel)
    } catch (e) {
      // HTTP 层异常（网络错误 / JSON 解析失败 / HTTP 4xx/5xx）由 BaseService 统一抛 Error
      const errorMsg: string = (e as Error).message !== '' ? (e as Error).message : '操作异常，请稍后重试'
      this.setError(errorMsg)
      this.logger.error(`登录/注册异常：${errorMsg}`)
      return Result.fail(-1, errorMsg)
    } finally {
      // 11. 隐藏加载状态
      this.setLoading(false)
    }
  }
}
