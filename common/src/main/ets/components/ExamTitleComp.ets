/**
 * 自定义标题栏组件（V6/V7/V8 共用）
 *
 * 场景：考卷列表、答题详情、答题结果等子页都需要一个
 *   「左侧返回按钮 + 居中标题」的标题栏，与首页/刷题 Tab 页
 *    的主题色保持一致（深蓝底、白字）
 *
 * 设计要点：
 *   - 用 RelativeContainer 让标题"绝对居中"，不会被返回按钮宽度推偏
 *   - 返回动作通过 @Event backAction 上抛给父组件处理
 *     （由父组件决定调用 pageStack.pop() 还是其他逻辑）
 */
import { CommonConstants } from '../constants/CommonConstants'

@ComponentV2
export struct ExamTitleComp {
  // 返回按钮图标资源
  @Param @Require back: Resource
  // 标题文字（支持国际化字符串资源）
  @Param @Require titleText: ResourceStr
  // 标题颜色
  @Param titleColor: Color | Resource = Color.White
  // 返回按钮点击回调（由父组件注入）
  @Event backAction: () => void = () => {}

  build() {
    RelativeContainer() {
      // 左侧：返回按钮
      Image(this.back)
        .width(CommonConstants.EXAM_TITLE_BACK_SIZE)
        .height(CommonConstants.EXAM_TITLE_BACK_SIZE)
        .id('backBtn')
        .alignRules({
          left: { anchor: '__container__', align: HorizontalAlign.Start },
          center: { anchor: '__container__', align: VerticalAlign.Center }
        })
        .offset({ x: CommonConstants.EXAM_TITLE_PADDING })
        .onClick(() => {
          this.backAction()
        })

      // 中间：标题文字（相对容器居中，避免被返回按钮推偏）
      Text(this.titleText)
        .fontSize(CommonConstants.EXAM_TITLE_FONT_SIZE)
        .fontColor(this.titleColor)
        .fontWeight(FontWeight.Bold)
        .id('titleText')
        .alignRules({
          middle: { anchor: '__container__', align: HorizontalAlign.Center },
          center: { anchor: '__container__', align: VerticalAlign.Center }
        })
    }
    .width(CommonConstants.FULL_PARENT)
    .height(CommonConstants.EXAM_TITLE_HEIGHT)
  }
}
