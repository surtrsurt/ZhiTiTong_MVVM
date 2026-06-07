-- 创建数据库
CREATE DATABASE IF NOT EXISTS exam_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE exam_db;

-- 用户表
CREATE TABLE IF NOT EXISTS users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    avatar VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 科目表
CREATE TABLE IF NOT EXISTS subjects (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL
);

-- 试卷表
CREATE TABLE IF NOT EXISTS exams (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    subject_id BIGINT NOT NULL,
    title VARCHAR(200) NOT NULL,
    FOREIGN KEY (subject_id) REFERENCES subjects(id)
);

-- 题目表
CREATE TABLE IF NOT EXISTS questions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    exam_id BIGINT NOT NULL,
    type VARCHAR(20) NOT NULL COMMENT '题目类型：single-choice单选题, true-false判断题',
    question TEXT NOT NULL,
    options TEXT COMMENT '选项JSON字符串',
    correct_answer VARCHAR(100) NOT NULL,
    analysis TEXT COMMENT '题目解析',
    FOREIGN KEY (exam_id) REFERENCES exams(id)
);

-- 用户答案表
CREATE TABLE IF NOT EXISTS user_answers (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    question_id BIGINT NOT NULL,
    user_answer VARCHAR(100) NOT NULL,
    is_correct TINYINT DEFAULT 0 COMMENT '是否正确：0错误，1正确',
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (question_id) REFERENCES questions(id)
);

-- 用户考试记录表
CREATE TABLE IF NOT EXISTS user_exams (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    exam_id BIGINT NOT NULL,
    score INT NOT NULL COMMENT '考试分数',
    total_count INT DEFAULT 0 COMMENT '总题数',
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (exam_id) REFERENCES exams(id)
);

-- 插入示例数据

-- 插入科目数据
INSERT INTO subjects (name) VALUES 
('计算机基础'),
('数据库原理'),
('Java编程'),
('前端开发'),
('网络技术');

-- 插入试卷数据
INSERT INTO exams (subject_id, title) VALUES 
(1, '计算机基础知识测试'),
(1, '操作系统基础'),
(2, 'MySQL数据库基础'),
(2, 'SQL语句练习'),
(3, 'Java基础语法'),
(3, 'Java面向对象编程'),
(4, 'HTML/CSS基础'),
(4, 'JavaScript基础'),
(5, '网络协议基础'),
(5, 'TCP/IP协议');

-- 插入题目数据（计算机基础知识测试）
INSERT INTO questions (exam_id, type, question, options, correct_answer, analysis) VALUES 
(1, 'single-choice', '计算机的核心部件是什么？', '["CPU", "内存", "硬盘", "显卡"]', 'CPU', 'CPU是计算机的中央处理器，是计算机的核心部件。'),
(1, 'single-choice', '下列哪个不是操作系统？', '["Windows", "Linux", "Office", "macOS"]', 'Office', 'Office是办公软件，不是操作系统。'),
(1, 'true-false', '计算机只能处理数字信息。', '["true", "false"]', 'false', '计算机可以处理数字、文字、图像、声音等多种信息。'),
(1, 'single-choice', '1GB等于多少MB？', '["1000", "1024", "512", "2048"]', '1024', '1GB = 1024MB，这是计算机中的二进制换算。'),
(1, 'true-false', 'RAM是易失性存储器。', '["true", "false"]', 'true', 'RAM（随机存取存储器）是易失性存储器，断电后数据会丢失。');

-- 插入题目数据（MySQL数据库基础）
INSERT INTO questions (exam_id, type, question, options, correct_answer, analysis) VALUES 
(3, 'single-choice', '用于创建数据库的SQL语句是？', '["CREATE DATABASE", "MAKE DATABASE", "NEW DATABASE", "BUILD DATABASE"]', 'CREATE DATABASE', 'CREATE DATABASE是标准的SQL语句，用于创建新数据库。'),
(3, 'single-choice', '用于查询数据的SQL语句是？', '["SELECT", "QUERY", "FIND", "GET"]', 'SELECT', 'SELECT语句是SQL中用于查询数据的基本语句。'),
(3, 'true-false', 'MySQL是关系型数据库管理系统。', '["true", "false"]', 'true', 'MySQL是一个开源的关系型数据库管理系统。'),
(3, 'single-choice', '主键的作用是什么？', '["加快查询速度", "唯一标识记录", "节省存储空间", "美化表结构"]', '唯一标识记录', '主键用于唯一标识表中的每一行记录。'),
(3, 'true-false', '一个表可以有多个主键。', '["true", "false"]', 'false', '一个表只能有一个主键，但主键可以由多个字段组成（复合主键）。');

-- 插入题目数据（Java基础语法）
INSERT INTO questions (exam_id, type, question, options, correct_answer, analysis) VALUES 
(5, 'single-choice', 'Java程序的入口方法是？', '["main", "start", "run", "begin"]', 'main', 'public static void main(String[] args)是Java程序的标准入口方法。'),
(5, 'single-choice', 'Java中用于声明整数变量的关键字是？', '["int", "integer", "number", "num"]', 'int', 'int是Java中声明整数类型变量的关键字。'),
(5, 'true-false', 'Java是面向对象的编程语言。', '["true", "false"]', 'true', 'Java是一种面向对象的编程语言，支持封装、继承、多态等特性。'),
(5, 'single-choice', 'Java中字符串类型是？', '["String", "string", "text", "char"]', 'String', 'String是Java中表示字符串的类型，注意首字母大写。'),
(5, 'true-false', 'Java程序需要编译后才能运行。', '["true", "false"]', 'true', 'Java程序需要先编译成字节码，然后在JVM上运行。');

-- 插入题目数据（操作系统基础）
INSERT INTO questions (exam_id, type, question, options, correct_answer, analysis) VALUES
(2, 'single-choice', '操作系统的核心功能是什么？', '["管理硬件资源", "播放视频", "上网冲浪", "编辑文档"]', '管理硬件资源', '操作系统负责管理计算机的硬件和软件资源。'),
(2, 'single-choice', 'Windows是哪种类型的操作系统？', '["图形界面", "纯命令行", "批处理", "实时系统"]', '图形界面', 'Windows是一个图形界面操作系统。'),
(2, 'true-false', 'Linux是一种开源操作系统。', '["true", "false"]', 'true', 'Linux是开源的操作系统，其源代码可以自由使用和修改。'),
(2, 'single-choice', '进程和程序的区别是什么？', '["进程是运行中的程序", "程序是运行中的进程", "两者没有区别", "进程是静态的"]', '进程是运行中的程序', '进程是程序在内存中执行的具体实例。'),
(2, 'true-false', '操作系统只能运行一个程序。', '["true", "false"]', 'false', '现代操作系统可以同时运行多个程序。');

-- 插入题目数据（SQL语句练习）
INSERT INTO questions (exam_id, type, question, options, correct_answer, analysis) VALUES
(4, 'single-choice', '用于删除表的SQL语句是？', '["DROP TABLE", "DELETE TABLE", "REMOVE TABLE", "ERASE TABLE"]', 'DROP TABLE', 'DROP TABLE用于删除表结构及其数据。'),
(4, 'single-choice', 'INSERT语句用于？', '["插入数据", "删除数据", "修改数据", "查询数据"]', '插入数据', 'INSERT语句用于向表中插入新数据。'),
(4, 'true-false', 'UPDATE语句可以修改表中已存在的数据。', '["true", "false"]', 'true', 'UPDATE语句用于修改表中已存在的记录。'),
(4, 'single-choice', '用于删除数据的SQL语句是？', '["DELETE", "DROP", "REMOVE", "ERASE"]', 'DELETE', 'DELETE语句用于删除表中的数据。'),
(4, 'true-false', 'SQL只能操作数据库不能创建数据库。', '["true", "false"]', 'false', 'SQL可以创建、修改、删除数据库和表。');

-- 插入题目数据（Java面向对象编程）
INSERT INTO questions (exam_id, type, question, options, correct_answer, analysis) VALUES
(6, 'single-choice', 'Java中类的继承关键字是？', '["extends", "implements", "inherits", "parent"]', 'extends', '使用extends关键字实现类的继承。'),
(6, 'single-choice', '什么是多态？', '["同一方法不同表现", "多个方法", "单一方法", "没有方法"]', '同一方法不同表现', '多态指同一操作作用于不同对象产生不同结果。'),
(6, 'true-false', '抽象类可以有具体实现的方法。', '["true", "false"]', 'true', '抽象类可以包含抽象方法和具体方法。'),
(6, 'single-choice', '接口和抽象类的区别是？', '["接口全部抽象方法", "抽象类全部抽象方法", "没有区别", "接口可以有构造方法"]', '接口全部抽象方法', '接口中的方法全部是抽象的（Java 8之前）。'),
(6, 'true-false', '封装是面向对象的基本特征之一。', '["true", "false"]', 'true', '面向对象三大特征：封装、继承、多态。');

-- 插入题目数据（HTML/CSS基础）
INSERT INTO questions (exam_id, type, question, options, correct_answer, analysis) VALUES
(7, 'single-choice', 'HTML的全称是？', '["超文本标记语言", "高级文本语言", "超文本管理语言", "高级标记语言"]', '超文本标记语言', 'HTML是HyperText Markup Language的缩写。'),
(7, 'single-choice', 'CSS用于？', '["控制样式", "控制行为", "控制结构", "控制内容"]', '控制样式', 'CSS用于控制网页的外观和样式。'),
(7, 'true-false', 'CSS可以内联在HTML中使用。', '["true", "false"]', 'true', 'CSS可以通过style属性内联到HTML元素中。'),
(7, 'single-choice', 'div是什么标签？', '["块级容器", "行内元素", "文本元素", "表单元素"]', '块级容器', 'div是块级元素，用于作为容器布局。'),
(7, 'true-false', '一个HTML文档只能有一个head标签。', '["true", "false"]', 'true', 'HTML文档中有且只有一个head部分。');

-- 插入题目数据（JavaScript基础）
INSERT INTO questions (exam_id, type, question, options, correct_answer, analysis) VALUES
(8, 'single-choice', 'JavaScript是什么语言？', '["脚本语言", "编译语言", "机器语言", "汇编语言"]', '脚本语言', 'JavaScript是一种脚本语言，用于网页交互。'),
(8, 'single-choice', 'let和var的区别是？', '["块级作用域vs函数作用域", "没有区别", "var更现代", "let不能声明变量"]', '块级作用域vs函数作用域', 'let是块级作用域，var是函数作用域。'),
(8, 'true-false', 'JavaScript可以操作DOM。', '["true", "false"]', 'true', 'JavaScript可以通过DOM API操作网页结构。'),
(8, 'single-choice', '函数声明和函数表达式的区别是？', '["函数声明提升vs不提升", "没有区别", "函数表达式更高效", "函数声明不能传参"]', '函数声明提升vs不提升', '函数声明会被提升，函数表达式不会。'),
(8, 'true-false', '===和==都可以进行类型转换。', '["true", "false"]', 'false', '===是严格相等，不进行类型转换；==会进行类型转换。');

-- 插入题目数据（网络协议基础）
INSERT INTO questions (exam_id, type, question, options, correct_answer, analysis) VALUES
(9, 'single-choice', 'TCP协议位于网络模型哪一层？', '["传输层", "网络层", "应用层", "数据链路层"]', '传输层', 'TCP是传输层协议。'),
(9, 'single-choice', 'HTTP协议默认端口是？', '["80", "21", "443", "3306"]', '80', 'HTTP协议默认使用80端口。'),
(9, 'true-false', 'TCP是面向连接的协议。', '["true", "false"]', 'true', 'TCP通过三次握手建立可靠连接。'),
(9, 'single-choice', 'UDP的特点是？', '["无连接", "可靠传输", "面向连接", "拥塞控制"]', '无连接', 'UDP是无连接、不可靠的传输协议。'),
(9, 'true-false', 'HTTP是无状态协议。', '["true", "false"]', 'true', 'HTTP本身不保留请求之间的状态信息。');

-- 插入题目数据（TCP/IP协议）
INSERT INTO questions (exam_id, type, question, options, correct_answer, analysis) VALUES
(10, 'single-choice', 'TCP三次握手的作用是？', '["建立连接", "关闭连接", "传输数据", "错误检查"]', '建立连接', '三次握手用于建立可靠的TCP连接。'),
(10, 'single-choice', 'IP地址属于哪一层？', '["网络层", "传输层", "应用层", "数据链路层"]', '网络层', 'IP协议工作在网络层。'),
(10, 'true-false', 'TCP四次挥手用于关闭连接。', '["true", "false"]', 'true', '四次挥手用于可靠地关闭TCP连接。'),
(10, 'single-choice', 'DHCP协议的功能是？', '["分配IP地址", "域名解析", "邮件传输", "文件传输"]', '分配IP地址', 'DHCP动态分配IP地址给主机。'),
(10, 'true-false', 'DNS只能解析域名不能解析IP。', '["true", "false"]', 'false', 'DNS既可以域名转IP，也可以IP反查域名。');

-- 创建索引以提高查询性能
CREATE INDEX idx_user_answers_user_question ON user_answers(user_id, question_id);
CREATE INDEX idx_user_exams_user_exam ON user_exams(user_id, exam_id);
CREATE INDEX idx_questions_exam ON questions(exam_id);
CREATE INDEX idx_exams_subject ON exams(subject_id);
