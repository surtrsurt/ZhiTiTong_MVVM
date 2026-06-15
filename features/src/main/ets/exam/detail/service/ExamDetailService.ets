/**
 * ExamDetailService —— 答题详情页相关接口封装(扩展任务)
 *
 * 对接 exam-java 后端的 3 个接口:
 *   1. GET  /api/exams/{examId}/questions     拉取试卷题目列表
 *   2. POST /api/useranswer/submit            单题作答上报
 *   3. POST /api/userexams/{examId}/submit    交卷计算分数
 *
 * 关于字段映射:
 *   后端 Question 实体的 options 字段是 JSON 字符串(如 '["A","B","C","D"]'),
 *   而前端 QuestionItem.options 需要的是 string[]。本 Service 内部的 mapper 函数
 *   负责把后端原始 JSON 解析后转成前端业务类型,避免污染 ViewModel。
 *
 *   后端交卷结果用 snake_case 字段(right_count / wrong_count / total_count),
 *   前端 AnswerResult 用 camelCase——mapper 同样负责字段映射。
 */

import { BaseService, QuestionItem, AnswerResult } from '@zhititong/common'

// ==================== 请求/响应类型 ====================

/** 单题作答请求体(对应后端 SubmitAnswerRequest)*/
interface SubmitAnswerRequest {
  questionId: number
  userAnswer: string
}

// ==================== Service 类 ====================

export class ExamDetailService extends BaseService {
  /**
   * 拉取某张试卷的所有题目(含用户已作答状态,后端 join user_answers 表返回)
   */
  async getQuestions(examId: number): Promise<QuestionItem[]> {
    const raw: Record<string, Object>[] = await this.getJson<Record<string, Object>[]>(
      `/api/exams/${examId}/questions`
    )
    // 用 mapper 把后端原始对象数组转成前端 QuestionItem 数组
    return raw.map((r: Record<string, Object>): QuestionItem => ExamDetailService.toQuestionItem(r))
  }

  /**
   * 上报单题作答(后端 code=201 表示成功)
   * 业务侧 fire-and-forget 调用:不阻塞 UI,失败时仅记日志
   */
  async submitAnswer(questionId: number, userAnswer: string): Promise<void> {
    const body: SubmitAnswerRequest = { questionId: questionId, userAnswer: userAnswer }
    // postJson 内部已处理 HTTP 错误;业务码 201 在此显式判断
    const resp: Record<string, Object> = await this.postJson<Record<string, Object>>(
      '/api/useranswer/submit', body
    )
    const code: number = Number(resp['code'])
    if (code !== 201) {
      const msg: string = String(resp['message'])
      throw new Error(`单题作答失败:${msg}`)
    }
  }

  /**
   * 交卷:后端综合所有 user_answers 计算得分,返回完整答题结果
   */
  async submitExam(examId: number): Promise<AnswerResult> {
    const raw: Record<string, Object> = await this.postJson<Record<string, Object>>(
      `/api/userexams/${examId}/submit`
    )
    return ExamDetailService.toAnswerResult(raw, examId)
  }

  // ==================== 字段映射器 ====================

  /**
   * 后端 Question(原始)→ 前端 QuestionItem
   *
   * 主要工作:把 options 字段从 JSON 字符串解析成 string[]
   */
  private static toQuestionItem(raw: Record<string, Object>): QuestionItem {
    // 1) 解析 options:后端是 JSON 字符串,前端要 string[]
    let optionsArr: string[] = []
    const optsRaw: Object = raw['options']
    if (optsRaw !== undefined && optsRaw !== null) {
      const optStr: string = String(optsRaw)
      try {
        optionsArr = JSON.parse(optStr) as string[]
      } catch (e) {
        optionsArr = []
      }
    }

    // 2) 构造 QuestionItem(基础字段)
    const item: QuestionItem = new QuestionItem(
      Number(raw['id']),
      Number(raw['examId']),
      String(raw['type']),
      String(raw['question']),
      optionsArr,
      String(raw['correctAnswer']),
      raw['analysis'] !== undefined && raw['analysis'] !== null ? String(raw['analysis']) : ''
    )

    // 3) 设置 @Trace 字段(用户已作答状态)
    item.userAnswer = raw['userAnswer'] !== undefined && raw['userAnswer'] !== null
      ? String(raw['userAnswer']) : ''
    item.isCorrect = raw['isCorrect'] !== undefined && raw['isCorrect'] !== null
      ? Number(raw['isCorrect']) : 0

    return item
  }

  /**
   * 后端交卷结果 Map → 前端 AnswerResult
   *
   * 主要工作:snake_case(right_count / wrong_count / total_count)→ camelCase
   */
  private static toAnswerResult(raw: Record<string, Object>, examId: number): AnswerResult {
    // 处理嵌套的 questions 数组
    const rawQuestions: Record<string, Object>[] = (raw['questions'] as Record<string, Object>[]) ?? []
    const questionItems: QuestionItem[] = rawQuestions.map(
      (q: Record<string, Object>): QuestionItem => ExamDetailService.toQuestionItem(q)
    )

    return new AnswerResult(
      examId,
      Number(raw['score']),
      Number(raw['right_count']),
      Number(raw['wrong_count']),
      Number(raw['total_count']),
      questionItems
    )
  }
}
