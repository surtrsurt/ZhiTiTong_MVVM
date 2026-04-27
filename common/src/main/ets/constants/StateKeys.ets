/**
 * 应用级状态管理 key 集中管理类
 *
 * AppStorageV2 / PersistenceV2 通过字符串 key 关联状态对象。
 * 把所有 key 集中在此处声明可以避免：
 *   1) 多处硬编码字符串导致拼写错误 → 不同页面 connect 到不同 key
 *   2) 同一 key 被两个不同类型的对象 connect → 应用 crash
 *
 * 命名规则：全大写 + 下划线，与 PersistenceV2 / AppStorageV2 的语义一致。
 */
export class StateKeys {
  // 全局字号设置（PersistenceV2 持久化）
  static readonly FONT_SETTING: string = 'font_setting'
}
