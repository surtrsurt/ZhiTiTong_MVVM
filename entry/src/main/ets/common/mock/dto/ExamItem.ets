/**
 * 考卷 DTO
 * 用于首页推荐列表（V4）和科目下的考卷列表（V6）
 */
export class ExamItem {
  // 考卷ID
  id: number = 0
  // 所属科目ID
  subjectId: number = 0
  // 考卷标题
  title: string = ''
  // 考卷总分
  score: number = 0
  // 题目总数
  totalQuestions: number = 0
  // 已答题目数
  answeredQuestions: number = 0

  constructor(id: number = 0, subjectId: number = 0, title: string = '',
    score: number = 0, totalQuestions: number = 0, answeredQuestions: number = 0) {
    this.id = id
    this.subjectId = subjectId
    this.title = title
    this.score = score
    this.totalQuestions = totalQuestions
    this.answeredQuestions = answeredQuestions
  }
}
