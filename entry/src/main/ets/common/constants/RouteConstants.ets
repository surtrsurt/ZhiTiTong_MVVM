// 路由常量统一收敛，避免到处写魔法字符串
export class RouteConstants {
  // 应用级路由（RootDomain）
  static readonly LOGIN: string = 'app.Login'
  static readonly MAIN: string = 'app.Main'

  // Home域内路由
  static readonly EXAM_DETAIL: string = 'ExamDetail'
  static readonly ANSWER_RESULT: string = 'AnswerResult'

  // Exam域内路由
  static readonly EXAM_LIST: string = 'ExamList'

  // Mine域内路由
  static readonly USER_CENTER: string = 'UserCenter'
}
