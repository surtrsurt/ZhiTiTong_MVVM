/**
 * 4×4 服务卡片：推荐试卷列表
 *
 * 数据流：EntryFormAbility 通过 formProvider.updateForm 把 examList 推送到 Form Kit 共享存储，
 *       本卡片用 LocalStorage.getShared() 拿到共享实例，@LocalStorageProp 单向绑定 examList
 *
 * 8.3.6 一多改造：订阅宿主窗口断点，按断点切 3 套内容密度
 *   - sm 档（手机桌面，卡片实际 ≈ 250dp）调 compactLayout：高密度（14vp 字号 + 32vp 图标 + 56vp 行高，挤 4~5 条）
 *   - lg 档（平板桌面，卡片实际 ≈ 400dp）调 standardLayout：中密度（16vp 字号 + 40vp 图标 + 72vp 行高，挤 3~4 条）
 *   - xl 档（大屏 2in1 桌面，卡片实际 ≈ 500dp）调 comfortableLayout：低密度（18vp 字号 + 48vp 图标 + 88vp 行高，撑开 2~3 条）
 *
 * 关键约束（V1 vs V2 不兼容）：
 *   - Form Kit 强制 V1 @Component + @LocalStorageProp
 *   - V2 装饰的 BreakpointState 类（@ObservedV2 + @Trace）不能作为 V1 @State 的类型
 *   - 所以本卡片用 V1 @State string 直接持有档位值，用 mediaquery.matchMediaSync 订阅断点
 *     ——不走 8.3.1 抽的 BreakpointState 工具类（V1 与 V2 装饰器不兼容，硬套会编译失败）
 */
import { mediaquery } from '@kit.ArkUI';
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

  // 8.3.6 改造：内容密度状态——'compact' / 'standard' / 'comfortable'
  // V1 @State + 简单 string 类型（不能用 V2 的 BreakpointState<T>，V1 装饰器与 V2 类不兼容）
  @State layoutMode: string = 'standard'

  // 媒体查询监听器（V1 模式：3 个 MediaQueryListener + 各自 on('change')）
  private smListener: mediaquery.MediaQueryListener | null = null
  private lgListener: mediaquery.MediaQueryListener | null = null
  private xlListener: mediaquery.MediaQueryListener | null = null

  // 卡片标题
  readonly TITLE: string = '推荐试卷'

  aboutToAppear(): void {
    // 8.3.6 改造：V1 订阅断点（与 HAP 页面走 BreakpointState 不同，本卡片直接用 mediaquery）
    this.smListener = mediaquery.matchMediaSync('(320vp<=width<600vp)');
    this.lgListener = mediaquery.matchMediaSync('(840vp<=width<1500vp)');
    this.xlListener = mediaquery.matchMediaSync('(1500vp<=width)');

    this.smListener.on('change', (result: mediaquery.MediaQueryResult) => {
      if (result.matches) {
        this.layoutMode = 'compact';
      }
    });
    this.lgListener.on('change', (result: mediaquery.MediaQueryResult) => {
      if (result.matches) {
        this.layoutMode = 'standard';
      }
    });
    this.xlListener.on('change', (result: mediaquery.MediaQueryResult) => {
      if (result.matches) {
        this.layoutMode = 'comfortable';
      }
    });

    // 启动时立即判断一次当前断点
    if (this.xlListener.matches) {
      this.layoutMode = 'comfortable';
    } else if (this.lgListener.matches) {
      this.layoutMode = 'standard';
    } else if (this.smListener.matches) {
      this.layoutMode = 'compact';
    }
  }

  aboutToDisappear(): void {
    // 8.3.6 改造：V1 解订阅——逐个 off('change') 并清空引用
    this.smListener?.off('change');
    this.lgListener?.off('change');
    this.xlListener?.off('change');
    this.smListener = null;
    this.lgListener = null;
    this.xlListener = null;
  }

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
      // 顶部标题（字号 / 边距按断点切）
      Row() {
        Text(this.TITLE)
          .fontSize(this.titleFontSize())
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .width('100%')
          .textAlign(TextAlign.Center)
          .margin({
            top: this.titleTopMargin(),
            bottom: this.titleBottomMargin()
          });
      }

      // 8.3.6 关键改动：按断点分发，sm 进 compactLayout，lg 进 standardLayout，xl 进 comfortableLayout
      if (this.layoutMode === 'compact') {
        this.compactLayout();
      } else if (this.layoutMode === 'comfortable') {
        this.comfortableLayout();
      } else {
        this.standardLayout();
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#ECF3FD')
    .padding(this.layoutMode === 'compact' ? 8 : 12)
    .onClick(() => this.onCardBackgroundClick());
  }

  // 8.3.6 新增：sm 档手机桌面紧凑布局——小图标/小字号/高行高（让 4×4 塞满 4~5 条）
  @Builder
  compactLayout() {
    Column() {
      List() {
        ForEach(this.examList, (exam: ExamItem) => {
          ListItem() {
            this.ExamItemRow(exam, 32, 56, this.titleFontSize())
          }
        });
      }
      .width('100%')
      .layoutWeight(1)
      .backgroundColor(Color.White)
      .borderRadius({ topLeft: 24, topRight: 24 })
      .padding({ top: 4, bottom: 4 });

      Row() {
        Button('刷新')
          .fontSize(11)
          .height(24)
          .width('45%')
          .backgroundColor('#007DFF')
          .borderRadius(12)
          .onClick(() => this.sendMessage('refresh'));
      }
      .width('100%')
      .padding({ top: 4, bottom: 6 })
      .justifyContent(FlexAlign.Center);
    }
    .width('100%')
    .layoutWeight(1);
  }

  // 8.3.6 改造：lg 档平板桌面标准布局（4×4 ≈ 400dp）
  // 8.3.6 微调：18vp → 22vp，让平板桌面视觉更舒展
  @Builder
  standardLayout() {
    Column() {
      List() {
        ForEach(this.examList, (exam: ExamItem) => {
          ListItem() {
            this.ExamItemRow(exam, 48, 84, this.titleFontSize())
          }
        });
      }
      .width('100%')
      .layoutWeight(1)
      .backgroundColor(Color.White)
      .borderRadius({ topLeft: 28, topRight: 28 })
      .padding({ top: 10, bottom: 10 });

      Row() {
        Button('刷新')
          .fontSize(14)
          .height(32)
          .width('45%')
          .backgroundColor('#007DFF')
          .borderRadius(16)
          .onClick(() => this.sendMessage('refresh'));
      }
      .width('100%')
      .padding({ top: 10, bottom: 14 })
      .justifyContent(FlexAlign.Center);
    }
    .width('100%')
    .layoutWeight(1);
  }

  // 8.3.6 改造：xl 档大屏 2in1 桌面舒展布局（4×4 ≈ 500dp）
  // 8.3.6 微调：22vp → 28vp，让 2in1 桌面更"顶得起来"
  @Builder
  comfortableLayout() {
    Column() {
      List() {
        ForEach(this.examList, (exam: ExamItem) => {
          ListItem() {
            this.ExamItemRow(exam, 60, 104, this.titleFontSize())
          }
        });
      }
      .width('100%')
      .layoutWeight(1)
      .backgroundColor(Color.White)
      .borderRadius({ topLeft: 32, topRight: 32 })
      .padding({ top: 16, bottom: 16 });

      Row() {
        Button('刷新')
          .fontSize(16)
          .height(36)
          .width('45%')
          .backgroundColor('#007DFF')
          .borderRadius(18)
          .onClick(() => this.sendMessage('refresh'));
      }
      .width('100%')
      .padding({ top: 16, bottom: 20 })
      .justifyContent(FlexAlign.Center);
    }
    .width('100%')
    .layoutWeight(1);
  }

  // 8.3.6 改造：单个试卷条目构建器增加 3 个参数（图标尺寸 / 行高 / 字号）
  @Builder
  ExamItemRow(exam: ExamItem, iconSize: number, rowHeight: number, fontSize: number) {
    Row() {
      // 左侧图标（有无题目决定图标）
      Image(exam.totalQuestions > 0 ? $r('app.media.unlock') : $r('app.media.lock'))
        .width(iconSize)
        .height(iconSize)
        .objectFit(ImageFit.Contain);

      // 中间：试卷标题
      Text(exam.title)
        .fontSize(fontSize)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .layoutWeight(1)
        .margin({ left: 12, right: 12 });

      // 右侧状态图标
      Image(exam.answeredQuestions > 0 ? $r('app.media.havaStudy') : $r('app.media.unStudy'))
        .width(iconSize)
        .height(iconSize)
        .objectFit(ImageFit.Contain);
    }
    .width('100%')
    .height(rowHeight)
    .padding({ left: 16, right: 16 })
    .onClick(() => {
      // 卡片内 mediaquery 测的是 widget 自己的渲染尺寸（4×4 固定 ≈250~400dp），
      // 在 2in1 大屏桌面会落在 sm 区间、用它反推"是否手机"会误判——所以不在卡片内分流，
      // 一律发 targetPage='Main' + examId + subjectId，由 EntryAbility + BreakpointSystem
      // 在真实窗口上判定后再走小屏 EXAM_DETAIL 或大屏刷题 Tab
      postCardAction(this, {
        action: 'router',
        abilityName: 'EntryAbility',
        params: {
          targetPage: 'Main',
          examId: exam.id,
          subjectId: exam.subjectId
        }
      });
    });
  }

  // 8.3.6 改造：标题字号随密度档位切
  // 8.3.6 微调：lg 24 / xl 30——平板/2in1 桌面比手机字号大一倍以上
  private titleFontSize(): number {
    if (this.layoutMode === 'compact') {
      return 16;
    } else if (this.layoutMode === 'comfortable') {
      return 30; // 2in1 桌面（卡片实际 ≈ 500dp）
    }
    return 24; // 平板桌面（卡片实际 ≈ 400dp）
  }

  private titleTopMargin(): number {
    return this.layoutMode === 'compact' ? 8 : 12;
  }

  private titleBottomMargin(): number {
    return this.layoutMode === 'compact' ? 4 : 8;
  }
}
