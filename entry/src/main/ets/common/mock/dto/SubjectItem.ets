/**
 * 科目 DTO
 * 用于科目列表页（V5）展示
 */
export class SubjectItem {
  // 科目ID
  id: number = 0
  // 科目名称
  name: string = ''
  // 该科目下的考卷总数
  totalExams: number = 0
  // 该科目下已完成的考卷数
  finishedCount: number = 0

  constructor(id: number = 0, name: string = '', totalExams: number = 0, finishedCount: number = 0) {
    this.id = id
    this.name = name
    this.totalExams = totalExams
    this.finishedCount = finishedCount
  }
}
