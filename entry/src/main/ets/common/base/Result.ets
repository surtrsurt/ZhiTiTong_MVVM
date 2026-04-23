/**
 * 统一的返回结果封装
 * 用于统一处理成功和失败的情况
 */
export class Result<T> {
  ok: boolean
  value?: T
  errorCode?: number
  errorMessage?: string

  private constructor(ok: boolean, value?: T, errorCode?: number, errorMessage?: string) {
    this.ok = ok
    this.value = value
    this.errorCode = errorCode
    this.errorMessage = errorMessage
  }

  // 创建成功结果
  static ok<T>(value?: T): Result<T> {
    return new Result<T>(true, value)
  }

  // 创建失败结果
  static fail<T>(errorCode: number, errorMessage: string): Result<T> {
    return new Result<T>(false, undefined, errorCode, errorMessage)
  }
}
