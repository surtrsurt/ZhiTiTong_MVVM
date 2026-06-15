/**
 * @zhititong/features 业务功能模块统一出口
 *
 * 本模块对外暴露的所有页面、ViewModel、Service 集中在此声明，
 * 消费方统一通过 `import { X } from '@zhititong/features'` 引用。
 *
 * 4 个业务子目录：
 *   - login  登录页（V1）
 *   - home   首页 Tab（V2）
 *   - exam   刷题 Tab（V3-V8：科目/列表/详情/结果）
 *   - mine   个人中心（V9）
 */

// ===== 登录业务（V1）=====
export { LoginPage } from './src/main/ets/login/view/LoginPage';
export { LoginViewModel } from './src/main/ets/login/viewModel/LoginViewModel';
export { LoginService } from './src/main/ets/login/service/LoginService';
export { loginmodel } from './src/main/ets/login/model/LoginModel';
export { LoginResponseModel } from './src/main/ets/login/model/LoginResponseModel';

// ===== 首页业务（V2）=====
export { HomeTabContent } from './src/main/ets/home/view/HomeTabContent';
export { HomeViewModel } from './src/main/ets/home/viewModel/HomeViewModel';
export { HomeService } from './src/main/ets/home/service/HomeService';
export { ExamListItemComp } from './src/main/ets/home/view/components/ExamListItemComp';

// ===== 答题业务（V3-V8）=====
// 主页
export { ExamSubjectPage } from './src/main/ets/exam/subject/view/ExamSubjectPage';
export { SubjectListViewModel } from './src/main/ets/exam/subject/viewModel/SubjectListViewModel';
export { SubjectService } from './src/main/ets/exam/subject/service/SubjectService';
export { SubjectItemComp } from './src/main/ets/exam/subject/view/components/SubjectItemComp';
// 列表
export { ExamListPage } from './src/main/ets/exam/list/view/ExamListPage';
export { ExamListViewModel } from './src/main/ets/exam/list/viewModel/ExamListViewModel';
export { ExamListService } from './src/main/ets/exam/list/service/ExamListService';
export { ExamListItemComp as ExamListPageItemComp } from './src/main/ets/exam/list/view/components/ExamListItemComp';
// 详情
export { ExamDetailPage } from './src/main/ets/exam/detail/view/ExamDetailPage';
export { ExamDetailViewModel } from './src/main/ets/exam/detail/viewModel/ExamDetailViewModel';
export { ExamDetailService } from './src/main/ets/exam/detail/service/ExamDetailService';
export { QuestionComp } from './src/main/ets/exam/detail/view/components/QuestionComp';
// 结果
export { AnswerResultPage } from './src/main/ets/exam/result/view/AnswerResultPage';
export { AnswerResultViewModel } from './src/main/ets/exam/result/viewModel/AnswerResultViewModel';
export { AnswerResultService } from './src/main/ets/exam/result/service/AnswerResultService';

// ===== 个人中心业务（V9）=====
export { MinePage } from './src/main/ets/mine/view/MinePage';
export { UserCenterViewModel } from './src/main/ets/mine/viewModel/UserCenterViewModel';
export { UserCenterService } from './src/main/ets/mine/service/UserCenterService';
