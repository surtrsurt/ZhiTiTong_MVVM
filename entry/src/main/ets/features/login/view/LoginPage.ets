/**
 * 登录注册页面（View层）
 * 包含登录和注册两个Tab，只实现登录的VM层业务逻辑
 */
import CommonConstants from '../../../common/constants/CommonConstants'
import { RouteConstants } from '../../../common/constants/RouteConstants'
import { CustomInputComp } from '../../../common/components/CustomInputComp'
import { showToast } from '../../../common/utils/Toast'
import { LoginViewModel } from '../viewModel/LoginViewModel'

@ComponentV2
export struct LoginPage {
  // 消费根导航栈
  @Consumer('pageStack') pageStack: NavPathStack = new NavPathStack()

  // 持有ViewModel实例
  @Local viewModel: LoginViewModel = new LoginViewModel()

  build() {
    NavDestination() {
      Column() {
        // Logo区域
        Image($r('app.media.logo'))
          .width(CommonConstants.LOGO_WIDTH)
          .aspectRatio(1)

        Text($r('app.string.Welcome'))
          .fontSize(CommonConstants.TITLE_SIZE)
          .fontWeight(FontWeight.Bold)
          .margin({
            top: CommonConstants.LOGO_TITLE_TOP_MARGIN,
            bottom: CommonConstants.LOGO_TITLE_BOTTOM_MARGIN
          })

        // Loading区域
        if (this.viewModel.loading) {
          LoadingProgress()
            .width(CommonConstants.LOGIN_LOADING_SIZE)
            .color(Color.Gray)
            .enableLoading(this.viewModel.loading)
        } else {
          Blank()
            .width(CommonConstants.LOGIN_LOADING_SIZE)
            .height(CommonConstants.LOGIN_LOADING_SIZE)
        }

        // 登录/注册表单区域
        Column({ space: CommonConstants.ITEM_SPACE }) {
          Tabs() {
            // 登录Tab
            TabContent() {
              Column({ space: CommonConstants.ITEM_SPACE }) {
                CustomInputComp({
                  icon: $r('app.media.account_icon'),
                  placeholder: $r('app.string.placeholder_phone'),
                  type: InputType.Normal,
                  text: this.viewModel.username,
                  $text: (v) => this.viewModel.username = v
                })

                CustomInputComp({
                  icon: $r('app.media.lock_icon'),
                  placeholder: $r('app.string.placeholder_password'),
                  type: InputType.Password,
                  text: this.viewModel.password,
                  $text: (v) => this.viewModel.password = v
                })
              }
              .height(CommonConstants.FULL_PARENT)
            }
            .tabBar({ text: $r('app.string.Login') })

            // 注册Tab（静态页面，不实现注册业务逻辑）
            TabContent() {
              Column({ space: CommonConstants.ITEM_SPACE }) {
                CustomInputComp({
                  icon: $r('app.media.account_icon'),
                  placeholder: $r('app.string.placeholder_phone'),
                  type: InputType.Normal,
                  text: this.viewModel.username,
                  $text: (v) => this.viewModel.username = v
                })

                CustomInputComp({
                  icon: $r('app.media.lock_icon'),
                  placeholder: $r('app.string.placeholder_password'),
                  type: InputType.Password,
                  text: this.viewModel.password,
                  $text: (v) => this.viewModel.password = v
                })

                CustomInputComp({
                  icon: $r('app.media.lock_icon'),
                  placeholder: $r('app.string.placeholder_password_confirm'),
                  type: InputType.Password,
                  text: this.viewModel.confirmPwd,
                  $text: (v) => this.viewModel.confirmPwd = v
                })
              }
              .height(CommonConstants.FULL_PARENT)
            }
            .tabBar({ text: $r('app.string.Reg') })
          }
          .height(CommonConstants.LOGIN_TAB_HEIGHT)
          .onChange((value) => {
            this.viewModel.isReg = value === 1
          })

          // 登录/注册按钮
          Button(this.viewModel.isReg ? $r('app.string.Reg') : $r('app.string.Login'))
            .fontSize(CommonConstants.BUTTON_FONT_SIZE)
            .width(CommonConstants.FULL_PARENT)
            .height(CommonConstants.BUTTON_HEIGHT)
            .margin({ top: CommonConstants.ITEM_SPACE })
            .linearGradient({
              direction: GradientDirection.Right,
              colors: [
                ['#70b8f8', 0.4],
                ['#416ff5', 1]
              ]
            })
            .onClick(async () => {
              const wasReg = this.viewModel.isReg
              const res = await this.viewModel.submit()

              if (!res.ok) {
                showToast(
                  res.errorMessage ?? this.viewModel.errorMessage ?? $r('app.string.login_fail'),
                  this.getUIContext()
                )
                return
              }

              if (wasReg) {
                showToast($r('app.string.register_success'), this.getUIContext())
              }

              showToast($r('app.string.login_success'), this.getUIContext(), 1000)

              setTimeout(() => {
                this.pageStack.replacePathByName(RouteConstants.MAIN, {}, false)
              }, 600)
            })
        }
        .width(CommonConstants.FULL_PARENT)
      }
      .width(CommonConstants.FULL_PARENT)
      .height(CommonConstants.FULL_PARENT)
      .backgroundImage($r('app.media.login_bg'))
      .backgroundImageSize(ImageSize.FILL)
      .padding(CommonConstants.LOGIN_PAGE_PADDING)
      .justifyContent(FlexAlign.Center)
    }
    .hideTitleBar(true)
  }
}
