/**
 * @zhititong/common 公共能力模块统一出口
 *
 * 本模块对外暴露的所有类、方法、常量、组件、Mock 数据均集中在此声明，
 * 消费方统一通过 `import { X } from '@zhititong/common'` 引用。
 */

// 基类
export { BaseViewModel } from './src/main/ets/base/BaseViewModel';
export { Result } from './src/main/ets/base/Result';
export { BaseService, ApiResponse } from './src/main/ets/base/BaseService';

// 全局配置
export { AppConfig } from './src/main/ets/config/AppConfig';

// 网络层
export { HttpClient } from './src/main/ets/network/HttpClient';
export { httpClient, setTokenProvider } from './src/main/ets/network/http';
export { TokenInterceptor, LoggingInterceptor, TokenProvider } from './src/main/ets/network/interceptors';
export { RequestConfig, HttpResult, Interceptor } from './src/main/ets/network/types';

// 常量
export { CommonConstants } from './src/main/ets/constants/CommonConstants';
export { RouteConstants } from './src/main/ets/constants/RouteConstants';
export { StateKeys } from './src/main/ets/constants/StateKeys';

// 状态模型
export { FontSetting, FONT_LEVELS, FontLevel } from './src/main/ets/models/FontSetting';

// 日志
export { Logger } from './src/main/ets/log/Logger';

// 工具
export { showToast } from './src/main/ets/utils/Toast';
export { ValidationResult, ValidationUtil } from './src/main/ets/utils/ValidationUtil';
export { PreferencesUtil } from './src/main/ets/utils/PreferencesUtil';
export { NavigationEvents } from './src/main/ets/utils/NavigationEvents';

// 一多基础设施（项目 8.3.1 任务新增：断点系统 + 窗口工具类）
export { BreakpointType, BreakpointConfig, BreakpointState, BreakpointSystem } from './src/main/ets/utils/BreakpointSystem';
export { WindowSize, WindowUtil } from './src/main/ets/utils/WindowUtil';

// 会话管理（项目6 任务二新增）
export { SessionManager, UserInfo } from './src/main/ets/session/SessionManager';

// Mock 数据
export { mockStore } from './src/main/ets/mock/MockStore';
export { AnswerResult } from './src/main/ets/mock/dto/AnswerResult';
export { ExamItem } from './src/main/ets/mock/dto/ExamItem';
export { QuestionItem } from './src/main/ets/mock/dto/QuestionItem';
export { SubjectItem } from './src/main/ets/mock/dto/SubjectItem';
export { UserStats } from './src/main/ets/mock/dto/UserStats';

// UI 组件
export { CustomInputComp } from './src/main/ets/components/CustomInputComp';
export { ExamTitleComp } from './src/main/ets/components/ExamTitleComp';
