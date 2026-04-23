/**
 * 题目 DTO
 * 注意：userAnswer / isCorrect 字段用 @Trace 标记，
 * 以便答题页（V7）修改这些字段时触发 UI 刷新
 */
@ObservedV2
export class QuestionItem {
  // 题目ID
  id: number = 0
  // 所属考卷ID
  examId: number = 0
  // 题目类型：single=单选，true-false=判断
  type: string = 'single'
  // 题干
  question: string = ''
  // 选项列表
  options: string[] = []
  // 正确答案（对应 options 的内容）
  correctAnswer: string = ''
  // 答案解析：在 V7 答题页作答后显示在最下方
  analysis: string = ''

  // 用户作答（空串表示未作答）
  @Trace userAnswer: string = ''
  // 是否答对：0=未判定，1=正确，-1=错误
  @Trace isCorrect: number = 0

  constructor(id: number = 0, examId: number = 0, type: string = 'single',
    question: string = '', options: string[] = [], correctAnswer: string = '',
    analysis: string = '') {
    this.id = id
    this.examId = examId
    this.type = type
    this.question = question
    this.options = options
    this.correctAnswer = correctAnswer
    this.analysis = analysis
  }
}
