/**
 * 跨组件导航事件总线
 *
 * 解决：首页 ExamListItemComp "开始做题" → 切到刷题 Tab 并预填对应科目
 * HarmonyOS 的 Tabs 组件没有原生"从外部切到指定 Tab + 携带参数"的能力，
 * 必须用事件总线把"切 Tab 指令"和"目标 subjectId/examId"分两条线传递：
 *
 *   - 事件（emitter）：切 Tab 指令，立即触发，MainPage 监听后改 currentIndex
 *   - 状态（AppStorage）：目标 subjectId/examId，持久化到 ExamSubjectPage 初始化时消费
 *     ——emitter 触发瞬间 ExamSubjectPage 可能还没创建，所以用 AppStorage 兜底
 *
 * 使用示例：
 *   // 触发方（首页 ExamListItemComp.onClick）
 *   import { NavigationEvents } from '@zhititong/common'
 *   NavigationEvents.setPendingSubjectId(exam.subjectId)
 *   NavigationEvents.setPendingExamId(exam.id)
 *   NavigationEvents.emitSwitchToTab(1)
 *
 *   // 监听方（MainPage.aboutToAppear）
 *   NavigationEvents.onSwitchToTab((tabIndex) => {
 *     this.currentIndex = tabIndex
 *   })
 */
import { emitter } from '@kit.BasicServicesKit'

// 切 Tab 事件 ID（emitter.on/emit 的 eventId 只接受 string 或 InnerEvent 对象，不用 number）
const EVENT_SWITCH_TO_TAB: string = 'switchToTab'

// AppStorage 键名常量
const KEY_PENDING_SUBJECT_ID: string = 'pendingSubjectId'
const KEY_PENDING_EXAM_ID: string = 'pendingExamId'

export class NavigationEvents {
  /**
   * 发送"切到指定 Tab"指令
   * @param tabIndex 目标 Tab 下标（0=首页 / 1=刷题 / 2=个人中心）
   */
  static emitSwitchToTab(tabIndex: number): void {
    emitter.emit(EVENT_SWITCH_TO_TAB, { data: { tabIndex } })
  }

  /**
   * 监听"切到指定 Tab"指令（MainPage 在 aboutToAppear 注册，aboutToDisappear 注销）
   * @param callback 回调函数，参数为目标 Tab 下标
   */
  static onSwitchToTab(callback: (tabIndex: number) => void): void {
    emitter.on(EVENT_SWITCH_TO_TAB, (eventData: emitter.EventData) => {
      const tabIndex = eventData.data?.tabIndex as number
      if (typeof tabIndex === 'number') {
        callback(tabIndex)
      }
    })
  }

  /**
   * 注销"切 Tab"监听（MainPage.aboutToDisappear 调用，避免泄漏）
   */
  static offSwitchToTab(): void {
    emitter.off(EVENT_SWITCH_TO_TAB)
  }

  /**
   * 写入待跳转的科目 ID（ExamSubjectPage 初始化时读）
   */
  static setPendingSubjectId(subjectId: number): void {
    AppStorage.setOrCreate(KEY_PENDING_SUBJECT_ID, subjectId)
  }

  /**
   * 写入待跳转的考卷 ID（ExamSubjectPage 初始化时读，triple 模式下推到 detailStack）
   */
  static setPendingExamId(examId: number): void {
    AppStorage.setOrCreate(KEY_PENDING_EXAM_ID, examId)
  }

  /**
   * 一次性读取并清空待跳转的科目 ID（避免下次进入 Tab 时误消费）
   */
  static consumePendingSubjectId(): number {
    const id = AppStorage.get<number>(KEY_PENDING_SUBJECT_ID) ?? 0
    if (id > 0) {
      AppStorage.set<number>(KEY_PENDING_SUBJECT_ID, 0)
    }
    return id
  }

  /**
   * 一次性读取并清空待跳转的考卷 ID
   */
  static consumePendingExamId(): number {
    const id = AppStorage.get<number>(KEY_PENDING_EXAM_ID) ?? 0
    if (id > 0) {
      AppStorage.set<number>(KEY_PENDING_EXAM_ID, 0)
    }
    return id
  }
}
