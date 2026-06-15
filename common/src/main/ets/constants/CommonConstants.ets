/**
 * Common constants for all features.
 */
export class CommonConstants {
  // Tab 相关常量
  static readonly TAB_HEIGHT = 46;
  static readonly TAB_TEXT_SIZE = 18;
  static readonly ITEM_SPACE_SMALL = 5;
  static readonly FULL_PARENT = '100%';
  static readonly ITEM_SPACE = 10;
  static readonly ITEM_SPACE_LARGE = 20;

  // 登录页面常量
  static readonly LOGIN_PAGE_PADDING = 40;
  static readonly LOGIN_LOADING_SIZE = 40;
  static readonly LOGO_WIDTH = 100;
  static readonly TITLE_SIZE = 25;
  static readonly LOGO_TITLE_TOP_MARGIN = 10;
  static readonly LOGO_TITLE_BOTTOM_MARGIN = 30;
  static readonly NORMAL_TEXT_FONT_SIZE = 18;
  static readonly LOGIN_TAB_HEIGHT = 200;
  static readonly BUTTON_HEIGHT = 50;
  static readonly BUTTON_FONT_SIZE = 16;
  static readonly INPUT_HEIGHT = 40;
  static readonly SPACE_SIZE = 14;
  static readonly LOGIN_INPUT_MAX_LEN = 20;
  static readonly PREFIX_ICON_WIDTH = 15;
  static readonly LIGHT_GRAY = '#f5f5f5';

  // ============ 首页（V4）相关常量 ============
  // 首页 Swiper 轮播图高度
  // 20260614 存档项目值 330，手机端 List 模式沿用（List 自动滚动，330 + 5 条 100vp 项
  // 溢出部分滚动显示，不存在"挤扁"问题）；平板/2in1 Grid 模式由 HomeTabContent 自适配
  static readonly SWIPER_IMAGE_HEIGHT = 330;
  // 首页"随机试卷"大标题字号
  static readonly HOME_EXAM_TITLE_SIZE = 20;
  // 首页"随机试卷"大标题左边距
  static readonly HOME_EXAM_TITLE_MARGIN = 10;
  // 推荐列表整体内边距
  static readonly EXAM_LIST_PADDING = 10;

  // ============ 试卷卡片（V4/V6 复用）常量 ============
  // 单个试卷卡片高度
  static readonly EXAM_LIST_ITEM_HEIGHT = 100;
  // 单个试卷卡片内边距
  static readonly EXAM_LIST_ITEM_PADDING = 10;
  // 试卷卡片圆角
  static readonly EXAM_ITEM_BORDER_RADIUS = 8;
  // 试卷卡片图标/标题间距
  static readonly EXAM_ITEM_MARGIN = 10;
  // 试卷标题字号
  static readonly EXAM_ITEM_TITLE_FONT_SIZE = 18;
  // 试卷进度文字字号
  // 20260614 存档项目值 12，手机端 List 模式沿用（List 自适应滚动不受字号影响）；
  // 平板/2in1 Grid 模式中间列宽 ~200vp+，12vp 字号不换行
  static readonly EXAM_ITEM_PROGRESS_FONT_SIZE = 12;
  // 试卷卡片"开始做题"按钮宽度
  static readonly EXAM_ITEM_BUTTON_WIDTH = 90;
  // 试卷卡片"开始做题"按钮高度
  static readonly EXAM_ITEM_BUTTON_HEIGHT = 30;
  // 试卷卡片"开始做题"按钮字号
  static readonly EXAM_ITEM_BUTTON_FONT_SIZE = 12;

  // ============ 科目列表（V5）相关常量 ============
  // 科目列表大标题字号
  static readonly SUBJECT_TITLE_FONT_SIZE = 30;
  // 科目列表大标题上下外边距
  static readonly SUBJECT_TITLE_MARGIN = 20;
  // 网格列间距
  static readonly GRID_COLUMNS_GAP = 10;
  // 网格行间距
  static readonly GRID_ROWS_GAP = 20;
  // 网格整体左右内边距
  static readonly SUBJECT_GRID_PADDING = 20;

  // ============ 科目卡片（V5）相关常量 ============
  // 卡片圆角
  static readonly SUBJECT_ITEM_RADIUS = 10;
  // 卡片内边距
  static readonly SUBJECT_ITEM_PADDING = 8;
  // 科目图标尺寸
  static readonly SUBJECT_ITEM_ICON_SIZE = 80;
  // 科目图标 / 按钮圆角
  static readonly SUBJECT_ITEM_ICON_RADIUS = 5;
  // 科目标题字号
  static readonly SUBJECT_ITEM_TITLE_FONT_SIZE = 18;
  // 科目进度文字字号
  static readonly SUBJECT_ITEM_PROGRESS_FONT_SIZE = 12;
  // 科目卡片"开始做题"按钮宽度
  static readonly SUBJECT_ITEM_BUTTON_WIDTH = 60;
  // 科目卡片"开始做题"按钮高度
  static readonly SUBJECT_ITEM_BUTTON_HEIGHT = 30;
  // 科目卡片"开始做题"按钮字号
  static readonly SUBJECT_ITEM_BUTTON_FONT_SIZE = 10;

  // ============ 考卷列表（V6）相关常量 ============
  // 自定义标题栏高度（V6/V7/V8 共用，保持视觉一致）
  static readonly EXAM_TITLE_HEIGHT = 90;
  // 标题文字字号
  static readonly EXAM_TITLE_FONT_SIZE = 24;
  // 返回按钮图标尺寸
  static readonly EXAM_TITLE_BACK_SIZE = 32;
  // 标题栏左右内边距
  static readonly EXAM_TITLE_PADDING = 15;
  // 白色面板顶部圆角
  static readonly EXAM_LIST_PANEL_RADIUS = 20;
  // 白色面板顶部留白
  static readonly EXAM_LIST_PANEL_PADDING = 16;
  // 列表项左侧锁图标尺寸
  static readonly EXAM_LIST_ITEM_ICON_SIZE = 50;
  // 列表项标题字号
  static readonly EXAM_LIST_ITEM_TITLE_SIZE = 16;
  // 列表项右侧学习状态字号
  static readonly EXAM_LIST_STATUS_FONT_SIZE = 13;
  // 列表项左右内边距
  static readonly EXAM_LIST_ITEM_H_PADDING = 15;
  // 列表项上下内边距
  static readonly EXAM_LIST_ITEM_V_PADDING = 14;
  // 列表项底部分隔线粗细
  static readonly EXAM_LIST_DIVIDER_HEIGHT = 1;

  // ============ 答题详情页（V7）相关常量 ============
  // "剩余题数" 顶部提示条高度
  static readonly EXAM_DETAIL_SUBTITLE_HEIGHT = 48;
  // 底部上一题/下一题箭头宽度（也用于 Row 高度）
  static readonly EXAM_DETAIL_ARROW_WIDTH = 40;
  // 交卷按钮宽度
  static readonly EXAM_DETAIL_SUBMIT_WIDTH = 100;
  // 交卷按钮高度
  static readonly EXAM_DETAIL_SUBMIT_HEIGHT = 40;
  // 题型小图标（单选/判断）宽度
  static readonly QUESTION_TYPE_ICON_WIDTH = 40;
  // 题干文字字号
  static readonly QUESTION_TEXT_SIZE = 18;
  // 选项行高度
  static readonly QUESTION_OPTION_HEIGHT = 44;
  // 选项左内边距
  static readonly QUESTION_OPTION_PADDING = 12;
  // 选项圆角
  static readonly QUESTION_OPTION_RADIUS = 6;
  // 选项文字字号
  static readonly QUESTION_OPTION_TEXT_SIZE = 16;
  // 答题底部「正确答案/已选答案」字号
  static readonly QUESTION_FEEDBACK_TEXT_SIZE = 15;
  // 答题底部「解析：」字号
  static readonly QUESTION_ANALYSIS_TEXT_SIZE = 14;

  // ============ 答题结果页（V8）相关常量 ============
  // 页面整体内边距
  static readonly ANSWER_RESULT_PAGE_PADDING = 14;
  // 白色面板圆角
  static readonly ANSWER_RESULT_PANEL_RADIUS = 10;
  // 顶部"得分"面板与"答题卡"面板的高宽比（宽:高 = 1.3）
  static readonly ANSWER_RESULT_SCORE_ASPECT = 1.3;
  // 得分圆圈占所在 Column 宽度的百分比
  static readonly ANSWER_RESULT_SCORE_CIRCLE_WIDTH = '75%';
  // "本次考试最终得分"标题字号
  static readonly ANSWER_RESULT_SCORE_TITLE_SIZE = 16;
  // 大分数字号
  static readonly ANSWER_RESULT_SCORE_FONT_SIZE = 48;
  // 右侧统计区域宽度
  static readonly ANSWER_RESULT_STATS_WIDTH = '45%';
  // 右侧统计数字字号
  static readonly ANSWER_RESULT_STATS_NUMBER_SIZE = 22;
  // 竖向分隔线宽度
  static readonly ANSWER_RESULT_DIVIDER_WIDTH = 1;
  // 竖向分隔线高度（相对父 Row）
  static readonly ANSWER_RESULT_DIVIDER_HEIGHT = '80%';
  // "答题卡"标题字号
  static readonly ANSWER_CARD_FONT_SIZE = 18;
  // 答题卡顶栏（左"题目"右题型图标）高度
  static readonly ANSWER_CARD_TITLE_HEIGHT = 40;
  // 答题卡 Grid 列数
  static readonly ANSWER_CARD_GRID_COLUMNS = '1fr 1fr 1fr 1fr';
  // 答题卡单格高度
  static readonly ANSWER_CARD_ITEM_HEIGHT = 42;
  // 答题卡单格圆角
  static readonly ANSWER_CARD_ITEM_RADIUS = 6;
  // Grid 列间距
  static readonly ANSWER_CARD_GRID_COLUMNS_GAP = 10;
  // Grid 行间距
  static readonly ANSWER_CARD_GRID_ROWS_GAP = 10;
  // "重新刷题"按钮宽度
  static readonly RETRY_BUTTON_WIDTH = '60%';
  // "重新刷题"按钮高度
  static readonly RETRY_BUTTON_HEIGHT = 40;

  // ============ 个人中心（V9）相关常量 ============
  // 用户头像尺寸
  static readonly USER_ICON_WIDTH = 110;
  // 用户名字号
  static readonly USER_NAME_SIZE = 18;
  // 用户信息区顶部外边距
  static readonly USER_INFO_TOP_MARGIN = 60;
  // 统计卡片占屏宽百分比（与"登出"行共用）
  static readonly USER_CENTER_WIDTH = '85%';
  // 统计卡片高度
  static readonly ANSWER_COUNT_HEIGHT = 90;
  // 统计卡片圆角
  static readonly ANSWER_COUNT_RADIUS = 8;
  // 统计数字字号
  static readonly ANSWER_COUNT_SIZE = 22;
  // 统计标签字号（"已答题目 / 错题数量"）
  static readonly ANSWER_COUNT_LABEL_SIZE = 14;
  // 统计数字颜色（红色强调）
  static readonly ANSWER_COUNT_COLOR = '#D4574E';
  // 统计卡片距上方用户信息的外边距
  static readonly ANSWER_COUNT_TOP_MARGIN = 20;
  // 统计卡片中间的竖向分隔线宽度
  static readonly USER_DIVIDER_WIDTH = 1;
  // 统计卡片中间的竖向分隔线高度占比
  static readonly USER_DIVIDER_HEIGHT = '60%';
  // "登出"行字号
  static readonly LOGOUT_FONT_SIZE = 16;
  // "登出"行右侧 > 箭头宽度
  static readonly LOGOUT_ARROW_WIDTH = 16;
  // "登出"行距上一区域外边距
  static readonly LOGOUT_TOP_MARGIN = 40;
  // "登出"行上下内边距
  static readonly LOGOUT_V_PADDING = 14;
  // 分隔线粗细（白色细线）
  static readonly USER_BORDER_WIDTH = 0.5;
}
