/**
 * 本地 Mock 数据仓库（模块级单例）
 *
 * 作用：
 *   - 为首页/刷题/答题/个人中心等模块提供统一的"内存数据库"
 *   - 避免多个模块各自维护一份数据，保证同一考卷 ID 在不同页面看到的内容一致
 *
 * 教学简化：
 *   - 这是一个进程内单例（import 时加载一次），重启 app 所有答题状态会清零
 *   - 实际项目中，数据应通过网络请求拉取、用 Preferences 或数据库本地持久化
 *     （同学们在项目6/项目7会陆续学习这些内容）
 */
import { AnswerResult } from './dto/AnswerResult'
import { ExamItem } from './dto/ExamItem'
import { QuestionItem } from './dto/QuestionItem'
import { SubjectItem } from './dto/SubjectItem'
import { UserStats } from './dto/UserStats'

class MockStore {
  // ---- 基础数据：6个科目 ----
  private subjects: SubjectItem[] = [
    new SubjectItem(1, 'Java基础', 3, 0),
    new SubjectItem(2, 'Python入门', 3, 0),
    new SubjectItem(3, '鸿蒙应用开发', 3, 0),
    new SubjectItem(4, '数据结构', 3, 0),
    new SubjectItem(5, 'HTML/CSS', 3, 0),
    new SubjectItem(6, 'JavaScript', 3, 0)
  ]

  // ---- 基础数据：每个科目 3 张考卷，共 18 张 ----
  private exams: ExamItem[] = [
    // Java 基础
    new ExamItem(101, 1, 'Java 基础语法测试', 100, 5, 0),
    new ExamItem(102, 1, 'Java 面向对象测试', 100, 5, 0),
    new ExamItem(103, 1, 'Java 常用类库测试', 100, 5, 0),
    // Python 入门
    new ExamItem(201, 2, 'Python 基础语法测试', 100, 5, 0),
    new ExamItem(202, 2, 'Python 数据结构测试', 100, 5, 0),
    new ExamItem(203, 2, 'Python 函数与模块测试', 100, 5, 0),
    // 鸿蒙应用开发
    new ExamItem(301, 3, 'ArkTS 语言基础', 100, 5, 0),
    new ExamItem(302, 3, 'ArkUI 常用组件', 100, 5, 0),
    new ExamItem(303, 3, 'V2 状态管理', 100, 5, 0),
    // 数据结构
    new ExamItem(401, 4, '数组与链表', 100, 5, 0),
    new ExamItem(402, 4, '栈与队列', 100, 5, 0),
    new ExamItem(403, 4, '树与图', 100, 5, 0),
    // HTML/CSS
    new ExamItem(501, 5, 'HTML5 标签基础', 100, 5, 0),
    new ExamItem(502, 5, 'CSS3 选择器与盒模型', 100, 5, 0),
    new ExamItem(503, 5, 'CSS3 布局与动画', 100, 5, 0),
    // JavaScript
    new ExamItem(601, 6, 'JS 基础语法', 100, 5, 0),
    new ExamItem(602, 6, 'JS 函数与对象', 100, 5, 0),
    new ExamItem(603, 6, 'ES6 新特性', 100, 5, 0)
  ]

  // ---- 题目数据：每张考卷 5 道题 ----
  // 为简化硬编码工作量，此处只写了几张考卷的详细题目，
  // 其他考卷在 buildQuestions() 中按模板批量生成
  private questions: QuestionItem[] = this.buildQuestions()

  // 构造每张考卷的题目（单选 + 判断混合）
  private buildQuestions(): QuestionItem[] {
    const list: QuestionItem[] = []
    // 鸿蒙 301（作为主打考卷，提供真实题干）
    list.push(new QuestionItem(30101, 301, 'single',
      'ArkTS 中用于声明组件状态变量的装饰器是？',
      ['@State', '@Prop', '@Local', '@Link'], '@Local',
      '@Local 是 @ComponentV2 体系下声明组件内部状态的装饰器，@State 属于 V1 体系。'))
    list.push(new QuestionItem(30102, 301, 'single',
      'ArkTS 中 @ComponentV2 搭配的状态装饰器不包括以下哪一个？',
      ['@Local', '@Param', '@Event', '@State'], '@State',
      '@ComponentV2 使用 @Local / @Param / @Event 等新装饰器，@State 属于 V1 体系不能混用。'))
    list.push(new QuestionItem(30103, 301, 'true-false',
      '@Trace 装饰器只能用于 @ObservedV2 修饰的类中。',
      ['正确', '错误'], '正确',
      '@Trace 必须在 @ObservedV2 类里使用，这样字段变化才能被观察并触发 UI 刷新。'))
    list.push(new QuestionItem(30104, 301, 'single',
      '下列哪个装饰器用于父子组件单向数据传递？',
      ['@Local', '@Param', '@Event', '@Monitor'], '@Param',
      '@Param 用于子组件接收父组件传入的只读参数，是 V2 体系的单向传值装饰器。'))
    list.push(new QuestionItem(30105, 301, 'true-false',
      'NavPathStack 的 pushPath 方法可以携带自定义参数。',
      ['正确', '错误'], '正确',
      'pushPath 的 NavPathInfo 支持 param 字段，目标页可通过 getParamByName 取到。'))

    // 鸿蒙 302
    list.push(new QuestionItem(30201, 302, 'single',
      '下列哪个组件用于显示图片？',
      ['Text', 'Image', 'Button', 'Video'], 'Image',
      'Image 组件用于渲染图片，支持本地资源、网络地址以及 PixelMap。'))
    list.push(new QuestionItem(30202, 302, 'single',
      'List 组件中，子项应使用以下哪个组件包裹？',
      ['Column', 'ListItem', 'Flex', 'Stack'], 'ListItem',
      'List 的直接子节点必须是 ListItem，否则无法享受列表的复用和滚动优化。'))
    list.push(new QuestionItem(30203, 302, 'true-false',
      'Swiper 组件默认开启自动播放。',
      ['正确', '错误'], '错误',
      'Swiper 的 autoPlay 默认为 false，需要显式设置为 true 才会自动轮播。'))
    list.push(new QuestionItem(30204, 302, 'single',
      'Grid 组件用 columnsTemplate 设置列数，"1fr 1fr" 表示？',
      ['1列', '2列等宽', '3列等宽', '自动布局'], '2列等宽',
      '"1fr 1fr" 表示两个等比例的列，按剩余空间 1:1 分配，形成 2 列等宽布局。'))
    list.push(new QuestionItem(30205, 302, 'true-false',
      'Tabs 组件的 barPosition 属性可以设置 tab 栏显示在底部。',
      ['正确', '错误'], '正确',
      'barPosition 支持 Start（顶部）和 End（底部），设置为 End 即可让 tab 栏显示在底部。'))

    // 鸿蒙 303
    list.push(new QuestionItem(30301, 303, 'single',
      'V2 状态管理中，组件根状态装饰器是？',
      ['@State', '@Local', '@Provide', '@Watch'], '@Local',
      '@Local 是 V2 体系组件私有状态装饰器，@State 属于 V1 体系。'))
    list.push(new QuestionItem(30302, 303, 'single',
      '跨组件共享状态，V2 推荐使用以下哪一对装饰器？',
      ['@State/@Prop', '@Provide/@Consume', '@Provider/@Consumer', '@Link/@Prop'], '@Provider/@Consumer',
      'V2 体系使用 @Provider 和 @Consumer（大写结尾）作为跨层级共享状态的标准装饰器对。'))
    list.push(new QuestionItem(30303, 303, 'true-false',
      '@Computed 装饰器用于创建派生状态，依赖变化时自动重新计算。',
      ['正确', '错误'], '正确',
      '@Computed 声明派生属性，框架会自动跟踪依赖，在依赖变化时重新求值并缓存结果。'))
    list.push(new QuestionItem(30304, 303, 'single',
      '对被 @Trace 标注的数组字段，直接修改元素属性是否触发 UI 刷新？',
      ['一定触发', '元素本身是 @ObservedV2 才触发', '从不触发', '只有重新赋值整个数组才触发'], '元素本身是 @ObservedV2 才触发',
      '@Trace 只观测引用变化；若要感知元素内部属性变化，元素类必须同时被 @ObservedV2 修饰。'))
    list.push(new QuestionItem(30305, 303, 'true-false',
      '@Monitor 装饰器用于监听状态变量的变化。',
      ['正确', '错误'], '正确',
      '@Monitor 是 V2 体系下的变化监听器，可在状态变量变化时执行回调函数。'))

    // 其他考卷用占位题（同学们可以按需扩充）
    for (const exam of this.exams) {
      if (list.some(q => q.examId === exam.id)) {
        continue
      }
      for (let i = 1; i <= 5; i++) {
        const qid = exam.id * 100 + i
        const isSingle = i % 2 === 1
        list.push(new QuestionItem(qid, exam.id,
          isSingle ? 'single' : 'true-false',
          `【${exam.title}】第 ${i} 题：示例题干（同学们可替换为真实题目）`,
          isSingle ? ['选项A', '选项B', '选项C', '选项D'] : ['正确', '错误'],
          isSingle ? '选项A' : '正确',
          '示例解析：同学们可替换为对应题目的知识点讲解。'))
      }
    }
    return list
  }

  // ---- 用户数据 ----
  private userStats: UserStats = new UserStats('admin', '管理员', 0, 0)

  // ========== 查询接口 ==========

  /** V4 首页：随机推荐试卷 */
  getRecommendExams(limit: number): ExamItem[] {
    // 使用 sort + random 做随机打乱后截取
    const copy = this.exams.slice()
    copy.sort(() => Math.random() - 0.5)
    return copy.slice(0, limit)
  }

  /** V5 科目列表：全部科目 */
  getSubjects(): SubjectItem[] {
    // 返回科目并刷新 finishedCount（根据 exams 中的 answeredQuestions 动态计算）
    return this.subjects.map(s => {
      const finished = this.exams.filter(e =>
        e.subjectId === s.id && e.answeredQuestions >= e.totalQuestions
      ).length
      return new SubjectItem(s.id, s.name, s.totalExams, finished)
    })
  }

  /** V6 考卷列表：按科目获取考卷 */
  getExamsBySubject(subjectId: number): ExamItem[] {
    return this.exams.filter(e => e.subjectId === subjectId)
  }

  /** V7 答题详情：按考卷获取题目列表 */
  getQuestionsByExam(examId: number): QuestionItem[] {
    return this.questions.filter(q => q.examId === examId)
  }

  /** V9 个人中心：用户答题统计 */
  getUserStats(): UserStats {
    return this.userStats
  }

  /** 通过考卷ID获取完整考卷信息（V7/V8 复用） */
  getExamById(examId: number): ExamItem | undefined {
    return this.exams.find(e => e.id === examId)
  }

  // ========== 写入接口 ==========

  /**
   * V7：记录用户某题的作答
   * 会同步更新 userStats 和 exam 的 answeredQuestions
   */
  submitAnswer(examId: number, questionId: number, answer: string): void {
    const q = this.questions.find(item => item.id === questionId && item.examId === examId)
    if (!q) {
      return
    }
    const wasAnswered = q.userAnswer !== ''
    q.userAnswer = answer
    q.isCorrect = answer === q.correctAnswer ? 1 : -1

    if (!wasAnswered) {
      this.userStats.totalAnswers += 1
      if (q.isCorrect === -1) {
        this.userStats.wrongAnswers += 1
      }
    }
  }

  /**
   * V7 交卷 → V8：汇总当前考卷的答题结果
   */
  computeAnswerResult(examId: number): AnswerResult {
    const qs = this.getQuestionsByExam(examId)
    const rightCount = qs.filter(q => q.isCorrect === 1).length
    const wrongCount = qs.filter(q => q.isCorrect === -1).length
    const exam = this.getExamById(examId)
    const perScore = exam ? Math.floor(exam.score / qs.length) : 0
    const score = rightCount * perScore

    // 同步更新考卷的已答数
    if (exam) {
      exam.answeredQuestions = qs.filter(q => q.userAnswer !== '').length
    }

    return new AnswerResult(examId, score, rightCount, wrongCount, qs.length, qs)
  }

  /**
   * V8 重做：清空当前考卷所有题目的作答记录
   */
  resetExam(examId: number): void {
    const qs = this.getQuestionsByExam(examId)
    qs.forEach(q => {
      q.userAnswer = ''
      q.isCorrect = 0
    })
    const exam = this.getExamById(examId)
    if (exam) {
      exam.answeredQuestions = 0
    }
  }
}

// 模块级单例：整个应用共用一份 MockStore 实例
export const mockStore: MockStore = new MockStore()
