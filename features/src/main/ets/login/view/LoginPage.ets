/**
 * 登录注册页面（View层）
 * 包含登录和注册两个Tab，只实现登录的VM层业务逻辑
 *
 * 8.3.2 一多适配：GridRow + 居中容器，按断点选 gutter（sm 0 / lg 16 / xl 32）
 */
import { CommonConstants } from '@zhititong/common'
import { RouteConstants } from '@zhititong/common'
import { CustomInputComp } from '@zhititong/common'
import { showToast } from '@zhititong/common'
import { BreakpointSystem } from '@zhititong/common'
import { BreakpointState } from '@zhititong/common'
import { LoginViewModel } from '../viewModel/LoginViewModel'

@Entry
@ComponentV2
export struct LoginPage {
  // 消费根导航栈
  @Consumer('pageStack') pageStack: NavPathStack = new NavPathStack()

  // 持有ViewModel实例
  @Local viewModel: LoginViewModel = new LoginViewModel()

  // 8.3.2 一多改造：GridRow gutter 业务值——'g0' / 'g16' / 'g32'
  // 用具体 gutter 值作为业务值，让 build() 内的 if/else 直接映射到 gutter 数字
  @Local layoutMode: BreakpointState<string> = BreakpointState.of({
    sm: 'g0',
    lg: 'g16',
    xl: 'g32'
  })

  aboutToAppear(): void {
    // 订阅断点
    BreakpointSystem.getInstance().attach(this.layoutMode)
  }

  aboutToDisappear(): void {
    // 取消订阅
    BreakpointSystem.getInstance().detach(this.layoutMode)
  }

  // 登录表单内容（Logo + Welcome + Tabs + 表单 + 按钮）抽到 @Builder
  // 让 3 套 GridRow 都复用同一份内容
  @Builder
  private loginForm() {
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
    .padding(CommonConstants.LOGIN_PAGE_PADDING)
  }

  build() {
    NavDestination() {
      // GridRow 按断点声明"这一行最多有多少列"
      // sm 档手机 4 列、md 档折叠屏 8 列、lg 档平板 12 列、xl 档 2in1 12 列
      // GridCol span/offset：sm 4/0（满宽）、md 6/1（8 栅格里居中 6 列）、
      //                      lg 8/2（12 栅格里居中 8 列）、xl 10/1（12 栅格里居中 10 列）
      // 参考教材《一多参考 1.md》"登录页面实现一多"小节：手机 4/0、折叠屏 6/1、平板 8/2
      // 8.3.2 一多改造：精确按 4 档断点切 gutter（0/16/32，xl 复用 32）
      if (this.layoutMode.value === 'g0') {
        // sm 档手机：gutter 0
        GridRow({
          columns: { sm: 4, md: 8, lg: 12, xl: 12 },
          gutter: 0
        }) {
          GridCol({
            span: { sm: 4, md: 6, lg: 8, xl: 10 },
            offset: { sm: 0, md: 1, lg: 2, xl: 1 }
          }) {
            this.loginForm()
          }
        }
        .width(CommonConstants.FULL_PARENT)
        .height(CommonConstants.FULL_PARENT)
        .backgroundImage($r('app.media.login_bg'))
        .backgroundImageSize(ImageSize.FILL)
        .padding({ top: 48, bottom: 48 })
      } else if (this.layoutMode.value === 'g16') {
        // lg 档平板：gutter 16
        GridRow({
          columns: { sm: 4, md: 8, lg: 12, xl: 12 },
          gutter: 16
        }) {
          GridCol({
            span: { sm: 4, md: 6, lg: 8, xl: 10 },
            offset: { sm: 0, md: 1, lg: 2, xl: 1 }
          }) {
            this.loginForm()
          }
        }
        .width(CommonConstants.FULL_PARENT)
        .height(CommonConstants.FULL_PARENT)
        .backgroundImage($r('app.media.login_bg'))
        .backgroundImageSize(ImageSize.FILL)
        .padding({ top: 48, bottom: 48 })
      } else {
        // xl 档 2in1：gutter 32
        GridRow({
          columns: { sm: 4, md: 8, lg: 12, xl: 12 },
          gutter: 32
        }) {
          GridCol({
            span: { sm: 4, md: 6, lg: 8, xl: 10 },
            offset: { sm: 0, md: 1, lg: 2, xl: 1 }
          }) {
            this.loginForm()
          }
        }
        .width(CommonConstants.FULL_PARENT)
        .height(CommonConstants.FULL_PARENT)
        .backgroundImage($r('app.media.login_bg'))
        .backgroundImageSize(ImageSize.FILL)
        .padding({ top: 48, bottom: 48 })
      }
    }
    .hideTitleBar(true)
  }
}
