/**
 * 自定义输入框组件
 * 支持图标、占位符、密码输入等功能
 */
import { CommonConstants } from '../constants/CommonConstants'

@ComponentV2
export struct CustomInputComp {
  @Param @Require placeholder: ResourceStr = ''
  @Param @Require icon: ResourceStr = ''
  @Param @Require type: InputType = InputType.Normal
  @Param @Require text: string
  @Event $text: (text: string) => void

  build() {
    Row() {
      if (this.icon) {
        Image(this.icon)
          .width(CommonConstants.PREFIX_ICON_WIDTH)
      }

      TextInput({
        placeholder: this.placeholder,
        text: this.text
      })
        .type(this.type)
        .maxLength(CommonConstants.LOGIN_INPUT_MAX_LEN)
        .showPasswordIcon(false)
        .backgroundColor(Color.Transparent)
        .onChange((value) => {
          this.$text(value)
        })
    }
    .backgroundColor(CommonConstants.LIGHT_GRAY)
    .height(CommonConstants.INPUT_HEIGHT)
    .borderRadius('50%')
    .padding({ left: CommonConstants.SPACE_SIZE })
  }
}
