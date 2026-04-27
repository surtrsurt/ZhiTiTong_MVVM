/**
 * 字号设置数据类
 *
 * 通过 @ObservedV2 + @Trace 让 fontSize 字段变化可被 ArkUI 追踪：
 *   - 任意页面修改 fontSize → 所有 connect 同一 key 的页面 UI 自动刷新
 *   - 配合 PersistenceV2.connect 自动完成磁盘持久化
 *
 * fontSize 表示"字号偏移量"：
 *   0  → 标准（默认）
 *   正值 → 字号增大（适合长者、视障人士）
 *   负值 → 字号减小（屏幕小、信息密集时）
 *
 * 实际字号 = 各页面定义的基准字号 + this.fontSize
 */
@ObservedV2
export class FontSetting {
  @Trace fontSize: number = 0
}

/**
 * 字号档位描述
 */
export interface FontLevel {
  label: string   // 下拉框中显示的文字
  size: number    // 对应的 fontSize 偏移量
}

/**
 * 5 档对称式字号档位定义
 *
 * 以"标准"为中点左右对称，便于用户理解"小→大"的渐进关系。
 * 修改本数组即可统一调整所有 Select 选项与对应偏移量，无需改动消费方代码。
 */
export const FONT_LEVELS: FontLevel[] = [
  { label: '极小', size: -4 },
  { label: '小',   size: -2 },
  { label: '标准', size:  0 },
  { label: '大',   size:  2 },
  { label: '极大', size:  4 }
]
