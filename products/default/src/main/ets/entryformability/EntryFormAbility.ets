import { Want, Configuration, Context } from '@kit.AbilityKit';
import { formBindingData, FormExtensionAbility, formInfo, formProvider } from '@kit.FormKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { httpClient, setTokenProvider } from '@zhititong/common';
import { ExamItem } from '@zhititong/common';
import { preferences } from '@kit.ArkData';

const TAG: string = 'EntryFormAbility';
const DOMAIN: number = 0xFF00;

// 卡片进程直接用 ArkData API 读取主应用持久化的 Token（绕过 PreferencesUtil 类型限制）
// 注意：主应用 SessionManager 把 token 存在 'user_session' 文件中，key 为 'token'
function getTokenFromDisk(context: Context): string {
  try {
    const prefs: preferences.Preferences = preferences.getPreferencesSync(context, { name: 'user_session' });
    return prefs.getSync('token', '') as string;
  } catch (e) {
    return '';
  }
}

export default class EntryFormAbility extends FormExtensionAbility {
  // 1. 使用方创建卡片时触发 — 初始化并拉取真实数据
  onAddForm(want: Want): formBindingData.FormBindingData {
    // 从磁盘读取 Token 并注入到 httpClient 的 TokenProvider
    // 这样后续 httpClient 请求会自动带上 Bearer Token
    const token: string = getTokenFromDisk(this.context);
    setTokenProvider(() => token);

    const formId = want.parameters?.[formInfo.FormParam.IDENTITY_KEY] as string;
    hilog.info(DOMAIN, TAG, `onAddForm, formId: ${formId}`);

    // 获取卡片尺寸，4×4 尺寸才加载试卷列表（2×2 尺寸只显示标题）
    const dimension = want.parameters?.[formInfo.FormParam.DIMENSION_KEY] as number;
    if (dimension === formInfo.FormDimension.Dimension_4_4) {
      this.fetchAndPushExamList(formId);
    }

    // 返回空的初始数据（真实数据通过 updateForm 异步推送）
    return formBindingData.createFormBindingData('');
  }

  // 异步拉取推荐试卷并推送到卡片
  private async fetchAndPushExamList(formId: string): Promise<void> {
    try {
      // 调用首页服务获取 3 张随机推荐试卷
      // httpClient 已通过 setTokenProvider 注入了 Token，每次请求自动在 header 中注入 Bearer Token
      const result = await httpClient.get('/api/subjects/randomexams', { 'limit': '3' });
      const examList: ExamItem[] = JSON.parse(result.raw);

      // 将试卷数组通过 Form Kit 机制推送到卡片
      // 卡片侧通过 LocalStorage.getShared() 的 examList 字段接收
      formProvider.updateForm(formId, formBindingData.createFormBindingData({ examList: examList }))
        .then(() => hilog.info(DOMAIN, TAG, `updateForm success, exam count: ${examList.length}`))
        .catch((err: BusinessError) => hilog.error(DOMAIN, TAG, `updateForm failed: ${err.code}`));
    } catch (err) {
      // 错误对象可能是 Java 异常，JSON.stringify 输出 {}；尝试获取 message 属性
      const errAny = err as Record<string, Object>;
      const msg = errAny['message'] ? String(errAny['message']) : String(err);
      hilog.error(DOMAIN, TAG, `fetchExamList failed: ${msg}`);
    }
  }

  // 2. 临时卡片转常态卡片时触发
  onCastToNormalForm(formId: string): void {
    hilog.info(DOMAIN, TAG, `onCastToNormalForm: ${formId}`);
  }

  // 3. 卡片内容更新时触发（定时/定点刷新）— 重新拉取数据
  onUpdateForm(formId: string): void {
    hilog.info(DOMAIN, TAG, `onUpdateForm: ${formId}`);
    this.fetchAndPushExamList(formId);
  }

  // 4. 处理卡片发送的消息事件
  onFormEvent(formId: string, message: string): void {
    hilog.info(DOMAIN, TAG, `onFormEvent: formId=${formId}, message=${message}`);
    // 收到卡片侧刷新按钮的事件后，重新拉取并推送数据
    this.fetchAndPushExamList(formId);
  }

  // 5. 卡片可见性变化时触发
  onChangeFormVisibility(newStatus: Record<string, number>): void {
    hilog.info(DOMAIN, TAG, `onChangeFormVisibility: ${JSON.stringify(newStatus)}`);
  }

  // 6. 卡片从桌面移除时触发
  onRemoveForm(formId: string): void {
    hilog.info(DOMAIN, TAG, `onRemoveForm: ${formId}`);
  }

  // 7. 查询卡片状态
  onAcquireFormState(want: Want): formInfo.FormState {
    hilog.info(DOMAIN, TAG, 'onAcquireFormState');
    return formInfo.FormState.READY;
  }

  // 8. 系统配置更新时触发（深浅色切换）
  onConfigurationUpdate(newConfig: Configuration): void {
    hilog.info(DOMAIN, TAG, `onConfigurationUpdate: ${JSON.stringify(newConfig)}`);
  }
}