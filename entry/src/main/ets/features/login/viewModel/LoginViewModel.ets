/**
 * 登录/注册 ViewModel
 * 负责处理登录和注册的业务逻辑和状态管理
 */
import { BaseViewModel } from '../../../common/base/BaseViewModel'
import { Result } from '../../../common/base/Result'
import { ValidationUtil } from '../../../common/utils/ValidationUtil'
import { LoginResponseModel, UserInfoModel } from '../model/LoginResponseModel'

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

  // 登录/注册成功后的用户信息
  @Trace userInfo?: UserInfoModel

  /**
   * 提交登录或注册操作
   * 使用 Mock 数据进行验证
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
      // 6. 模拟网络请求延迟
      await this.delay(1000)

      let result: Result<LoginResponseModel>

      if (this.isReg) {
        // 注册流程
        result = await this.mockRegisterCheck()
        if (result.ok) {
          // 注册成功后自动登录
          this.logger.info(`注册成功，自动登录：${this.userInfo?.username}`)
          result = this.mockLoginCheck()
        }
      } else {
        // 登录流程
        result = this.mockLoginCheck()
      }

      if (result.ok) {
        // 登录/注册成功，保存用户信息
        this.userInfo = result.value?.userInfo
        this.logger.info(`${this.isReg ? '注册并登录' : '登录'}成功：${this.userInfo?.username}`)
      } else {
        // 失败，显示错误信息
        this.setError(result.errorMessage ?? '操作失败')
      }

      return result
    } catch (e) {
      const errorMsg = '操作异常，请稍后重试'
      this.setError(errorMsg)
      this.logger.error(errorMsg)
      return Result.fail(-1, errorMsg)
    } finally {
      // 7. 隐藏加载状态
      this.setLoading(false)
    }
  }

  /**
   * Mock 数据登录验证逻辑
   * 固定账号：admin / 123456
   */
  private mockLoginCheck(): Result<LoginResponseModel> {
    // Mock数据验证：只允许admin/123456登录
    if (this.username === 'admin' && this.password === '123456') {
      const userInfo = new UserInfoModel()
      userInfo.id = 1
      userInfo.username = 'admin'
      userInfo.nickname = '管理员'

      const response = new LoginResponseModel()
      response.success = true
      response.message = '登录成功'
      response.userInfo = userInfo

      return Result.ok<LoginResponseModel>(response)
    }

    // 账号或密码错误
    return Result.fail(-1, '用户名或密码错误')
  }

  /**
   * Mock 数据注册验证逻辑
   * 模拟检查用户名是否已存在
   */
  private async mockRegisterCheck(): Promise<Result<LoginResponseModel>> {
    // Mock数据验证：admin用户名已存在
    if (this.username === 'admin') {
      return Result.fail(-1, '用户名已存在')
    }

    // 注册成功，创建用户信息
    const userInfo = new UserInfoModel()
    userInfo.id = Date.now()  // 使用时间戳作为用户ID
    userInfo.username = this.username
    userInfo.nickname = this.username

    const response = new LoginResponseModel()
    response.success = true
    response.message = '注册成功'
    response.userInfo = userInfo

    return Result.ok<LoginResponseModel>(response)
  }

  /**
   * 延迟函数，用于模拟网络请求
   */
  private delay(ms: number): Promise<void> {
    return new Promise(resolve => setTimeout(resolve, ms))
  }
}
