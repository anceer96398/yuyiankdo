/*
	语音包替换器 v4 —— 在线资源窗口 · 深色暗夜 UI
	- 进入本窗口自动拉取在线语音包清单：默认 Gitee 清单始终加载，自定义地址追加在后合并。
	- 清单纯文本行格式，字段用 | 分隔：名称|简介|版本|大小|列表缩略图|详情大图|下载地址；# 注释行、空行忽略。
	  注意：| 是正则元字符，解析用 寻找文本(indexOf) 字面量定位，不能用 分割文本("|")。
	- 单击条目进入详情页，下载在详情页内发起并阻塞完成；完成后回主页面扫描查看。
	- 资源由作者单向维护上传，本窗口只做拉取、展示，不含用户上传与账号后端。

	清单托管（Gitee 公开仓库 raw 直链）：Anceer/yuyiankdo，manifest.txt 在根目录，zip 在 packs/。
	注意 raw 免认证文件 ≤10MB。
*/

@附加权限(安卓权限.网络权限)
@附加权限(安卓权限.文件权限_读取)
@附加权限(安卓权限.文件权限_写入)
@附加权限(安卓权限.管理外部文件权限)
类 在线窗口 : 窗口

	@code
	public static final int IMG_CACHE_MAX = 24;
	public static final java.util.Map<String, android.graphics.Bitmap> imgCache = new java.util.concurrent.ConcurrentHashMap<>();
	public static final java.util.Set<String> imgLoading = java.util.Collections.newSetFromMap(new java.util.concurrent.ConcurrentHashMap<String, Boolean>());
	public static android.graphics.Bitmap warnBitmap = null;
	public static android.graphics.Bitmap planeBitmap = null;
	public static volatile boolean imgScrolling = false;
	public static final java.util.Map<String, String> 公告映射 = new java.util.concurrent.ConcurrentHashMap<>();
	public static final java.util.concurrent.ExecutorService imgPool = java.util.concurrent.Executors.newFixedThreadPool(2);
	@end

	变量 默认清单地址 : 文本 = "https://gitee.com/anceer/yuyiankdo/raw/master/manifest.txt\nhttps://raw.giteeusercontent.com/jamdzt/war-thunder-moble-voice-packs/raw/master/manifest.txt"
	// 文件夹模式（方案B）：清单第5段填文件夹相对路径，按固定文件名拼 raw 直链
	变量 默认资源前缀 : 文本 = "https://gitee.com/anceer/yuyiankdo/raw/master/"
	变量 当前资源前缀 : 文本 = ""
	变量 清单地址 : 文本 = ""

	@布局配置([[根布局=真,宽度=-1,高度=-1]])
	变量 滚动布局1 : 滚动布局
	@布局配置([[父布局=滚动布局1,宽度=-1,高度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局1 : 线性布局
	// 顶部导航栏：左返回 / 中标题
	@布局配置([[父布局=线性布局1,宽度=-1,纵向布局=假,@下外边距="4dp"]])
	变量 线性布局_导航 : 线性布局
	@布局配置([[父布局=线性布局_导航,宽度="40dp",高度=-1]])
	变量 按钮_返回 : 按钮
	@布局配置([[父布局=线性布局_导航,宽度=0,高度=-1]])
	变量 文本框1 : 文本框
	@布局配置([[父布局=线性布局_导航,宽度="40dp",高度=-1]])
	变量 导航占位 : 文本框
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="12dp"]])
	变量 文本框2 : 文本框
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="12dp"]])
	变量 卡片1 : 线性布局
	@布局配置([[父布局=卡片1,宽度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局2 : 线性布局
	@布局配置([[父布局=线性布局2,宽度=-1,@外边距="8dp"]])
	变量 编辑框1 : 编辑框
	@布局配置([[父布局=线性布局2,宽度=-1,@外边距="8dp"]])
	变量 文本列表框1 : 文本列表框
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 按钮3 : 按钮
	@布局配置([[父布局=线性布局1,宽度=-1]])
	变量 文本框3 : 文本框

	变量 在线名称 : 文本集合
	变量 在线简介 : 文本集合
	变量 在线版本 : 文本集合
	变量 在线大小 : 文本集合
	变量 在线图片 : 文本集合
	变量 在线详情图 : 文本集合
	变量 在线地址 : 文本集合
	变量 在线来源 : 文本集合
	变量 可见索引 : 文本集合
	变量 已选索引 : 整数 = -1
	变量 已选名称 : 文本 = ""
	变量 已选地址 : 文本 = ""
	变量 在线跳过 : 整数 = 0
	变量 进行中 : 逻辑型 = 假

	// ===== 申请基础权限：只请求缺失的存储权限，且整机只请求一次（避免每个窗口都弹一次） =====
	方法 申请所需权限()
		@code
		try {
			android.content.SharedPreferences sp = this.getSharedPreferences("vp_perm", android.content.Context.MODE_PRIVATE);
			if (sp.getBoolean("asked", false)) return;
			java.util.List<String> need = new java.util.ArrayList<>();
			for (String p : new String[]{"android.permission.READ_EXTERNAL_STORAGE", "android.permission.WRITE_EXTERNAL_STORAGE"}) {
				if (this.checkSelfPermission(p) != android.content.pm.PackageManager.PERMISSION_GRANTED) need.add(p);
			}
			sp.edit().putBoolean("asked", true).apply();
			if (need.isEmpty()) return;
			#<日志工具.记录>("申请权限：" + need.toString());
			this.requestPermissions(need.toArray(new String[0]), 1);
		} catch (Throwable t) {
			#<日志工具.记录>("在线窗口 异常：" + t.toString());
		}
		@end
	结束 方法

	事件 在线窗口 : 创建完毕()
		日志工具.记录("进入在线页")
		申请所需权限()
		共享数据.初始化(本对象, "语音包替换器")

		// 默认 Gitee 清单始终参与加载；自定义地址追加在后，不受填写影响，留空则只加载默认
		变量 自定义地址 : 文本 = 共享数据.取文本("清单地址", "").删首尾空()
		清单地址 = 默认清单地址
		如果 自定义地址.为空() == 假 则
			清单地址 = 清单地址 + "\n" + 自定义地址
		结束 如果

		本对象.状态栏颜色 = -15592682
		本对象.导航栏颜色 = -15592682
		本对象.状态栏字体黑色 = 假
		本对象.显示标题栏 = 假

		滚动布局1.完全显示 = 真
		滚动布局1.背景颜色 = -15592682

		文本框1.粗体 = 真
		文本框1.字体大小 = 18
		文本框1.对齐方式 = 对齐方式.居中
		文本框1.字体颜色 = -854793
		文本框1.内容 = 语言工具.长文("在线语音包", "線上語音包", "Online voice packs")
		线性布局_导航.权重(文本框1, 1.0)

		文本框2.字体颜色 = -4603700
		文本框2.内容 = 语言工具.长文("可用语音包（单击查看详情）", "可用語音包（點選檢視詳情）", "Available packs (tap to view details)")

		编辑框1.背景颜色 = -15263457
		编辑框1.字体颜色 = -854793
		编辑框1.提示文本颜色 = -9735552
		编辑框1.内边距DP = 11
		编辑框1.单行输入 = 真
		编辑框1.提示文本 = 语言工具.长文("搜索语音包名称 / 简介", "搜尋語音包名稱／簡介", "Search pack name / intro")
		编辑框1.支持内容改变监听 = 真
		文本列表框1.高度DP = 300
		文本列表框1.分割线颜色 = -4603700
		文本列表框1.分割线高度 = 像素操作.DP到PX(1)
		文本列表框1.显示滑块条 = 真

		按钮_返回.背景颜色 = -15592682
		按钮_返回.字体颜色 = -854793
		按钮_返回.字体大小 = 20
		按钮_返回.内边距DP = 0
		按钮_返回.对齐方式 = 对齐方式.居中
		按钮_返回.内容 = "‹"

		按钮3.背景颜色 = -14013132
		按钮3.字体颜色 = -1644050
		按钮3.对齐方式 = 对齐方式.居中
		按钮3.内边距DP = 11
		按钮3.内容 = 语言工具.长文("重试加载清单", "重試載入清單", "Retry loading manifest")

		文本框3.字体颜色 = -4603700
		文本框3.内容 = 语言工具.长文("正在加载在线清单…", "正在載入線上清單…", "Loading online manifest…")

		订阅事件()

		// 按钮按压回弹反馈（列表按压已在 提亮在线列表项 的触摸监听内处理）
		挂按钮按压()
		// 按钮圆角背景（液态玻璃）
		挂圆角按钮()
		// 卡片面板圆角卡片底
		挂卡片背景()
		// 入场动画：淡入
		变量 淡入 : 透明动画 = 透明动画.新建(0.0, 1.0)
		淡入.播放时间 = 300
		淡入.保持最终状态 = 真
		线性布局1.播放动画(淡入)

		拉取在线清单()
	结束 事件

	事件 在线窗口 : 被重新启动()
		// 从详情/下载页返回：按当前选中成员重绘列表，避免高亮停留在旧条目
		刷新在线列表(假)
	结束 事件

	事件 文本列表框1:项目被单击(被单击组件 : 可视化组件, 索引 : 整数)
		日志工具.记录("在线列表单击：可见索引=" + 索引)
		如果 索引 >= 0 且 索引 < 可见索引.长度 则
			变量 原始索引 : 整数 = 可见索引[索引].到整数()
			如果 原始索引 >= 0 且 原始索引 < 在线名称.长度 则
				已选索引 = 原始索引
				变量 显示名 : 文本 = 语言工具.多语(在线名称[原始索引])
				变量 显示简介 : 文本 = 语言工具.多语(在线简介[原始索引])
				已选名称 = 在线名称[原始索引]
				已选地址 = 在线地址[原始索引]
				// 写入详情页共享数据并跳转
				共享数据.置文本("详情_包名", 显示名)
				共享数据.置文本("详情_简介", 显示简介)
				共享数据.置文本("详情_版本", 在线版本[原始索引])
				共享数据.置文本("详情_大小", 在线大小[原始索引])
				// 详情大图优先取独立详情图，未填则回退列表图
				变量 大图 : 文本 = 在线详情图[原始索引]
				如果 大图.为空() 或 大图 == "-" 则
					大图 = 在线图片[原始索引]
				结束 如果
				共享数据.置文本("详情_图片", 大图)
				共享数据.置文本("详情_地址", 在线地址[原始索引])
				@code
				String src = #在线来源.size() > #原始索引 ? #在线来源.get(#原始索引) : "";
				String notice = 公告映射.get(src);
				if (notice == null) notice = "";
				#<共享数据.置文本>("详情_公告", notice);
				@end
				// 先按刚选中的条目重绘高亮，再进入详情页
				刷新在线列表(假)
				切换窗口(语音包详情窗口)
			结束 如果
		结束 如果
	结束 事件

	事件 编辑框1:内容被改变()
		刷新在线列表(假)
	结束 事件

	事件 按钮3:被单击()
		日志工具.记录("点击刷新在线清单")
		如果 进行中 则
			返回
		结束 如果
		拉取在线清单()
	结束 事件

	事件 按钮_返回:被单击()
		日志工具.记录("离开在线页")
		关闭窗口()
	结束 事件

	// ===== 后台拉取多条清单并合并解析（先到保留去重） =====
	方法 拉取在线清单()
		日志工具.记录("拉取清单：" + 清单地址)
		// 进入流程先清空一次，后台线程逐条追加解析
		在线名称.清空()
		在线简介.清空()
		在线版本.清空()
		在线大小.清空()
		在线图片.清空()
		在线详情图.清空()
		在线地址.清空()
		在线来源.清空()
		可见索引.清空()
		已选索引 = -1
		已选名称 = ""
		已选地址 = ""
		@code
		公告映射.clear();
		@end
		在线跳过 = 0
		进行中 = 真
		流程处理.提交到新线程运行()
			容错处理()
			变量 网络 : 网络工具
			变量 地址行 : 文本[] = 清单地址.分割文本("\n")
			变量 成功数 : 整数 = 0
			变量 失败数 : 整数 = 0
			循环(地址行 -> 单地址)
				变量 地址干净 : 文本 = 单地址.删首尾空().替换("\r", "")
				如果 地址干净.为空() == 假 则
					变量 清单文本 : 文本 = 网络.取网页源码_同步(地址干净, 空, 15000)
					清单文本 = 清理清单文本(清单文本)
					// UTF-8 解出大量替换符时，按 GBK 重取一次（兼容非 UTF-8 清单）
					如果 疑似非UTF8(清单文本) 则
						变量 清单文本备 : 文本 = 网络.取网页源码_同步(地址干净, 空, 15000, "GBK")
						如果 清单文本备.为空() == 假 且 疑似非UTF8(清单文本备) == 假 则
							清单文本 = 清理清单文本(清单文本备)
						结束 如果
					结束 如果
					如果 清单文本.为空() 则
						失败数 = 失败数 + 1
					否则
						当前资源前缀 = 取资源前缀(地址干净)
						解析清单(清单文本, 地址干净)
						成功数 = 成功数 + 1
					结束 如果
				结束 如果
			结束 循环
			变量 加载结果 : 文本 = ""
			如果 在线名称.长度 > 0 则
				加载结果 = 语言工具.长文("在线清单加载完成：", "線上清單載入完成：", "Online manifest loaded: ") + 在线名称.长度 + 语言工具.长文(" 个语音包", " 個語音包", " packs")
				如果 在线跳过 > 0 则
					加载结果 = 加载结果 + 语言工具.长文("，另有 ", "，另有 ", ", ") + 在线跳过 + 语言工具.长文(" 行格式不符已跳过", " 行格式不符已略過", " lines with a wrong format skipped")
				结束 如果
				如果 失败数 > 0 则
					加载结果 = 加载结果 + 语言工具.长文("，", "，", ", ") + 失败数 + 语言工具.长文(" 条清单加载失败", " 條清單載入失敗", " manifests failed to load")
				结束 如果
			否则
				加载结果 = 语言工具.长文("清单加载失败：检查网络或清单地址", "清單載入失敗：請檢查網路或清單位址", "Manifest failed to load; check the network or the manifest URL")
			结束 如果
			变量 结果文本 : 文本 = 加载结果
			流程处理.提交到主线程运行2()
				进行中 = 假
				刷新在线列表(真)
				日志工具.记录("清单解析完成，共 " + 在线名称.长度 + " 个在线包")
				日志工具.记录("清单加载结果：" + 结果文本)
				置状态(结果文本)
			结束提交到主线程()
			结束容错()
			进行中 = 假
		结束提交到新线程()
	结束 方法

	// ===== 清理清单文本：剥掉 UTF-8 BOM 与零宽字符 =====
	方法 清理清单文本(原文 : 文本) : 文本
		@code
		String t = #原文;
		if (t == null) return "";
		t = t.replace("\uFEFF", "").replace("\u200B", "").replace("\u200C", "").replace("\u200D", "");
		return t;
		@end
	结束 方法

	// ===== 是否疑似非 UTF-8：替换符出现较多 =====
	方法 疑似非UTF8(文 : 文本) : 逻辑型
		@code
		String t = #文;
		if (t == null || t.length() == 0) return false;
		int bad = 0;
		for (int i = 0; i < t.length(); i++) {
			if (t.charAt(i) == '\uFFFD') bad++;
		}
		return bad >= 3;
		@end
	结束 方法

	// ===== 公告行前缀兼容：公告| / notice| / news| / announce| / announcement| =====
	方法 是否为公告行(行 : 文本) : 逻辑型
		@code
		String low = #行.toLowerCase(java.util.Locale.ROOT);
		String[] pre = {"公告|", "notice|", "news|", "announce|", "announcement|"};
		for (String p : pre) {
			if (low.startsWith(p)) return true;
		}
		return false;
		@end
	结束 方法

	// ===== 方案B：判断是否为完整网址（否则视为文件夹相对路径） =====
	方法 是否网址链接(文本 : 文本) : 逻辑型
		@code
		String s = #文本;
		if (s == null) return false;
		String low = s.trim().toLowerCase(java.util.Locale.ROOT);
		return low.startsWith("http://") || low.startsWith("https://");
		@end
	结束 方法

	// ===== 从清单地址取资源前缀（去掉最后的文件名，保留到目录 /） =====
	方法 取资源前缀(地址 : 文本) : 文本
		@code
		String u = #地址 == null ? "" : #地址.trim();
		int q = u.indexOf('?');
		if (q >= 0) u = u.substring(0, q);
		int h = u.indexOf('#');
		if (h >= 0) u = u.substring(0, h);
		int p = u.lastIndexOf('/');
		if (p < 0) return "";
		return u.substring(0, p + 1);
		@end
	结束 方法

	// ===== 方案B：按文件夹相对路径 + 固定文件名拼 raw 直链 =====
	方法 拼资源链接(文件夹 : 文本, 文件名 : 文本) : 文本
		@code
		String base = #当前资源前缀;
		if (base == null || base.isEmpty()) base = #默认资源前缀;
		String dir = #文件夹 == null ? "" : #文件夹.trim().replace("\\", "/");
		while (dir.startsWith("/")) dir = dir.substring(1);
		while (dir.endsWith("/")) dir = dir.substring(0, dir.length() - 1);
		if (base == null) base = "";
		if (!base.endsWith("/")) base = base + "/";
		return base + dir + "/" + #文件名;
		@end
	结束 方法

	// ===== 解析纯文本清单（追加模式；多清单合并时先到保留去重） =====
	// 新格式 7 段：名称|简介|版本|大小|列表缩略图|详情大图|下载地址；兼容 6 段（仅一图）、5 段（无图）
	// 公告行：公告|正文内容（可多行，逐行累积换行拼接）
	方法 解析清单(清单文本 : 文本, 来源地址 : 文本)
		变量 行数组 : 文本[] = 清单文本.分割文本("\n")
		变量 本公告 : 文本 = ""
		循环(行数组 -> 行)
			变量 行内容 : 文本 = 行.删首尾空().替换("\r", "")
			如果 行内容.为空() == 假 且 行内容.取文本左边(1) != "#" 则
				如果 是否为公告行(行内容) 则
					变量 公告竖 : 整数 = 行内容.寻找文本("|")
					变量 公告一句 : 文本 = 行内容.取文本右边(公告竖 + 1).删首尾空()
					如果 公告一句.为空() == 假 则
						如果 本公告.为空() 则
							本公告 = 公告一句
						否则
							本公告 = 本公告 + "\n" + 公告一句
						结束 如果
					结束 如果
				否则
					变量 p1 : 整数 = 行内容.寻找文本("|")
					变量 p2 : 整数 = 行内容.寻找文本("|", p1 + 1)
					变量 p3 : 整数 = 行内容.寻找文本("|", p2 + 1)
					变量 p4 : 整数 = 行内容.寻找文本("|", p3 + 1)
					变量 p5 : 整数 = 行内容.寻找文本("|", p4 + 1)
					变量 p6 : 整数 = 行内容.寻找文本("|", p5 + 1)
					如果 p1 >= 0 且 p2 > p1 且 p3 > p2 且 p4 > p3 则
						变量 首段 : 文本 = 行内容.取文本左边(p1).删首尾空()
						如果 首段.为空() 则
							在线跳过 = 在线跳过 + 1
						否则
							如果 在线名称.是否存在(首段) 则
								// 同名先到保留：后续清单同名包跳过
							否则
								变量 简介 : 文本 = 行内容.取文本中间(p1 + 1, p2 - 1).删首尾空()
								变量 版本 : 文本 = 行内容.取文本中间(p2 + 1, p3 - 1).删首尾空()
								变量 大小 : 文本 = 行内容.取文本中间(p3 + 1, p4 - 1).删首尾空()
								变量 列表图 : 文本 = "-"
								变量 详情图 : 文本 = "-"
								变量 地址 : 文本 = ""
								变量 seg5 : 文本 = 行内容.取文本右边(p4 + 1).删首尾空()
								// 方案B扩展：第5段文件夹，可选第6段分卷数 N（写法 文件夹|N）；分卷地址按 part01;part02;… 分号连接
								变量 文件夹B : 文本 = seg5
								变量 卷数B : 整数 = 1
								变量 竖5 : 整数 = seg5.寻找文本("|")
								如果 竖5 > 0 则
									文件夹B = seg5.取文本左边(竖5).删首尾空()
									变量 卷文 : 文本 = seg5.取文本右边(竖5 + 1).删首尾空()
									如果 卷文.为空() == 假 则
										卷数B = 卷文.到整数()
										如果 卷数B < 1 则
											卷数B = 1
										结束 如果
									结束 如果
								结束 如果
								如果 文件夹B.为空() == 假 且 文件夹B != "-" 且 是否网址链接(文件夹B) == 假 则
									列表图 = 拼资源链接(文件夹B, "thumb.png")
									详情图 = 拼资源链接(文件夹B, "detail.png")
									如果 卷数B <= 1 则
										地址 = 拼资源链接(文件夹B, "pack.zip")
									否则
										循环(k, 0, 卷数B)
											变量 卷名 : 文本 = "pack.part" + 补零两位(k + 1)
											变量 卷链 : 文本 = 拼资源链接(文件夹B, 卷名)
											如果 地址.为空() 则
												地址 = 卷链
											否则
												地址 = 地址 + ";" + 卷链
											结束 如果
										结束 循环
									结束 如果
								否则
									如果 p6 > p5 则
										列表图 = 行内容.取文本中间(p4 + 1, p5 - 1).删首尾空()
										详情图 = 行内容.取文本中间(p5 + 1, p6 - 1).删首尾空()
										地址 = 行内容.取文本右边(p6 + 1).删首尾空()
									否则
										如果 p5 > p4 则
											列表图 = 行内容.取文本中间(p4 + 1, p5 - 1).删首尾空()
											地址 = 行内容.取文本右边(p5 + 1).删首尾空()
										否则
											地址 = 行内容.取文本右边(p4 + 1).删首尾空()
										结束 如果
									结束 如果
								结束 如果
								在线名称.添加成员(首段)
								在线简介.添加成员(简介)
								在线版本.添加成员(版本)
								在线大小.添加成员(大小)
								在线图片.添加成员(列表图)
								在线详情图.添加成员(详情图)
								在线地址.添加成员(地址)
								在线来源.添加成员(来源地址)
							结束 如果
						结束 如果
					否则
						在线跳过 = 在线跳过 + 1
					结束 如果
				结束 如果
			结束 如果
		结束 循环
		@code
		if (#来源地址 != null && !#来源地址.isEmpty()) {
			公告映射.put(#来源地址, #本公告 == null ? "" : #本公告);
		}
		@end
	结束 方法

	// ===== 刷新在线列表（按关键词过滤；可见索引映射回全量条目） =====
	方法 刷新在线列表(播动画 : 逻辑型)
		可见索引.清空()
		文本列表框1.清空()
		变量 关键词 : 文本 = 编辑框1.内容.删首尾空().到小写()
		循环(i, 0, 在线名称.长度)
			变量 原名 : 文本 = 语言工具.多语(在线名称[i]) + " " + 语言工具.多语(在线简介[i])
			变量 匹配串 : 文本 = 原名.到小写()
			如果 关键词.为空() 或 匹配串.寻找文本(关键词) >= 0 则
				变量 标题 : 文本 = 语言工具.多语(在线名称[i])
				如果 在线版本[i].为空() == 假 且 在线版本[i] != "-" 则
					标题 = 标题 + "  " + 在线版本[i]
				结束 如果
				如果 在线大小[i].为空() == 假 则
					标题 = 标题 + "  " + 在线大小[i]
				结束 如果
				如果 在线简介[i].为空() == 假 则
					标题 = 标题 + "\n" + 语言工具.多语(在线简介[i])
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
				变量 _E2 : 文本 = 语言工具.长文("（清单暂无语音包，或加载失败，可点「重试加载清单」）", "（清單暫無語音包，或載入失敗，可點「重試載入清單」）", "(No packs in the manifest, or loading failed; tap Retry loading manifest)")
				文本列表框1.添加项目(_E2)
			否则
				变量 _E3 : 文本 = 语言工具.长文("（没有匹配", "（沒有符合", "(No packs matching") + 编辑框1.内容.删首尾空() + 语言工具.长文("的语音包）", "的語音包）", ")")
				文本列表框1.添加项目(_E3)
			结束 如果
		结束 如果
		文本列表框1.更新项目()
		提亮在线列表项()
		如果 播动画 则
			在线条目渐显()
		结束 如果
	结束 方法

	// 按钮按压回弹：按下缩至 0.97，抬起回弹 1.0（轻量 Overshoot）
	方法 挂按钮按压()
		@code
		android.view.View[] btns = { #按钮3.getView(), #按钮_返回.getView() };
		for (int i = 0; i < btns.length; i++) {
			final android.view.View v = btns[i];
			if (v == null) continue;
			v.setOnTouchListener(new android.view.View.OnTouchListener() {
				public boolean onTouch(android.view.View view, android.view.MotionEvent e) {
					int act = e.getAction();
					if (act == android.view.MotionEvent.ACTION_DOWN) {
						view.animate().scaleX(0.97f).scaleY(0.97f).setDuration(120).start();
					} else if (act == android.view.MotionEvent.ACTION_UP
							|| act == android.view.MotionEvent.ACTION_CANCEL) {
						view.animate().scaleX(1f).scaleY(1f).setDuration(160)
							.setInterpolator(new android.view.animation.OvershootInterpolator(1.1f))
							.start();
					}
					return false;
				}
			});
		}
		@end
	结束 方法

	// ===== 按钮液态玻璃：半透填充 + 高光描边，圆角 16dp（主青蓝 / 次白透） =====
	// ===== 按钮圆角背景：主青蓝 / 次灰，圆角 12dp =====
	方法 挂圆角按钮()
		@code
		float r = #<像素操作.DP到PX>(12);
		android.view.View[] btns = { #按钮3.getView() };
		int[] colors = { -14013132 };
		for (int i = 0; i < btns.length; i++) {
			if (btns[i] == null) continue;
			android.graphics.drawable.GradientDrawable gd = new android.graphics.drawable.GradientDrawable();
			gd.setShape(android.graphics.drawable.GradientDrawable.RECTANGLE);
			gd.setCornerRadius(r);
			gd.setColor(colors[i]);
			gd.setStroke(#<像素操作.DP到PX>(1), 0x12FFFFFF);
			btns[i].setBackground(gd);
			btns[i].setElevation(#<像素操作.DP到PX>(3));
		}
		@end
	结束 方法

	// ===== 卡片面板圆角卡片底：卡片色 -14802906，圆角 16dp =====
		方法 挂卡片背景()
			@code
			float r = #<像素操作.DP到PX>(16);
			android.view.View c = #卡片1.getView();
			if (c == null) { return; }
			android.graphics.drawable.GradientDrawable gd = new android.graphics.drawable.GradientDrawable();
			gd.setShape(android.graphics.drawable.GradientDrawable.RECTANGLE);
			gd.setCornerRadius(r);
			gd.setColors(new int[]{0xFF23252C, 0xFF181A1F});
			gd.setStroke(#<像素操作.DP到PX>(1), 0x16FFFFFF);
			c.setBackground(gd);
			c.setElevation(#<像素操作.DP到PX>(6));
			@end
		结束 方法

	// 遍历列表已展示条目：文字提亮 + 左侧缩略图（圆角占位 + 异步网络图回填，tag 防滚动错位）
	方法 提亮在线列表项()
		@code
		android.widget.ListView lv = (android.widget.ListView) #文本列表框1.getView();
		if (lv == null) return;
		imgScrolling = false;
		// 占位图只解码一次并静态复用，避免每次提亮都 Base64 解码 + 解码位图
		if (warnBitmap == null) {
			try {
				byte[] wRaw = android.util.Base64.decode(#<警告感叹号嵌图.取数据>(), android.util.Base64.DEFAULT);
				warnBitmap = android.graphics.BitmapFactory.decodeByteArray(wRaw, 0, wRaw.length);
			} catch (Exception ex) {
				#<日志工具.记录>("在线窗口.t 异常：" + ex.toString()); }
		}
		if (planeBitmap == null) {
			try {
				byte[] pRaw = android.util.Base64.decode(#<纸飞机嵌图.取数据>(), android.util.Base64.DEFAULT);
				planeBitmap = android.graphics.BitmapFactory.decodeByteArray(pRaw, 0, pRaw.length);
			} catch (Exception ex) {
				#<日志工具.记录>("在线窗口.t 异常：" + ex.toString()); }
		}
		final Runnable paint = new Runnable() {
			public void run() {
				try {
				int sel = #已选索引;
				final java.util.Map<android.view.View, String> urlMap = new java.util.WeakHashMap<>();
				final float padL = #<像素操作.DP到PX>(12);
				final float padV = #<像素操作.DP到PX>(14);
				final float radius = #<像素操作.DP到PX>(12);
				final int thumb = #<像素操作.DP到PX>(56);
				final float thumbRadius = #<像素操作.DP到PX>(10);
				final float thumbPad = #<像素操作.DP到PX>(10);
				for (int i = 0; i < lv.getChildCount(); i++) {
					android.view.View v = lv.getChildAt(i);
					if (v instanceof android.widget.TextView) {
						final android.widget.TextView tv = (android.widget.TextView) v;
						boolean selected = false;
						int pos = lv.getPositionForView(v);
						String rawUrl = "";
						try {
							if (pos >= 0 && pos < #可见索引.size()) {
								int full = Integer.parseInt(#可见索引.get(pos));
								selected = (full == sel);
								rawUrl = #在线图片.get(full);
							}
						} catch (Exception e) {
							#<日志工具.记录>("在线窗口.t 异常：" + e.toString()); }
						final String url = rawUrl == null ? "" : rawUrl;
						CharSequence raw = tv.getText();
						android.text.SpannableString ss = new android.text.SpannableString(raw == null ? "" : raw);
						int nl = ss.toString().indexOf('\n');
						int titleEnd = nl >= 0 ? nl : ss.length();
						int titleColor = selected ? -16051688 : -854793;
						int subColor = selected ? -17280576 : -1643792;
						ss.setSpan(new android.text.style.StyleSpan(android.graphics.Typeface.BOLD), 0, titleEnd, android.text.Spannable.SPAN_EXCLUSIVE_EXCLUSIVE);
						ss.setSpan(new android.text.style.AbsoluteSizeSpan(15, true), 0, titleEnd, android.text.Spannable.SPAN_EXCLUSIVE_EXCLUSIVE);
						ss.setSpan(new android.text.style.ForegroundColorSpan(titleColor), 0, titleEnd, android.text.Spannable.SPAN_EXCLUSIVE_EXCLUSIVE);
						if (nl >= 0) {
							ss.setSpan(new android.text.style.StyleSpan(android.graphics.Typeface.NORMAL), nl + 1, ss.length(), android.text.Spannable.SPAN_EXCLUSIVE_EXCLUSIVE);
							ss.setSpan(new android.text.style.AbsoluteSizeSpan(12, true), nl + 1, ss.length(), android.text.Spannable.SPAN_EXCLUSIVE_EXCLUSIVE);
							ss.setSpan(new android.text.style.ForegroundColorSpan(subColor), nl + 1, ss.length(), android.text.Spannable.SPAN_EXCLUSIVE_EXCLUSIVE);
						}
						tv.setText(ss);
						if (selected) {
							android.graphics.drawable.GradientDrawable gd = new android.graphics.drawable.GradientDrawable();
							gd.setShape(android.graphics.drawable.GradientDrawable.RECTANGLE);
							gd.setCornerRadius(radius);
							gd.setColor(-13058568);
							tv.setBackground(gd);
						} else {
							tv.setBackgroundColor(0);
							tv.setTextColor(-1643792);
						}
						tv.setPadding((int) padL, (int) padV, (int) padL, (int) padV);
						tv.setGravity(android.view.Gravity.START | android.view.Gravity.CENTER_VERTICAL);
						// 左侧缩略图：圆角占位 + 异步采样下载回填，tag 防滚动错位
						tv.setCompoundDrawablePadding((int) thumbPad);
						urlMap.put(tv, url);
						final android.graphics.drawable.GradientDrawable ph = new android.graphics.drawable.GradientDrawable();
						ph.setShape(android.graphics.drawable.GradientDrawable.RECTANGLE);
						ph.setCornerRadius(thumbRadius);
						ph.setColor(-15263457);
						if (url.isEmpty() || url.equals("-")) {
							if (warnBitmap != null) {
								android.graphics.drawable.BitmapDrawable db = new android.graphics.drawable.BitmapDrawable(tv.getResources(), warnBitmap);
								db.setBounds(0, 0, thumb, thumb);
								tv.setCompoundDrawables(db, null, null, null);
							} else {
								ph.setBounds(0, 0, thumb, thumb);
								tv.setCompoundDrawables(ph, null, null, null);
							}
						} else {
							final android.widget.TextView fTv = tv;
							android.graphics.Bitmap cached = imgCache.get(url);
							if (cached != null) {
								android.graphics.drawable.BitmapDrawable cb = new android.graphics.drawable.BitmapDrawable(fTv.getResources(), cached);
								cb.setBounds(0, 0, thumb, thumb);
								fTv.setCompoundDrawables(cb, null, null, null);
							} else if (planeBitmap != null) {
								android.graphics.drawable.BitmapDrawable pb = new android.graphics.drawable.BitmapDrawable(fTv.getResources(), planeBitmap);
								pb.setBounds(0, 0, thumb, thumb);
								fTv.setCompoundDrawables(pb, null, null, null);
							} else {
								ph.setBounds(0, 0, thumb, thumb);
								fTv.setCompoundDrawables(ph, null, null, null);
							}
							if (!imgLoading.contains(url) && !imgScrolling) {
								imgLoading.add(url);
							imgPool.execute(new Runnable() {
								public void run() {
									android.graphics.Bitmap bm = null;
									String err = "";
									try {
										java.io.ByteArrayOutputStream bos = new java.io.ByteArrayOutputStream();
										java.lang.String cur = url;
										boolean ok = false;
													int lastCode = -1;
										for (int hop = 0; hop < 5; hop++) {
											java.net.URL u = new java.net.URL(cur);
											java.net.HttpURLConnection c = (java.net.HttpURLConnection) u.openConnection();
											c.setConnectTimeout(10000);
											c.setReadTimeout(10000);
											c.setInstanceFollowRedirects(true);
											c.setRequestProperty("User-Agent", "Mozilla/5.0 (Android) VoicePackReplacer");
											int code = c.getResponseCode();
													lastCode = code;
											if (code >= 300 && code < 400) {
												String loc = c.getHeaderField("Location");
												c.disconnect();
												if (loc == null) break;
												cur = loc.startsWith("http") ? loc : new java.net.URL(u, loc).toString();
												continue;
											}
											if (code >= 200 && code < 300) {
												java.io.InputStream is = c.getInputStream();
												byte[] buf = new byte[4096];
												int n;
												while ((n = is.read(buf)) != -1) bos.write(buf, 0, n);
												is.close();
												ok = true;
											}
											c.disconnect();
											break;
										}
										if (!ok) throw new Exception("图片下载失败 code=" + lastCode + " url=" + url);
										byte[] raw = bos.toByteArray();
										android.graphics.BitmapFactory.Options o = new android.graphics.BitmapFactory.Options();
										o.inJustDecodeBounds = true;
										android.graphics.BitmapFactory.decodeByteArray(raw, 0, raw.length, o);
										int maxSide = Math.max(o.outWidth, o.outHeight);
										o.inJustDecodeBounds = false;
										o.inSampleSize = maxSide > 256 ? Math.max(1, maxSide / 256) : 1;
										bm = android.graphics.BitmapFactory.decodeByteArray(raw, 0, raw.length, o);
									} catch (Exception e) {
										#<日志工具.记录>("在线窗口.t 异常：" + e.toString()); bm = null; err = e.toString(); }
									final android.graphics.Bitmap result = bm;
									final String errMsg = err;
									imgLoading.remove(url);
									if (result != null) ImgCache.put(url, result, imgCache);
									fTv.post(new Runnable() {
										public void run() {
											if (!url.equals(urlMap.get(fTv))) return;
											if (result == null) {
												if (!errMsg.isEmpty()) #<日志工具.记录>("缩略图下载失败：" + errMsg);
												if (warnBitmap != null) {
													android.graphics.drawable.BitmapDrawable wb = new android.graphics.drawable.BitmapDrawable(fTv.getResources(), warnBitmap);
													wb.setBounds(0, 0, thumb, thumb);
													fTv.setCompoundDrawables(wb, null, null, null);
												}
												return;
											}
											final android.graphics.drawable.BitmapDrawable bmp = new android.graphics.drawable.BitmapDrawable(fTv.getResources(), result);
											bmp.setBounds(0, 0, thumb, thumb);
											bmp.setAlpha(0);
											fTv.setCompoundDrawables(bmp, null, null, null);
											android.animation.ValueAnimator fa = android.animation.ValueAnimator.ofInt(0, 255);
											fa.setDuration(200);
											fa.addUpdateListener(new android.animation.ValueAnimator.AnimatorUpdateListener() {
												public void onAnimationUpdate(android.animation.ValueAnimator anim) {
													bmp.setAlpha((Integer) anim.getAnimatedValue());
												}
											});
											try { fa.start(); } catch (Throwable fe) { bmp.setAlpha(255); }
										}
									});
								}
							});
							}
						}
					}
				}
			} catch (Throwable t) {
				#<日志工具.记录>("在线列表提亮异常：" + t.toString());
			}
			}
		};
		lv.setOnTouchListener(new android.view.View.OnTouchListener() {
			public boolean onTouch(android.view.View v, android.view.MotionEvent e) {
				int act = e.getAction();
				android.widget.ListView lv = (android.widget.ListView) v;
				android.view.View child = null;
				float x = e.getX();
				float y = e.getY();
				for (int i = 0; i < lv.getChildCount(); i++) {
					android.view.View c = lv.getChildAt(i);
					android.graphics.Rect r = new android.graphics.Rect();
					c.getHitRect(r);
					if (r.contains((int) x, (int) y)) { child = c; break; }
				}
				if (act == android.view.MotionEvent.ACTION_DOWN) {
					v.getParent().requestDisallowInterceptTouchEvent(true);
					if (child != null) {
						child.animate().scaleX(0.98f).scaleY(0.98f).setDuration(120).start();
					}
				} else if (act == android.view.MotionEvent.ACTION_UP || act == android.view.MotionEvent.ACTION_CANCEL) {
					v.getParent().requestDisallowInterceptTouchEvent(false);
					if (child != null) {
						child.animate().scaleX(1f).scaleY(1f).setDuration(160)
							.setInterpolator(new android.view.animation.OvershootInterpolator(1.05f))
							.start();
					}
				}
				return false;
			}
		});
		lv.setOnScrollListener(new android.widget.AbsListView.OnScrollListener() {
			public void onScrollStateChanged(android.widget.AbsListView view, int state) {
				if (state == 0) { // SCROLL_STATE_IDLE = 0
					imgScrolling = false;
					view.post(paint);
				} else {
					imgScrolling = true;
				}
			}
			public void onScroll(android.widget.AbsListView view, int firstVisible, int visibleCount, int totalCount) {
				// 滚动过程中不做全量重绘，样式与背景保持绑定结果，避免主线程逐帧重建
			}
		});
		lv.post(paint);
		lv.postDelayed(paint, 160);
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
@code
static class ImgCache {
	static void put(String url, android.graphics.Bitmap bm, java.util.Map<String, android.graphics.Bitmap> store) {
		if (url == null || bm == null || store == null) return;
		synchronized (store) {
			if (store.size() >= IMG_CACHE_MAX) {
				int drop = store.size() / 2;
				java.util.Iterator<java.util.Map.Entry<String, android.graphics.Bitmap>> it = store.entrySet().iterator();
				while (drop > 0 && it.hasNext()) {
					it.next();
					it.remove();
					drop--;
				}
			}
			store.put(url, bm);
		}
	}
}
@end
	// ===== 补零两位：卷号 1→"01"，保证 part 文件排序与合并顺序一致 =====
	方法 补零两位(数 : 整数) : 文本
		如果 数 < 10 则
			返回 "0" + 数.到文本()
		结束 如果
		返回 数.到文本()
	结束 方法
结束 类
