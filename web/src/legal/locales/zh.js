// Simplified Chinese translation of the English policies. The English version prevails (see `notice`).
export default ({ seller, price, updated, supportEmail }) => {
  const contact = supportEmail ? `${supportEmail} 或 ` : ''
  return {
    back: '← 返回 DDalGGak',
    updated: `最后更新于：${updated}`,
    language: '语言',
    notice: '本翻译仅供参考。如果与英文版本存在差异，以英文版本为准。',
    terms: {
      title: '服务条款',
      sections: [
        ['销售方', `DDalGGak（以下简称“本应用”）由 ${seller}（以下简称“销售方”）开发并销售。`],
        ['法定销售商 (Merchant of Record)', '我们的订单处理由在线经销商 Paddle.com 进行。Paddle.com 是我们所有订单的法定销售商 (Merchant of Record)。Paddle 负责受理所有客户服务咨询并处理退货与退款。Paddle 的结账买家条款 (paddle.com/legal/checkout-buyer-terms) 同样适用于您的购买。'],
        ['产品与价格', `本应用是一款适用于 macOS 和 Windows 的软件，一次性支付 ${price}（可能适用税费）即可购买；一次购买包含两个版本。本软件非订阅制，无后续额外费用。`],
        ['许可授权', '您可以在您所使用的 Mac 和 Windows PC 设备上安装并使用本应用，可用于个人或商业用途，无使用期限限制。您不得转售、重新分发或共享本应用或其安装文件。'],
        ['系统要求', 'Mac 版本运行于 macOS 14 Sonoma 或更高版本的 Apple Silicon（M1 或更高版本）Mac 设备；Windows 版本运行于 64 位（x64）Windows 10 或 11。本应用未经 Apple 或 Microsoft 代码签名，因此首次启动需要您的授权批准。在 Mac 上，需要输入监控权限（部分系统配置下还需要辅助功能权限）方可播放声音。'],
        ['软件更新', '新版本发布时可能会向购买时使用的邮箱发送通知，但不保证提供特定功能或特定的更新周期。本应用不包含自动更新程序。'],
        ['退款政策', '购买后 14 天内，您可以因任何原因申请全额退款。详见退款政策。'],
        ['免责声明', '本应用按“现状”提供。在法律允许的最大范围内，销售方不对任何间接或附带损害承担责任，且销售方的全部赔偿责任以您支付的金额为限。本条款不限制您依法享有的法定消费者权益。'],
        ['联系方式', `请联系 ${contact}paddle.net 上的 Paddle 订单支持。`],
      ],
    },
    privacy: {
      title: '隐私政策',
      sections: [
        ['数据控制者', `本政策适用于由 ${seller} 运营的 DDalGGak 网站以及 macOS 和 Windows 应用程序。`],
        ['应用处理的信息', '为了播放声音，本应用仅在您的电脑本地使用按键按下的信号（按键键码）。本应用绝不存储或传输输入的文字、按键历史记录、剪贴板、屏幕内容或窗口标题。仅保存您所选择的轴体和音量等设置，在 Mac 上存储路径为 ~/Library/Application Support/DDalGGak，在 Windows 上为 %APPDATA%\\DDalGGak。本应用不包含任何网络通信、数据分析、广告或崩溃报告功能。'],
        ['网站', '本网站自身不设置任何 Cookie，亦不使用任何分析工具。点击购买按钮将加载 Paddle 结账组件（Paddle.js），Paddle 可能会使用 Cookie 进行支付处理和防欺诈验证。您的浏览器 localStorage 中仅保存您的语言选择。网页字体加载自 Google Fonts，在加载过程中 Google 可能会接收到您的 IP 地址等连接信息。'],
        ['支付信息', '支付由法定销售商 (Merchant of Record) Paddle 处理。Paddle 负责收集账单信息（如姓名、邮箱、支付方式和国家），并按照其隐私政策 (paddle.com/legal/privacy) 进行处理。销售方从 Paddle 接收您的邮箱和订单详情用于订单确认及客户支持，并将其保存在托管服务商 Cloudflare 的数据库中；销售方绝不会接收您的银行卡号。下载时，会通过订单 ID 向 Paddle 验证支付状态，且购买时使用的浏览器会将订单 ID 保存在 localStorage 中，以便您再次下载。'],
        ['信息使用与保留', '买家邮箱和订单详情仅用于确认订单、提供下载与更新通知、提供客户支持、处理退款以及履行法定合规义务。绝不会出售您的信息，并将在法定保留期限届满后予以删除。'],
        ['您的权利', `如需查阅、更正或删除您的数据，请联系 ${contact}paddle.net 上的 Paddle 订单支持。`],
      ],
    },
    refund: {
      title: '退款政策',
      sections: [
        ['14天无理由退款保证', '购买后 14 天内，您可以因任何原因申请全额退款。'],
        ['申请方式', `在 paddle.net 查找您的订单并申请退款，或使用收据邮件中的链接。${supportEmail ? ` 您也可以发送邮件至 ${supportEmail}。` : ''}`],
        ['退款处理', '退款由法定销售商 (Merchant of Record) Paddle 原路退回到您的原始付款方式。具体到账时间取决于您的银行或发卡机构，可能需要几天。'],
        ['14天之后', '如果在 14 天后应用在受支持的环境（运行于 Apple Silicon 的 macOS 14+，或 64 位 Windows 10/11）下无法正常工作，请发送邮件至客服支持，我们将视具体情况进行审核。'],
      ],
    },
  }
}
