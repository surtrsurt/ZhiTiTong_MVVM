import { QuestionItem } from './QuestionItem'

/**
 * 答题结果 DTO
 * V7 交卷时生成，传递给 V8 答题结果页展示
 */
export class AnswerResult {
  // 所属考卷ID
  examId: number = 0
  // 得分
  score: number = 0
  // 答对数量
  rightCount: number = 0
  // 答错数量
  wrongCount: number = 0
  // 题目总数
  totalCount: number = 0
  // 参与判定的题目列表（含 userAnswer / isCorrect）
  questions: QuestionItem[] = []

  constructor(examId: number = 0, score: number = 0, rightCount: number = 0,
    wrongCount: number = 0, totalCount: number = 0, questions: QuestionItem[] = []) {
    this.examId = examId
    this.score = score
    this.rightCount = rightCount
    this.wrongCount = wrongCount
    this.totalCount = totalCount
    this.questions = questions
  }
}
