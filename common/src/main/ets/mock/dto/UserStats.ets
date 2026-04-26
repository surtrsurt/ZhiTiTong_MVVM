/**
 * 用户答题统计 DTO
 *
 * 用于个人中心（V9）展示答题数量和错题数量
 *
 * 响应式设计：
 *   totalAnswers / wrongAnswers 用 @Trace 标注，以便 mockStore 在 V7 答题时
 *   直接修改字段值就能让个人中心页自动刷新（与 QuestionItem 的设计一脉相承）
 */
@ObservedV2
export class UserStats {
  // 用户名
  username: string = ''
  // 用户昵称
  nickname: string = ''
  // 总答题数
  @Trace totalAnswers: number = 0
  // 错题数
  @Trace wrongAnswers: number = 0

  constructor(username: string = '', nickname: string = '',
    totalAnswers: number = 0, wrongAnswers: number = 0) {
    this.username = username
    this.nickname = nickname
    this.totalAnswers = totalAnswers
    this.wrongAnswers = wrongAnswers
  }
}
