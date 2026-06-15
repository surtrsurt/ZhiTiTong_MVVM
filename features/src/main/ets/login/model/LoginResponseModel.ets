/**
 * 登录响应数据模型
 */
export class LoginResponseModel {
  success: boolean = false
  message: string = ''
  userInfo?: UserInfoModel
}

/**
 * 用户信息模型
 */
export class UserInfoModel {
  id: number = 0
  username: string = ''
  nickname?: string
}
