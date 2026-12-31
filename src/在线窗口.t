/*
	语音包替换器 —— 在线资源窗口 · 深色暗夜 UI（RecyclerView 重构版）
	- 进入本窗口自动拉取在线语音包清单：默认 Gitee 清单始终加载，自定义地址追加在后合并。
	- 清单纯文本行格式，字段用 | 分隔：名称|简介|版本|大小|列表缩略图|详情大图|下载地址；# 注释行、空行忽略。
	  注意：| 是正则元字符，解析用 寻找文本(indexOf) 字面量定位，不能用 分割文本("|")。
	- 单击条目进入详情页，下载在详情页内发起并阻塞完成；完成后回主页面扫描查看。
	- 资源由作者单向维护上传，本窗口只做拉取、展示，不含用户上传与账号后端。
	- 列表使用原生 RecyclerView + 原生 Adapter/ViewHolder，条目在 onBind 内绑定数据，
	  复用即重绑，避免旧 ListView 事后遍历补挂导致的滑动错乱（卡片变黑、缩略图串位、标题发虚）。

	清单托管（Gitee 公开仓库 raw 直链）：Anceer/yuyiankdo，manifest.txt 在根目录，zip 在 packs/。
	注意 raw 免认证文件 ≤10MB。
*/

@附加权限(安卓权限.网络权限)
@附加权限(安卓权限.文件权限_读取)
@附加权限(安卓权限.文件权限_写入)
@附加权限(安卓权限.管理外部文件权限)
@导入Java("androidx.recyclerview.widget.RecyclerView")
@导入Java("androidx.recyclerview.widget.LinearLayoutManager")
类 在线窗口 : 窗口

	@code
	public static final int IMG_CACHE_MAX = 24;
	public static final java.util.Map<String, android.graphics.Bitmap> imgCache = new java.util.concurrent.ConcurrentHashMap<>();
	public static final java.util.Set<String> imgLoading = java.util.Collections.newSetFromMap(new java.util.concurrent.ConcurrentHashMap<String, Boolean>());
	public static android.graphics.Bitmap warnBitmap = null;
	public static android.graphics.Bitmap planeBitmap = null;
	public static volatile boolean imgScrolling = false;
	public static volatile int 代际 = 0;
	public static final java.util.Map<String, String> 公告映射 = new java.util.concurrent.ConcurrentHashMap<>();
	public static final java.util.concurrent.ExecutorService imgPool = java.util.concurrent.Executors.newFixedThreadPool(2);
	// 原生 RecyclerView 句柄（跨方法共享）
	public static androidx.recyclerview.widget.RecyclerView rv;
	public static PackAdapter packAdapter;
	public static androidx.recyclerview.widget.LinearLayoutManager rvLM;
	public static final java.util.ArrayList<Item> items = new java.util.ArrayList<>();
	public static boolean 渐显已播 = false;
	@end

	变量 默认清单地址 : 文本 = "https://gitee.com/anceer/yuyiankdo/raw/master/manifest.txt\nhttps://raw.giteeusercontent.com/jamdzt/war-thunder-moble-voice-packs/raw/master/manifest.txt"
	// 文件夹模式（方案B）：清单第5段填文件夹相对路径，按固定文件名拼 raw 直链
	变量 默认资源前缀 : 文本 = "https://gitee.com/anceer/yuyiankdo/raw/master/"
	变量 当前资源前缀 : 文本 = ""
	变量 清单地址 : 文本 = ""

@布局配置([[根布局=真,宽度=-1,高度=-1]])
	变量 空布局根 : 空布局
	@布局配置([[父布局=空布局根,宽度=-1,高度=-1,纵向布局=真]])
	变量 线性布局主 : 线性布局
	// 顶部导航：左返回 + 搜索框
	@布局配置([[父布局=线性布局主,宽度=-1,纵向布局=假,@下外边距="4dp",内边距="12dp"]])
	变量 线性布局_导航 : 线性布局
	@布局配置([[父布局=线性布局_导航,宽度="40dp",高度=-1]])
	变量 按钮_返回 : 按钮
	@布局配置([[父布局=线性布局_导航,宽度=0,高度=-1]])
	变量 编辑框1 : 编辑框
	// 底部加载进度条（一条线，到底且加载中时显示）
	@布局配置([[父布局=线性布局主,宽度=-1,高度="3dp"]])
	变量 进度条1 : 进度条
	// 状态提示
	@布局配置([[父布局=线性布局主,宽度=-1,@外边距="12dp"]])
	变量 文本框3 : 文本框
	// 悬浮重试圆按钮（右下角，@code 设定 FrameLayout 重力与边距）
	@布局配置([[父布局=空布局根,宽度="48dp",高度="48dp"]])
	变量 按钮3 : 按钮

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

		空布局根.背景颜色 = -15592682
		线性布局主.背景颜色 = -15592682

		线性布局_导航.权重(编辑框1, 1.0)

		编辑框1.背景颜色 = -15263457
		编辑框1.字体颜色 = -854793
		编辑框1.提示文本颜色 = -9735552
		编辑框1.内边距DP = 11
		编辑框1.单行输入 = 真
		编辑框1.提示文本 = 语言工具.长文("搜索语音包名称 / 简介", "搜尋語音包名稱／簡介", "Search pack name / intro")
		编辑框1.支持内容改变监听 = 真

		进度条1.可视 = 假
		进度条1.模糊进度 = 真

		按钮_返回.背景颜色 = -15592682
		按钮_返回.字体颜色 = -854793
		按钮_返回.字体大小 = 20
		按钮_返回.内边距DP = 0
		按钮_返回.对齐方式 = 对齐方式.居中
		按钮_返回.内容 = "‹"

		按钮3.字体颜色 = -1644050
		按钮3.字体大小 = 17
		按钮3.对齐方式 = 对齐方式.居中
		按钮3.内容 = "↻"

		文本框3.字体颜色 = -4603700
		文本框3.内容 = 语言工具.长文("正在加载在线清单…", "正在載入線上清單…", "Loading online manifest…")

		订阅事件()

		// 按钮按压回弹反馈
		挂按钮按压()
		// 按钮圆角背景（液态玻璃）
		挂圆角按钮()
		// 底部加载进度条（一条线，蓝红涌动）
		挂底部进度条()
		// 初始化原生 RecyclerView 列表
		初始化在线列表()

		// 入场动画：淡入
		变量 淡入 : 透明动画 = 透明动画.新建(0.0, 1.0)
		淡入.播放时间 = 300
		淡入.保持最终状态 = 真
		线性布局主.播放动画(淡入)

		拉取在线清单()
	结束 事件

	事件 在线窗口 : 被重新启动()
		// 从详情/下载页返回：按当前选中成员重绘列表，避免高亮停留在旧条目
		刷新在线列表(假)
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

	// ===== 原生 RecyclerView 初始化：挂到线性布局主（导航之下、进度条之上，权重撑满） =====
	方法 初始化在线列表()
		@code
		final android.app.Activity act = this;
		try {
			items.clear();
			渐显已播 = false;
			rv = new androidx.recyclerview.widget.RecyclerView(act);
			rvLM = new androidx.recyclerview.widget.LinearLayoutManager(act);
			rv.setLayoutManager(rvLM);
			rv.setOverScrollMode(android.view.View.OVER_SCROLL_NEVER);
			rv.setClipToPadding(false);
			int pad = #<像素操作.DP到PX>(12);
			rv.setPadding(pad, 0, pad, 0);
			android.widget.LinearLayout.LayoutParams rvLp = new android.widget.LinearLayout.LayoutParams(
				android.widget.ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f);
			((android.widget.LinearLayout) #线性布局主.getView()).addView(rv, 1, rvLp);
			packAdapter = new PackAdapter(act, items, new OnPick() {
				public void onPick(int pos) {
					#handlePick(pos);
				}
			}, new Runnable() {
				public void run() {
					if (rv != null) rv.post(new Runnable() {
						public void run() { 刷新进度条显隐(); }
					});
				}
			});
			rv.setAdapter(packAdapter);
			// 滚动状态：控制图片异步回填时机 + 底部进度条显隐
			rv.addOnScrollListener(new androidx.recyclerview.widget.RecyclerView.OnScrollListener() {
				public void onScrollStateChanged(androidx.recyclerview.widget.RecyclerView view, int state) {
					if (state == androidx.recyclerview.widget.RecyclerView.SCROLL_STATE_IDLE) {
						imgScrolling = false;
						刷新进度条显隐();
					} else {
						imgScrolling = true;
					}
				}
				public void onScrolled(androidx.recyclerview.widget.RecyclerView view, int dx, int dy) {
					刷新进度条显隐();
				}
			});
		} catch (Throwable t) {
			#<日志工具.记录>("初始化在线列表 异常：" + t.toString());
		}
		@end
	结束 方法

	// ===== 单击条目（由 Adapter 回调）：可见位置 → 原始下标，写共享数据并跳详情页 =====
	方法 handlePick(位置 : 整数)
		日志工具.记录("在线列表单击：可见位置=" + 位置)
		如果 位置 >= 0 且 位置 < 可见索引.长度 则
			变量 原始索引 : 整数 = 可见索引[位置].到整数()
			如果 原始索引 >= 0 且 原始索引 < 在线名称.长度 则
				已选索引 = 原始索引
				变量 显示名 : 文本 = 语言工具.多语(在线名称[原始索引])
				变量 显示简介 : 文本 = 语言工具.多语(在线简介[原始索引])
				已选名称 = 在线名称[原始索引]
				已选地址 = 在线地址[原始索引]
				共享数据.置文本("详情_包名", 显示名)
				共享数据.置文本("详情_简介", 显示简介)
				共享数据.置文本("详情_版本", 在线版本[原始索引])
				共享数据.置文本("详情_大小", 在线大小[原始索引])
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
				刷新在线列表(假)
				切换窗口(语音包详情窗口)
			结束 如果
		结束 如果
	结束 方法

	// ===== 后台拉取多条清单并合并解析（先到保留去重） =====
	方法 拉取在线清单()
		日志工具.记录("拉取清单：" + 清单地址)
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
		代际++;
		items.clear();
		渐显已播 = false;
		if (packAdapter != null) packAdapter.notifyDataSetChanged();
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
	方法 解析清单(清单文本 : 文本, 来源地址 : 文本)
		变量 行数组 : 文本[] = 清单文本.分割文本("\n")
		变量 本公告 : 文本 = ""
		循环(行数组 -> 行)
			变量 行内容 : 文本 = 行.删首尾空().替换("\r", "")
			如果 行内容.为空() == 假 且 行内容.取文本左边(1) != "#" 则
				如果 是否为公告行(行内容) 则
					变量 公告竖 : 整数 = 行内容.寻找文本("|")
					变量 公告一句 : 文本 = 行内容.取文本右边(公告竖 + 1).删首尾空()
					如果 公告一句.为空() 则
					否则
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

	// ===== 刷新在线列表（按关键词过滤；可见索引映射回全量条目；重建原生 items 快照） =====
	方法 刷新在线列表(播动画 : 逻辑型)
		可见索引.清空()
		@code
		items.clear();
		@end
		变量 关键词 : 文本 = 编辑框1.内容.删首尾空().到小写()
		循环(i, 0, 在线名称.长度)
			变量 原名 : 文本 = 语言工具.多语(在线名称[i]) + " " + 语言工具.多语(在线简介[i])
			变量 匹配串 : 文本 = 原名.到小写()
			如果 关键词.为空() 或 匹配串.寻找文本(关键词) >= 0 则
				可见索引.添加成员(i.到文本())
				@code
				Item it = new Item();
				it.fullIndex = #i;
				it.name = #<语言工具.多语>(#在线名称.get(#i));
				it.intro = #<语言工具.多语>(#在线简介.get(#i));
				it.version = #在线版本.get(#i);
				it.size = #在线大小.get(#i);
				it.imgUrl = #在线图片.get(#i);
				it.selected = (#i == #已选索引);
				items.add(it);
				@end
			结束 如果
		结束 循环
		// 空态提示条目
		如果 可见索引.长度 <= 0 则
			如果 关键词.为空() 则
				变量 _E2 : 文本 = 语言工具.长文("（清单暂无语音包，或加载失败，可点「重试加载清单」）", "（清單暫無語音包，或載入失敗，可點「重試載入清單」）", "(No packs in the manifest, or loading failed; tap Retry loading manifest)")
				@code
				Item empty = new Item();
				empty.isEmpty = true;
				empty.emptyText = #_E2;
				items.add(empty);
				@end
			否则
				变量 _E3 : 文本 = 语言工具.长文("（没有匹配", "（沒有符合", "(No packs matching") + 编辑框1.内容.删首尾空() + 语言工具.长文("的语音包）", "的語音包）", ")")
				@code
				Item empty = new Item();
				empty.isEmpty = true;
				empty.emptyText = #_E3;
				items.add(empty);
				@end
			结束 如果
		结束 如果
		@code
		if (packAdapter != null) packAdapter.notifyDataSetChanged();
		@end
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

	// ===== 悬浮重试圆按钮：圆形 OVAL，定位右下角 =====
	方法 挂圆角按钮()
		@code
		android.view.View fab = #按钮3.getView();
		if (fab == null) return;
		android.widget.FrameLayout root = #空布局根.getView();
		int size = #<像素操作.DP到PX>(48);
		int margin = #<像素操作.DP到PX>(20);
		android.graphics.drawable.GradientDrawable gd = new android.graphics.drawable.GradientDrawable();
		gd.setShape(android.graphics.drawable.GradientDrawable.OVAL);
		gd.setColor(-14013132);
		gd.setStroke(#<像素操作.DP到PX>(1), 0x12FFFFFF);
		fab.setBackground(gd);
		fab.setElevation(#<像素操作.DP到PX>(6));
		if (root != null) {
			android.widget.FrameLayout.LayoutParams lp = new android.widget.FrameLayout.LayoutParams(size, size);
			lp.gravity = android.view.Gravity.END | android.view.Gravity.BOTTOM;
			lp.rightMargin = margin;
			lp.bottomMargin = margin;
			fab.setLayoutParams(lp);
		}
		@end
	结束 方法

	// ===== 底部加载进度条：一条线，蓝红涌动 =====
	方法 挂底部进度条()
		@code
		android.widget.ProgressBar pb = #进度条1.getView();
		if (pb == null) return;
		android.graphics.drawable.GradientDrawable fg = new android.graphics.drawable.GradientDrawable(
			android.graphics.drawable.GradientDrawable.Orientation.LEFT_RIGHT,
			new int[]{0xFF3B82C4, 0xFFFF5252, 0xFF3B82C4});
		fg.setShape(android.graphics.drawable.GradientDrawable.RECTANGLE);
		pb.setIndeterminateDrawable(fg);
		pb.setVisibility(android.view.View.GONE);
		@end
	结束 方法

	// ===== 进度条显隐：到底部且仍在加载时显示，离开底部即隐藏；后台继续加载 =====
	方法 刷新进度条显隐()
		@code
		try {
			android.widget.ProgressBar pb = #进度条1.getView();
			if (pb == null || rv == null) return;
			boolean loading = #进行中 || !imgLoading.isEmpty();
			boolean atBottom = !rv.canScrollVertically(1);
			pb.setVisibility((loading && atBottom) ? android.view.View.VISIBLE : android.view.View.GONE);
		} catch (Throwable t) {
			#<日志工具.记录>("进度条显隐 异常：" + t.toString());
		}
		@end
	结束 方法

	// ===== 在线列表条目从上到下逐条渐显（仅首次挂载时播放，复用不重播） =====
	方法 在线条目渐显()
		@code
		if (渐显已播) return;
		if (rv == null) return;
		final int pad = #<像素操作.DP到PX>(18);
		final android.view.animation.DecelerateInterpolator decel = new android.view.animation.DecelerateInterpolator();
		final int gap = 110;
		final int dur = 300;
		rv.postDelayed(new Runnable() {
			public void run() {
				if (渐显已播) return;
				int n = rv.getChildCount();
				for (int i = 0; i < n; i++) {
					final android.view.View v = rv.getChildAt(i);
					if (v == null) continue;
					v.setAlpha(0f);
					v.setTranslationY((float) pad);
					final long delay = Math.min(i, 8) * gap;
					v.animate().alpha(1f).translationY(0f)
						.setInterpolator(decel).setDuration(dur).setStartDelay(delay).start();
				}
				渐显已播 = true;
			}
		}, 80);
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

	// ===== 补零两位：卷号 1→"01"，保证 part 文件排序与合并顺序一致 =====
	方法 补零两位(数 : 整数) : 文本
		如果 数 < 10 则
			返回 "0" + 数.到文本()
		结束 如果
		返回 数.到文本()
	结束 方法

@code
// ===== 条目数据快照 =====
static class Item {
	public String name = "";
	public String intro = "";
	public String version = "";
	public String size = "";
	public String imgUrl = "";
	public String emptyText = "";
	public int fullIndex = -1;
	public boolean selected = false;
	public boolean isEmpty = false;
}

// ===== 条目单击回调 =====
static interface OnPick {
	void onPick(int pos);
}

// ===== RecyclerView 适配器 =====
static class PackAdapter extends androidx.recyclerview.widget.RecyclerView.Adapter<PackVH> {
	final android.content.Context ctx;
	final java.util.ArrayList<Item> list;
	final OnPick pick;
	final Runnable afterLoad;
	final int thumb;
	final float padL;
	final float padV;
	final float radius;
	final float thumbRadius;
	final float thumbPad;

	public PackAdapter(android.content.Context c, java.util.ArrayList<Item> l, OnPick p, Runnable after) {
		ctx = c; list = l; pick = p; afterLoad = after;
		float d = c.getResources().getDisplayMetrics().density;
		thumb = (int) (56 * d);
		padL = 12 * d; padV = 14 * d; radius = 12 * d;
		thumbRadius = 10 * d; thumbPad = 10 * d;
	}

	public int getItemCount() { return list == null ? 0 : list.size(); }

	public PackVH onCreateViewHolder(android.view.ViewGroup parent, int viewType) {
		android.widget.LinearLayout card = new android.widget.LinearLayout(ctx);
		card.setOrientation(android.widget.LinearLayout.HORIZONTAL);
		card.setGravity(android.view.Gravity.START | android.view.Gravity.CENTER_VERTICAL);
		int pad = (int) padV;
		card.setPadding((int) padL, pad, (int) padL, pad);
		android.widget.LinearLayout.LayoutParams cardLp = new android.widget.LinearLayout.LayoutParams(
			android.widget.ViewGroup.LayoutParams.MATCH_PARENT, android.widget.ViewGroup.LayoutParams.WRAP_CONTENT);
		cardLp.bottomMargin = (int) (10 * ctx.getResources().getDisplayMetrics().density);
		card.setLayoutParams(cardLp);

		android.widget.ImageView thumb = new android.widget.ImageView(ctx);
		thumb.setScaleType(android.widget.ImageView.ScaleType.CENTER_CROP);
		android.widget.LinearLayout.LayoutParams thumbLp = new android.widget.LinearLayout.LayoutParams(this.thumb, this.thumb);
		thumbLp.rightMargin = (int) thumbPad;
		thumb.setLayoutParams(thumbLp);
		card.addView(thumb);

		android.widget.LinearLayout col = new android.widget.LinearLayout(ctx);
		col.setOrientation(android.widget.LinearLayout.VERTICAL);
		android.widget.LinearLayout.LayoutParams colLp = new android.widget.LinearLayout.LayoutParams(0,
			android.widget.ViewGroup.LayoutParams.WRAP_CONTENT, 1f);
		col.setLayoutParams(colLp);
		android.widget.TextView title = new android.widget.TextView(ctx);
		title.setMaxLines(2);
		android.widget.TextView intro = new android.widget.TextView(ctx);
		intro.setMaxLines(3);
		col.addView(title);
		col.addView(intro);
		card.addView(col);

		android.widget.TextView empty = new android.widget.TextView(ctx);
		empty.setGravity(android.view.Gravity.CENTER);
		empty.setPadding((int) padL, (int) padV, (int) padL, (int) padV);
		empty.setVisibility(android.view.View.GONE);
		card.addView(empty);

		return new PackVH(card, thumb, col, title, intro, empty);
	}

	public void onBindViewHolder(PackVH h, int position) {
		final Item it = list.get(position);
		h.pos = position;
		if (it.isEmpty) {
			h.card.setVisibility(android.view.View.VISIBLE);
			h.thumb.setVisibility(android.view.View.GONE);
			h.col.setVisibility(android.view.View.GONE);
			h.empty.setVisibility(android.view.View.VISIBLE);
			h.empty.setText(it.emptyText);
			h.empty.setTextColor(-1643792);
			return;
		}
		h.card.setVisibility(android.view.View.VISIBLE);
		h.thumb.setVisibility(android.view.View.VISIBLE);
		h.col.setVisibility(android.view.View.VISIBLE);
		h.empty.setVisibility(android.view.View.GONE);

		// 标题：名称 + 版本 + 大小
		String titleText = it.name;
		if (it.version != null && !it.version.isEmpty() && !it.version.equals("-")) titleText = titleText + "  " + it.version;
		if (it.size != null && !it.size.isEmpty()) titleText = titleText + "  " + it.size;
		h.title.setText(titleText);
		h.intro.setText(it.intro);

		// 选中 / 未选中配色
		int cardBg = it.selected ? -13058568 : -14802906;
		android.graphics.drawable.GradientDrawable gd = new android.graphics.drawable.GradientDrawable();
		gd.setShape(android.graphics.drawable.GradientDrawable.RECTANGLE);
		gd.setCornerRadius(radius);
		gd.setColor(cardBg);
		h.card.setBackground(gd);
		h.title.setTextColor(it.selected ? -16051688 : -854793);
		h.title.setTextSize(15);
		h.title.setTypeface(android.graphics.Typeface.DEFAULT_BOLD);
		h.intro.setTextColor(it.selected ? -17280576 : -1643792);
		h.intro.setTextSize(12);

		bindThumb(h, it);

		h.itemView.setOnClickListener(new android.view.View.OnClickListener() {
			public void onClick(android.view.View v) {
				if (pick != null) pick.onPick(h.getAdapterPosition());
			}
		});
	}

	// 缩略图：缓存命中同步挂；未命中挂占位并提交线程下载，回调校验位置/url/代际
	private void bindThumb(final PackVH h, final Item it) {
		final String url = it.imgUrl == null ? "" : it.imgUrl;
		ensurePlaceholders();
		android.graphics.Bitmap cached = imgCache.get(url);
		if (cached != null) {
			setThumb(h, cached);
			return;
		}
		if (url.isEmpty() || url.equals("-")) {
			if (warnBitmap != null) setThumb(h, warnBitmap);
			return;
		}
		if (planeBitmap != null) setThumb(h, planeBitmap);
		if (imgScrolling || imgLoading.contains(url)) return;
		imgLoading.add(url);
		imgPool.execute(new Runnable() {
			public void run() {
				android.graphics.Bitmap bm = null;
				String err = "";
				try {
					java.io.ByteArrayOutputStream bos = new java.io.ByteArrayOutputStream();
					String cur = url;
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
					if (!ok) throw new Exception("图片下载失败 code=" + lastCode);
					byte[] raw = bos.toByteArray();
					android.graphics.BitmapFactory.Options o = new android.graphics.BitmapFactory.Options();
					o.inJustDecodeBounds = true;
					android.graphics.BitmapFactory.decodeByteArray(raw, 0, raw.length, o);
					int maxSide = Math.max(o.outWidth, o.outHeight);
					o.inJustDecodeBounds = false;
					o.inSampleSize = maxSide > 256 ? Math.max(1, maxSide / 256) : 1;
					bm = android.graphics.BitmapFactory.decodeByteArray(raw, 0, raw.length, o);
				} catch (Exception e) {
					err = e.toString(); bm = null;
				}
				final int gen = 代际;
				final android.graphics.Bitmap result = bm;
				imgLoading.remove(url);
				if (result != null) ImgCache.put(url, result, imgCache);
				h.itemView.post(new Runnable() {
					public void run() {
						if (代际 != gen) return;
						if (h.getAdapterPosition() != h.pos) return;
						if (!url.equals(it.imgUrl)) return;
						if (result == null) {
							if (warnBitmap != null) setThumb(h, warnBitmap);
							return;
						}
						setThumb(h, result);
					}
				});
				if (afterLoad != null) afterLoad.run();
			}
		});
	}

	private void setThumb(PackVH h, android.graphics.Bitmap bm) {
		if (bm == null) return;
		android.graphics.drawable.BitmapDrawable db = new android.graphics.drawable.BitmapDrawable(ctx.getResources(), bm);
		db.setBounds(0, 0, thumb, thumb);
		h.thumb.setImageDrawable(db);
	}

	private void ensurePlaceholders() {
		if (warnBitmap == null) {
			try {
				byte[] wRaw = android.util.Base64.decode(#<警告感叹号嵌图.取数据>(), android.util.Base64.DEFAULT);
				warnBitmap = android.graphics.BitmapFactory.decodeByteArray(wRaw, 0, wRaw.length);
			} catch (Exception ex) { #<日志工具.记录>("在线窗口.t 异常：" + ex.toString()); }
		}
		if (planeBitmap == null) {
			try {
				byte[] pRaw = android.util.Base64.decode(#<纸飞机嵌图.取数据>(), android.util.Base64.DEFAULT);
				planeBitmap = android.graphics.BitmapFactory.decodeByteArray(pRaw, 0, pRaw.length);
			} catch (Exception ex) { #<日志工具.记录>("在线窗口.t 异常：" + ex.toString()); }
		}
	}

	}

// ===== ViewHolder =====
static class PackVH extends androidx.recyclerview.widget.RecyclerView.ViewHolder {
	public final android.widget.LinearLayout card;
	public final android.widget.ImageView thumb;
	public final android.widget.LinearLayout col;
	public final android.widget.TextView title;
	public final android.widget.TextView intro;
	public final android.widget.TextView empty;
	public int pos = -1;
	public PackVH(android.view.View itemView, android.widget.ImageView t, android.widget.LinearLayout c,
			android.widget.TextView ti, android.widget.TextView in, android.widget.TextView e) {
		super(itemView);
		card = (android.widget.LinearLayout) itemView;
		thumb = t; col = c; title = ti; intro = in; empty = e;
	}
}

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
结束 类
