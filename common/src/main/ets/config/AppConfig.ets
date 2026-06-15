/**
 * 应用级全局配置
 *
 * 这里集中存放所有"运行期不可变、上线前才修改"的参数。
 * 主要服务于网络层（baseURL / 超时）以及调试相关开关。
 *
 * 工程演进：
 *   - 当前阶段：单一开发环境，baseURL 直接写死成本地 Spring Boot 后端地址
 *   - 未来阶段：可以按 buildMode（debug/release）区分多套配置（开发/测试/生产）
 */
export class AppConfig {
  // ==================== 网络配置 ====================

  /**
   * 后端服务的 baseURL
   *
   * 教学约定：智题通配套的 Java Spring Boot 后端默认监听本机 3000 端口。
   * 真机连接电脑时，把 'localhost' 改为电脑的内网 IP（如 '192.168.1.100'），
   * 否则真机访问不到电脑上的 localhost。
   *
   * 当前配置：开发机内网 IP（WLAN）—— 2026-06-15 更新为 10.231.65.165
   * （DHCP 重新分配后需手动同步；建议后续接入 mDNS 自动发现避免硬编码）
   */
  static readonly BASE_URL: string = 'http://10.231.65.165:3000'

  /** 连接超时（毫秒）：建立 TCP 连接的最大等待时间 */
  static readonly CONNECT_TIMEOUT: number = 10000

  /** 读取超时（毫秒）：连接建立后等待服务端返回数据的最大时间 */
  static readonly READ_TIMEOUT: number = 10000

  // ==================== 调试开关 ====================

  /**
   * 是否启用网络请求日志打印
   *
   * true  → HttpClient 会注册 LoggingInterceptor，DevEco HiLog 面板会打印每个请求/响应
   * false → 不注册日志拦截器，生产环境推荐关闭以减少性能开销
   */
  static readonly ENABLE_HTTP_LOG: boolean = true
}
