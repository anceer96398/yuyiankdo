/*
	语音包替换器 v4 —— 在线资源窗口 · 深色暗夜 UI
	- 进入本窗口自动拉取在线语音包清单（清单地址优先取设置页自定义，留空回退默认 Gitee 直链）。
	- 清单纯文本行格式，字段用 | 分隔：名称|简介|版本|大小|下载地址；# 注释行、空行忽略。
	  注意：| 是正则元字符，解析用 寻找文本(indexOf) 字面量定位，不能用 分割文本("|")。
	- 单击列表选择条目，点「下载选中语音包」下载 zip 并解压到母目录；完成后回主页面扫描查看。
	- 下载期间在通知栏下发进行中进度通知，结束后换成成功/失败终态通知。
	- 资源由作者单向维护上传，本窗口只做拉取、下载、解压，不含用户上传与账号后端。

	清单托管（Gitee 公开仓库 raw 直链）：Anceer/yuyiankdo，manifest.txt 在根目录，zip 在 packs/。
	注意 raw 免认证文件 ≤10MB。
*/

@附加权限(安卓权限.网络权限)
@附加权限(安卓权限.文件权限_读取)
@附加权限(安卓权限.文件权限_写入)
@附加权限(安卓权限.管理外部文件权限)
类 在线窗口 : 窗口

	变量 默认清单地址 : 文本 = "https://gitee.com/Anceer/yuyiankdo/raw/master/manifest.txt"
	变量 默认母目录 : 文本 = "/storage/emulated/0/语音包替换器/语音包"
	变量 清单地址 : 文本 = ""
	变量 通知ID : 整数 = 1001

	@布局配置([[根布局=真,宽度=-1,高度=-1]])
	变量 滚动布局1 : 滚动布局
	@布局配置([[父布局=滚动布局1,宽度=-1,高度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局1 : 线性布局
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 文本框1 : 文本框
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="12dp"]])
	变量 文本框2 : 文本框
	@布局配置([[父布局=线性布局1,宽度=-1,圆角=14,卡片阴影=2,@外边距="12dp"]])
	变量 卡片2 : 卡片布局
	@布局配置([[父布局=卡片2,宽度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局3 : 线性布局
	@布局配置([[父布局=线性布局3,宽度=-1]])
	变量 文本框4 : 文本框
	@布局配置([[父布局=线性布局3,宽度=-1]])
	变量 文本框5 : 文本框
	@布局配置([[父布局=线性布局1,宽度=-1,圆角=14,卡片阴影=2,@外边距="12dp"]])
	变量 卡片1 : 卡片布局
	@布局配置([[父布局=卡片1,宽度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局2 : 线性布局
	@布局配置([[父布局=线性布局2,宽度=-1,@外边距="8dp"]])
	变量 编辑框1 : 编辑框
	@布局配置([[父布局=线性布局2,宽度=-1,@外边距="8dp"]])
	变量 文本列表框1 : 文本列表框
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 按钮1 : 按钮
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 按钮3 : 按钮
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 按钮2 : 按钮
	@布局配置([[父布局=线性布局1,宽度=-1]])
	变量 文本框3 : 文本框

	变量 在线名称 : 文本集合
	变量 在线简介 : 文本集合
	变量 在线版本 : 文本集合
	变量 在线大小 : 文本集合
	变量 在线地址 : 文本集合
	变量 可见索引 : 文本集合
	变量 已选索引 : 整数 = -1
	变量 已选名称 : 文本 = ""
	变量 已选地址 : 文本 = ""
	变量 公告文本 : 文本 = ""
	变量 进行中 : 逻辑型 = 假

	事件 在线窗口 : 创建完毕()
		申请所有权限()
		共享数据.初始化(取全局环境(), "语音包替换器")

		// 清单地址：优先用设置页自定义地址，留空回退默认 Gitee 直链
		清单地址 = 共享数据.取文本("清单地址", 默认清单地址).删首尾空()
		如果 清单地址.为空() 则
			清单地址 = 默认清单地址
		结束 如果

		本对象.状态栏颜色 = -15592682
		本对象.导航栏颜色 = -15592682
		本对象.状态栏字体黑色 = 假
		本对象.显示标题栏 = 假

		滚动布局1.完全显示 = 真
		滚动布局1.背景颜色 = -15592682

		文本框1.粗体 = 真
		文本框1.字体大小 = 20
		文本框1.对齐方式 = 对齐方式.居中
		文本框1.字体颜色 = -854793
		文本框1.内容 = "在线语音包"

		文本框2.字体颜色 = -4603700
		文本框2.内容 = "可用语音包（单击选择，再点下载）"

		卡片2.卡片背景颜色 = -14802906
		卡片2.圆角 = 14
		文本框4.粗体 = 真
		文本框4.字体大小 = 16
		文本框4.字体颜色 = -854793
		文本框4.下内边距 = "8dp"
		文本框4.内容 = "清单地址作者公告"
		文本框5.字体颜色 = -1643792
		文本框5.行距 = 1
		文本框5.最大显示行数 = 14
		文本框5.内容 = ""

		卡片1.卡片背景颜色 = -14802906
		卡片1.圆角 = 14
		编辑框1.背景颜色 = -15263457
		编辑框1.字体颜色 = -854793
		编辑框1.提示文本颜色 = -9735552
		编辑框1.内边距 = "11dp"
		编辑框1.单行输入 = 真
		编辑框1.提示文本 = "搜索语音包名称 / 简介"
		编辑框1.支持内容改变监听 = 真
		文本列表框1.高度 = "220dp"
		文本列表框1.分割线颜色 = -4603700
		文本列表框1.分割线高度 = 像素操作.DP到PX(1)
		文本列表框1.显示滑块条 = 真

		按钮1.背景颜色 = -13058568
		按钮1.字体颜色 = -16051688
		按钮1.粗体 = 真
		按钮1.对齐方式 = 对齐方式.居中
		按钮1.内边距 = "11dp"
		按钮1.内容 = "下载选中语音包"

		按钮2.背景颜色 = -14013132
		按钮2.字体颜色 = -1644050
		按钮2.对齐方式 = 对齐方式.居中
		按钮2.内边距 = "11dp"
		按钮2.内容 = "返回主页面"

		按钮3.背景颜色 = -14013132
		按钮3.字体颜色 = -1644050
		按钮3.对齐方式 = 对齐方式.居中
		按钮3.内边距 = "11dp"
		按钮3.内容 = "重试加载清单"

		文本框3.字体颜色 = -4603700
		文本框3.内容 = "正在加载在线清单…"

		订阅事件()

		// 入场动画：淡入
		变量 淡入 : 透明动画 = 透明动画.新建(0.0, 1.0)
		淡入.播放时间 = 300
		淡入.保持最终状态 = 真
		线性布局1.播放动画(淡入)

		拉取在线清单()
	结束 事件

	事件 文本列表框1:项目被单击(被单击组件 : 可视化组件, 索引 : 整数)
		如果 索引 >= 0 且 索引 < 可见索引.长度 则
			变量 原始索引 : 整数 = 可见索引[索引].到整数()
			已选索引 = 原始索引
			已选名称 = 在线名称[原始索引]
			已选地址 = 在线地址[原始索引]
			置状态("已选中：" + 已选名称)
			刷新在线列表(假)
		结束 如果
	结束 事件

	事件 编辑框1:内容被改变()
		刷新在线列表(假)
	结束 事件

	事件 按钮1:被单击()
		如果 进行中 则
			返回
		结束 如果
		下载在线条目(已选索引)
	结束 事件

	事件 按钮3:被单击()
		如果 进行中 则
			返回
		结束 如果
		拉取在线清单()
	结束 事件

	事件 按钮2:被单击()
		关闭窗口()
	结束 事件

	// ===== 后台拉取清单并解析 =====
	方法 拉取在线清单()
		进行中 = 真
		流程处理.提交到新线程运行()
			容错处理()
			变量 网络 : 网络工具
			变量 清单文本 : 文本 = 网络.取网页源码_同步(清单地址, 空, 15000)
			变量 加载成功 : 逻辑型 = 假
			变量 加载结果 : 文本 = "清单加载失败：检查网络或清单地址"
			如果 清单文本.为空() == 假 则
				解析清单(清单文本)
				加载成功 = 真
				加载结果 = "在线清单加载完成：" + 在线名称.长度 + " 个语音包"
			结束 如果
			变量 结果文本 : 文本 = 加载结果
			流程处理.提交到主线程运行2()
				进行中 = 假
				刷新在线列表(真)
				置公告()
				置状态(结果文本)
			结束提交到主线程()
			结束容错()
			进行中 = 假
		结束提交到新线程()
	结束 方法

	// ===== 解析纯文本清单 =====
	// 数据包行：名称|简介|版本|大小|下载地址；公告行：公告|正文内容（可多行，逐行累积换行拼接）
	方法 解析清单(清单文本 : 文本)
		在线名称.清空()
		在线简介.清空()
		在线版本.清空()
		在线大小.清空()
		在线地址.清空()
		已选索引 = -1
		已选名称 = ""
		已选地址 = ""
		公告文本 = ""
		变量 行数组 : 文本[] = 清单文本.分割文本("\n")
		循环(行数组 -> 行)
			变量 行内容 : 文本 = 行.删首尾空().替换("\r", "")
			如果 行内容.为空() == 假 且 行内容.取文本左边(1) != "#" 则
				如果 行内容.寻找文本("公告|") == 0 则
					变量 公告竖 : 整数 = 行内容.寻找文本("|")
					变量 公告一句 : 文本 = 行内容.取文本右边(公告竖 + 1).删首尾空()
					如果 公告一句.为空() == 假 则
						如果 公告文本.为空() 则
							公告文本 = 公告一句
						否则
							公告文本 = 公告文本 + "\n" + 公告一句
						结束 如果
					结束 如果
				否则
					变量 p1 : 整数 = 行内容.寻找文本("|")
					变量 p2 : 整数 = 行内容.寻找文本("|", p1 + 1)
					变量 p3 : 整数 = 行内容.寻找文本("|", p2 + 1)
					变量 p4 : 整数 = 行内容.寻找文本("|", p3 + 1)
					如果 p1 >= 0 且 p2 > p1 且 p3 > p2 且 p4 > p3 则
						在线名称.添加成员(行内容.取文本左边(p1).删首尾空())
						在线简介.添加成员(行内容.取文本中间(p1 + 1, p2 - 1).删首尾空())
						在线版本.添加成员(行内容.取文本中间(p2 + 1, p3 - 1).删首尾空())
						在线大小.添加成员(行内容.取文本中间(p3 + 1, p4 - 1).删首尾空())
						在线地址.添加成员(行内容.取文本右边(p4 + 1).删首尾空())
					结束 如果
				结束 如果
			结束 如果
		结束 循环
	结束 方法

	// ===== 刷新在线列表（按关键词过滤；可见索引映射回全量条目） =====
	方法 刷新在线列表(播动画 : 逻辑型)
		可见索引.清空()
		文本列表框1.清空()
		变量 关键词 : 文本 = 编辑框1.内容.删首尾空().到小写()
		循环(i, 0, 在线名称.长度)
			变量 原名 : 文本 = 在线名称[i] + " " + 在线简介[i]
			变量 匹配串 : 文本 = 原名.到小写()
			如果 关键词.为空() 或 匹配串.寻找文本(关键词) >= 0 则
				变量 标题 : 文本 = 在线名称[i]
				如果 在线版本[i].为空() == 假 且 在线版本[i] != "-" 则
					标题 = 标题 + "  " + 在线版本[i]
				结束 如果
				如果 在线大小[i].为空() == 假 则
					标题 = 标题 + "  " + 在线大小[i]
				结束 如果
				如果 在线简介[i].为空() == 假 则
					标题 = 标题 + "\n" + 在线简介[i]
				结束 如果
				如果 i == 已选索引 则
					标题 = "▶ " + 标题
				否则
					标题 = "　　" + 标题
				结束 如果
				可见索引.添加成员(i.到文本())
				文本列表框1.添加项目(标题)
			结束 如果
		结束 循环
		如果 可见索引.长度 <= 0 则
			如果 关键词.为空() 则
				文本列表框1.添加项目("（清单暂无语音包，或加载失败，可点「重试加载清单」）")
			否则
				文本列表框1.添加项目("（没有匹配「" + 编辑框1.内容.删首尾空() + "」的语音包）")
			结束 如果
		结束 如果
		文本列表框1.更新项目()
		提亮在线列表项()
		如果 播动画 则
			在线条目渐显()
		结束 如果
	结束 方法

	// 遍历列表已展示条目，把系统默认深色条目文字提亮（文本列表框未暴露条目字色接口）
	方法 提亮在线列表项()
		@code
		android.widget.ListView lv = (android.widget.ListView) #文本列表框1.getView();
		final Runnable paint = new Runnable() {
			public void run() {
				int sel = #已选索引;
				for (int i = 0; i < lv.getChildCount(); i++) {
					android.view.View v = lv.getChildAt(i);
					if (v instanceof android.widget.TextView) {
						android.widget.TextView tv = (android.widget.TextView) v;
						boolean selected = false;
						int pos = lv.getFirstVisiblePosition() + i;
						try {
							if (pos < #可见索引.size()) {
								int full = Integer.parseInt(#可见索引.get(pos));
								selected = (full == sel);
							}
						} catch (Exception e) { }
						if (selected) {
							tv.setBackgroundColor(-13058568);
							tv.setTextColor(-16051688);
						} else {
							tv.setBackgroundColor(0);
							tv.setTextColor(-1643792);
						}
						int pad = #<像素操作.DP到PX>(12);
						tv.setPadding(pad, tv.getPaddingTop(), pad, tv.getPaddingBottom());
					}
				}
			}
		};
		lv.setOnTouchListener(new android.view.View.OnTouchListener() {
			public boolean onTouch(android.view.View v, android.view.MotionEvent e) {
				int act = e.getAction();
				if (act == android.view.MotionEvent.ACTION_DOWN) {
					v.getParent().requestDisallowInterceptTouchEvent(true);
				} else if (act == android.view.MotionEvent.ACTION_UP || act == android.view.MotionEvent.ACTION_CANCEL) {
					v.getParent().requestDisallowInterceptTouchEvent(false);
				}
				return false;
			}
		});
		lv.setOnScrollListener(new android.widget.AbsListView.OnScrollListener() {
			public void onScrollStateChanged(android.widget.AbsListView view, int state) {
				view.post(paint);
			}
			public void onScroll(android.widget.AbsListView view, int firstVisible, int visibleCount, int totalCount) {
				view.post(paint);
			}
		});
		lv.post(paint);
		lv.postDelayed(paint, 120);
		lv.postDelayed(paint, 300);
		@end
	结束 方法

	// ===== 在线列表条目从上到下逐条渐显（仅本次刷新首次挂载时播放，滚动复用不再重播） =====
	方法 在线条目渐显()
		@code
		android.widget.ListView lv = (android.widget.ListView) #文本列表框1.getView();
		if (lv == null) return;
		lv.setTag(null);
		final int pad = #<像素操作.DP到PX>(18);
		final android.view.animation.DecelerateInterpolator decel = new android.view.animation.DecelerateInterpolator();
		final int gap = 110;
		final int dur = 300;
		final Runnable anim = new Runnable() {
			public void run() {
				if (lv.getTag() != null) return;
				int n = lv.getChildCount();
				for (int i = 0; i < n; i++) {
					final android.view.View v = lv.getChildAt(i);
					if (v == null) continue;
					v.setAlpha(0f);
					v.setTranslationY((float) pad);
					final long delay = Math.min(i, 8) * gap;
					lv.postDelayed(new Runnable() {
						public void run() {
							v.animate().alpha(1f).translationY(0f)
							.setInterpolator(decel)
							.setDuration(dur)
							.start();
						}
					}, delay);
				}
				lv.setTag(Boolean.TRUE);
			}
		};
		lv.postDelayed(anim, 80);
		@end
	结束 方法

	// ===== 解析生效母目录：设置页留空时回退默认母目录 =====
	方法 取生效母目录() : 文本
		变量 已填 : 文本 = 共享数据.取文本("源目录", "").删首尾空()
		如果 已填.为空() 则
			返回 默认母目录
		结束 如果
		返回 已填
	结束 方法

	方法 母目录为默认() : 逻辑型
		返回 共享数据.取文本("源目录", "").删首尾空().为空()
	结束 方法

	// ===== 是否已授予「所有文件访问」权限（Android 11+；低版本视为已满足） =====
	方法 是否已授权所有文件() : 逻辑型
		@code
		if (android.os.Build.VERSION.SDK_INT >= 30) {
			return android.os.Environment.isExternalStorageManager();
		}
		return true;
		@end
	结束 方法

	// ===== 判断文件存在且非空（@code 直接取 length，规避长整数在结绳层的比较限制） =====
	方法 文件非空(路径 : 文本) : 逻辑型
		@code
		java.io.File f = new java.io.File(#路径);
		return f.exists() && f.length() > 0;
		@end
	结束 方法

	// ===== 取当前时间戳（毫秒，用于重名避让留档目录名） =====
	方法 取时间戳() : 文本
		@code
		return String.valueOf(System.currentTimeMillis());
		@end
	结束 方法

	// ===== 下载选中条目：权限/可写预检 → 重试下载 zip → 校验文件 → 解压到母目录 → 清理临时包 =====
	方法 下载在线条目(索引 : 整数)
		如果 进行中 则
			返回
		结束 如果
		如果 已选地址.为空() 则
			置状态("请先在列表选择一个语音包")
			返回
		结束 如果
		变量 母目录 : 文本 = 取生效母目录()
		变量 用默认母目录 : 逻辑型 = 母目录为默认()
		如果 用默认母目录 则
			如果 文件操作.是否为目录(母目录) == 假 则
				文件操作.创建目录(母目录)
			结束 如果
		否则
			如果 文件操作.文件是否存在(母目录) == 假 或 文件操作.是否为目录(母目录) == 假 则
				置状态("母目录不存在或不是文件夹")
				返回
			结束 如果
		结束 如果

		// 权限预检：Android 11+ 未授予所有文件访问时，跳设置页引导授权
		如果 设备信息.安卓版本号 >= 30 且 是否已授权所有文件() == 假 则
			申请文件管理权限()
			置状态("请先在设置页授予「所有文件访问」权限，再返回重试")
			发送下载通知("语音包替换器", "缺少文件访问权限", 0, 假)
			返回
		结束 如果
		// 存储可写预检
		如果 存储卡操作.存储卡是否可写() == 假 则
			置状态("存储不可写，请检查存储权限后重试")
			发送下载通知("语音包替换器", "存储不可写", 0, 假)
			返回
		结束 如果

		变量 地址 : 文本 = 已选地址.替换("\r", "").替换("\n", "").删首尾空()
		变量 条目包名 : 文本 = 已选名称.删首尾空()
		// 重名避让：母目录已有同名包时，旧包先改名留档，避免被新包解压合并覆盖
		变量 冲突旧目录 : 文本 = 母目录 + "/" + 条目包名
		如果 文件操作.是否为目录(冲突旧目录) 则
			变量 留档名 : 文本 = 条目包名 + "_旧版_" + 取时间戳()
			文件操作.重命名文件(冲突旧目录, 母目录 + "/" + 留档名)
			置状态("检测到同名包，旧包已留档为：" + 留档名)
		结束 如果
		变量 临时zip : 文本 = 母目录 + "/在线包_" + 索引 + ".zip"
		进行中 = 真
		按钮1.可用 = 假
		按钮1.内容 = "准备下载…"
		置状态("正在下载：" + 条目包名)
		// 进行中进度通知：下载中按流式读取下发真实百分比；服务器未返回总大小时先显示不确定横条
		发送下载通知("语音包替换器", "正在下载 " + 条目包名, 0, 真)

		流程处理.提交到新线程运行()
			容错处理()
			变量 下载成功 : 逻辑型 = 假
			变量 解压成功 : 逻辑型 = 假
			变量 失败原因 : 文本 = ""
			变量 尝试 : 整数
			// 最多尝试 3 次（首次 + 2 次重试）；已成功则后续尝试不再下载
			循环(尝试, 1, 3)
				如果 下载成功 == 假 则
					// 清掉上一次残留的半成品临时包
					如果 文件操作.文件是否存在(临时zip) 则
						文件操作.删除文件(临时zip)
					结束 如果
					下载成功 = 流式下载带进度(地址, 临时zip, 条目包名)
					如果 下载成功 则
						如果 文件非空(临时zip) 则
							// 下载到非空文件，视为成功
						否则
							下载成功 = 假
							失败原因 = "下载文件为空或已损坏"
						结束 如果
					否则
						失败原因 = "网络连接超时或服务器返回错误"
					结束 如果
				结束 如果
			结束 循环
			// 下载通过后再解压
			如果 下载成功 则
				解压成功 = 压缩操作.ZIP解压(临时zip, 母目录)
				文件操作.删除文件(临时zip)
				如果 解压成功 == 假 则
					失败原因 = "压缩包无法解压，可能已损坏或格式不符"
				结束 如果
			结束 如果
			变量 结果包名 : 文本 = 条目包名
			变量 结果下载 : 逻辑型 = 下载成功
			变量 结果解压 : 逻辑型 = 解压成功
			变量 结果原因 : 文本 = 失败原因
			流程处理.提交到主线程运行2()
				进行中 = 假
				按钮1.可用 = 真
				按钮1.内容 = "下载选中语音包"
				如果 结果下载 == 假 则
					发送下载通知("语音包替换器", "下载失败：" + 结果包名, 0, 假)
					置状态("下载失败：" + 结果包名 + "（" + 结果原因 + "）")
				否则
					如果 结果解压 则
						发送下载通知("语音包替换器", "已下载并解压：" + 结果包名, 100, 假)
						置状态("已下载并解压：" + 结果包名 + "，返回主页面扫描查看")
					否则
						发送下载通知("语音包替换器", "解压失败：" + 结果包名, 0, 假)
						置状态("解压失败：" + 结果包名 + "（" + 结果原因 + "）")
					结束 如果
				结束 如果
			结束提交到主线程()
			结束容错()
			进行中 = 假
		结束提交到新线程()
	结束 方法

	// ===== 下载进度/终态通知（@code 自建带 setProgress 的通知） =====
	方法 发送下载通知(通知标题 : 文本, 通知内容 : 文本, 进度 : 整数, 是否进行中 : 逻辑型)
		@code
		android.content.Context ctx = this;
		String chId = "voice_pack_download";
		android.app.NotificationManager nm = (android.app.NotificationManager) ctx.getSystemService(android.content.Context.NOTIFICATION_SERVICE);
		if (android.os.Build.VERSION.SDK_INT >= 26) {
			android.app.NotificationChannel ch = new android.app.NotificationChannel(chId, "语音包下载", android.app.NotificationManager.IMPORTANCE_LOW);
			nm.createNotificationChannel(ch);
		}
		android.app.Notification.Builder b = new android.app.Notification.Builder(ctx);
		if (android.os.Build.VERSION.SDK_INT >= 26) {
			b.setChannelId(chId);
		}
		b.setSmallIcon(ctx.getApplicationInfo().icon);
		b.setContentTitle(#通知标题);
		b.setContentText(#通知内容);
		b.setProgress(100, #进度, #是否进行中);
		b.setOngoing(#是否进行中);
		b.setAutoCancel(!#是否进行中);
		nm.notify(#通知ID, b.build());
		@end
	结束 方法

	// ===== 流式下载并下发真实进度通知：直连 HttpURLConnection 按 Content-Length 累计百分比；总大小未知时回退不确定横条 =====
	方法 流式下载带进度(网址 : 文本, 保存路径 : 文本, 进度标题 : 文本) : 逻辑型
		@code
		try {
			String urlStr = #网址 == null ? "" : #网址.trim();
			if (!urlStr.startsWith("http://") && !urlStr.startsWith("https://")) {
				urlStr = "http://" + urlStr;
			}
			java.net.URL url = new java.net.URL(urlStr);
			java.net.HttpURLConnection conn;
			if (urlStr.startsWith("https://")) {
				conn = (javax.net.ssl.HttpsURLConnection) url.openConnection();
			} else {
				conn = (java.net.HttpURLConnection) url.openConnection();
			}
			conn.setConnectTimeout(30000);
			conn.setReadTimeout(30000);
			conn.setInstanceFollowRedirects(true);
			conn.setDoInput(true);
			conn.connect();
			int respCode = conn.getResponseCode();
			if (respCode < 200 || respCode >= 300) {
				conn.disconnect();
				return false;
			}
			long length = conn.getContentLengthLong();
			java.io.File f = new java.io.File(#保存路径);
			if (f.getParentFile() != null && !f.getParentFile().exists()) {
				f.getParentFile().mkdirs();
			}
			java.io.FileOutputStream os = new java.io.FileOutputStream(f);
			java.io.InputStream is = conn.getInputStream();
			String title = #进度标题 == null ? "" : #进度标题;
			int nid = #通知ID;
			final android.widget.Button btn = (android.widget.Button) #按钮1.getView();
			android.content.Context ctx = this;
			String chId = "voice_pack_download";
			android.app.NotificationManager nm = (android.app.NotificationManager) ctx.getSystemService(android.content.Context.NOTIFICATION_SERVICE);
			if (android.os.Build.VERSION.SDK_INT >= 26) {
				android.app.NotificationChannel ch = new android.app.NotificationChannel(chId, "语音包下载", android.app.NotificationManager.IMPORTANCE_LOW);
				nm.createNotificationChannel(ch);
			}
			byte[] buffer = new byte[1024 * 1024];
			long readLength = 0;
			int byteread;
			int lastPercent = -1;
			long lastNotify = 0;
			boolean known = length > 0;
			while ((byteread = is.read(buffer)) != -1) {
				os.write(buffer, 0, byteread);
				readLength += byteread;
				if (known) {
					int percent = (int) (readLength * 100 / length);
					if (percent > 100) percent = 100;
					long now = System.currentTimeMillis();
					if (lastPercent < 0 || percent - lastPercent >= 1 || now - lastNotify >= 500) {
						lastPercent = percent;
						lastNotify = now;
						final int pct = percent;
						btn.post(new Runnable() {
							public void run() { btn.setText("下载中 " + pct + "%"); }
						});
						android.app.Notification.Builder b = new android.app.Notification.Builder(ctx);
						if (android.os.Build.VERSION.SDK_INT >= 26) b.setChannelId(chId);
						b.setSmallIcon(ctx.getApplicationInfo().icon);
						b.setContentTitle("语音包替换器");
						b.setContentText("正在下载 " + title + "  " + percent + "%");
						b.setProgress(100, percent, false);
						b.setOngoing(true);
						b.setAutoCancel(false);
						nm.notify(nid, b.build());
					}
				}
			}
			is.close();
			os.close();
			conn.disconnect();
			return f.exists() && f.length() > 0;
		} catch (Exception e) {
			e.printStackTrace();
			return false;
		}
		@end
	结束 方法

	// ===== 公告填充 =====
	方法 置公告()
		@code
		final android.widget.TextView tv = (android.widget.TextView) #文本框5.getView();
		if (tv == null) return;
		final String full = #公告文本;
		if (full == null || full.length() == 0) { tv.setText(""); return; }
		final int gen = (int) (android.os.SystemClock.elapsedRealtime() % 100000);
		tv.setTag(gen);
		tv.setText("");
		final long step = 40;
		final int[] idx = {0};
		final Runnable tick = new Runnable() {
			public void run() {
				Object t = tv.getTag();
				if (t == null || ((Integer) t).intValue() != gen) return;
				idx[0]++;
				tv.setText(full.substring(0, Math.min(idx[0], full.length())));
				if (idx[0] < full.length()) tv.postDelayed(this, step);
			}
		};
		tv.postDelayed(tick, 100);
		@end
	结束 方法

	// ===== 状态提示 =====
	方法 置状态(文本 : 文本)
		@code
		final android.widget.TextView tv = (android.widget.TextView) #文本框3.getView();
		final String next = #文本 == null ? "" : #文本;
		if (tv == null) return;
		String cur = tv.getText() == null ? "" : tv.getText().toString();
		if (next.equals(cur)) return;
		tv.setText(next);
		tv.setAlpha(0f);
		tv.animate().alpha(1f).setDuration(180).start();
		@end
	结束 方法
结束 类
