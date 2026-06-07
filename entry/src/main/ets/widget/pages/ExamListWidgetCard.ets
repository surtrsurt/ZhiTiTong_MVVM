import { ExamItem } from '@zhititong/common'

// 必须使用 LocalStorage.getShared() 绑定 Form Kit 的共享存储实例
// 这样才能接收到 EntryFormAbility 通过 formProvider.updateForm 推送的数据
let storage = LocalStorage.getShared()

@Entry(storage)
@Component
struct ExamListWidgetCard {
  // 通过 @LocalStorageProp 从共享 LocalStorage 读取 examList（单向）
  // 注意：@LocalStorageProp 必须配合 @Component，不能配合 @ComponentV2
  @LocalStorageProp('examList') examList: ExamItem[] = []

  // 卡片标题
  readonly TITLE: string = '推荐试卷'

  // 发送消息事件（刷新卡片数据）
  sendMessage(msg: string): void {
    postCardAction(this, {
      action: 'message',
      params: { message: msg }
    });
  }

  // 点击空白区域（路由到首页）
  onCardBackgroundClick(): void {
    postCardAction(this, {
      action: 'router',
      abilityName: 'EntryAbility',
      params: {
        targetPage: 'Main',
        examId: -1
      }
    });
  }

  build() {
    Column() {
      // 顶部标题
      Row() {
        Text(this.TITLE)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .width('100%')
          .textAlign(TextAlign.Center)
          .margin({ top: 12, bottom: 8 });
      }

      // 试卷列表（从 LocalStorage 读取，EntryFormAbility 推送而来）
      List() {
        ForEach(this.examList, (exam: ExamItem) => {
          ListItem() {
            this.ExamItemRow(exam)
          }
        });
      }
      .width('100%')
      .layoutWeight(1)
      .backgroundColor(Color.White)
      .borderRadius({ topLeft: 24, topRight: 24 })
      .padding({ top: 8, bottom: 8 });

      // 底部操作按钮
      Row() {
        Button('刷新')
          .fontSize(12)
          .height(28)
          .width('45%')
          .backgroundColor('#007DFF')
          .borderRadius(14)
          .onClick(() => this.sendMessage('refresh'));
      }
      .width('100%')
      .padding({ top: 8, bottom: 12 })
      .justifyContent(FlexAlign.Center);
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#ECF3FD')
    .padding(12)
    .onClick(() => this.onCardBackgroundClick());
  }

  // 单个试卷条目的构建器（点击跳转到答题详情页）
  @Builder
  ExamItemRow(exam: ExamItem) {
    Row() {
      // 左侧图标（有无题目决定图标）
      Image(exam.totalQuestions > 0 ? $r('app.media.unlock') : $r('app.media.lock'))
        .width(40)
        .height(40)
        .objectFit(ImageFit.Contain);

      // 中间：试卷标题
      Text(exam.title)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .layoutWeight(1)
        .margin({ left: 12, right: 12 });

      // 右侧状态图标
      Image(exam.answeredQuestions > 0 ? $r('app.media.havaStudy') : $r('app.media.unStudy'))
        .width(36)
        .height(36)
        .objectFit(ImageFit.Contain);
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .onClick(() => {
      // 点击具体试卷，跳转到答题详情页
      postCardAction(this, {
        action: 'router',
        abilityName: 'EntryAbility',
        params: {
          targetPage: 'ExamDetail',
          examId: exam.id
        }
      });
    });
  }
}