/**
 * 输入校验工具类
 * 用于验证用户名、密码等输入的合法性
 */
export class ValidationResult {
  isValid: boolean
  message?: string

  constructor(isValid: boolean, message?: string) {
    this.isValid = isValid
    this.message = message
  }
}

export class ValidationUtil {
  /**
   * 验证用户名
   * 规则：3-16个字符，只能包含字母、数字和下划线
   */
  static validateUsername(username: string): ValidationResult {
    if (!username || username.trim() === '') {
      return new ValidationResult(false, '用户名不能为空')
    }
    if (username.length < 3) {
      return new ValidationResult(false, '用户名至少3个字符')
    }
    if (username.length > 16) {
      return new ValidationResult(false, '用户名不能超过16个字符')
    }
    const usernameRegex = /^[a-zA-Z0-9_]+$/
    if (!usernameRegex.test(username)) {
      return new ValidationResult(false, '用户名只能包含字母、数字和下划线')
    }
    return new ValidationResult(true)
  }

  /**
   * 验证密码
   * 规则：6-16个字符
   */
  static validatePassword(password: string): ValidationResult {
    if (!password || password.trim() === '') {
      return new ValidationResult(false, '密码不能为空')
    }
    if (password.length < 6) {
      return new ValidationResult(false, '密码至少6个字符')
    }
    if (password.length > 16) {
      return new ValidationResult(false, '密码不能超过16个字符')
    }
    return new ValidationResult(true)
  }

  /**
   * 验证确认密码
   * 规则：不能为空，且必须与原密码一致
   */
  static validateConfirmPassword(password: string, confirmPassword: string): ValidationResult {
    if (!confirmPassword || confirmPassword.trim() === '') {
      return new ValidationResult(false, '确认密码不能为空')
    }
    if (password !== confirmPassword) {
      return new ValidationResult(false, '两次输入的密码不一致')
    }
    return new ValidationResult(true)
  }
}
