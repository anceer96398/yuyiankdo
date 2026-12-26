/*
	语音包替换器 v4 —— 主页面（启动窗口）· 深色暗夜 UI
	页面划分：
	- 本窗口（主页面）：语音包信息展示、音频列表、单击试听、扫描查看、手动同名覆盖替换、状态提示。
	- 设置统一在侧滑抽屉中完成（母目录 / 目标目录 / 清单地址 / 开关 / 选包）。
	- 在线窗口：拉取在线清单、下载语音包 zip 并解压到母目录。

	扫描规则：
	1. 母目录下只收录「叶子包」——子文件夹内不再含其他文件夹、只含文件；包名 = 子目录名；根下散落文件不纳入。
	2. 解析各包 TXT 信息（键:值 / 键=值，兜底原样展示）。
	3. 列表展示音频文件（包名 / 文件名 / 大小），单击试听（.mp3 可直接播放；.bank 若为容器格式可能无法解码）。
	4. 各包 .bank 按同名复制覆盖到游戏语音目标目录（v1 不备份）；.mp3 仅试听，不参与替换。

	配色规范（深色暗夜）：
	- 页面背景 -15592682；卡片 -14802906；主文字 -854793；次要文字 -4603700；正文 -1643792。
	- 主按钮 青蓝底 -13058568 + 深色字；次按钮 深灰底 -14013132 + 浅灰字。

	界面规则：
	- 可视化组件用 @布局配置([[...]]) 注解声明父子关系与尺寸，框架自动建树。
	- 布局块内注解与变量逐行相邻，不插空行、不插注释。
	- 非可视化对象（播放器）在 @code 块里 new #<类>() 创建。
*/

@外部依赖库("api-13.1.5.aar")
@外部依赖库("provider-13.1.5.aar")
@外部依赖库("aidl-13.1.5.aar")
@外部依赖库("shared-13.1.5.aar")
@导入Java("rikka.shizuku.Shizuku")
@导入Java("moe.shizuku.server.IShizukuService")
@导入Java("moe.shizuku.server.IRemoteProcess")
@附加权限(安卓权限.文件权限_读取)
@附加权限(安卓权限.文件权限_写入)
@附加权限(安卓权限.管理外部文件权限)
@附加权限(安卓权限.网络权限)
@附加权限("moe.shizuku.manager.permission.API_V23")
@附加权限("android.permission.RECEIVE_BOOT_COMPLETED")
@附加清单([[
<provider
	android:name="rikka.shizuku.ShizukuProvider"
	android:authorities="anceer.yuyinbaotihuanqi.v40.shizuku"
	android:multiprocess="false"
	android:enabled="true"
	android:exported="true"
	android:permission="android.permission.INTERACT_ACROSS_USERS_FULL" />
<receiver
	android:name=".BootReceiver"
	android:enabled="true"
	android:exported="true">
	<intent-filter>
		<action android:name="android.intent.action.BOOT_COMPLETED" />
		<action android:name="android.intent.action.QUICKBOOT_POWERON" />
	</intent-filter>
</receiver>
]])
类 启动窗口 : 窗口

	@布局配置([[根布局=真,宽度=-1,高度=-1]])
	变量 空布局根 : 空布局
	@布局配置([[父布局=空布局根,宽度=-1,高度=-1,纵向布局=真]])
	变量 线性布局根 : 线性布局
	@布局配置([[父布局=线性布局根,宽度=-1,高度DP=54,纵向布局=假]])
	变量 线性布局顶栏 : 线性布局
	@布局配置([[父布局=线性布局顶栏,宽度="52dp",高度=-1]])
	变量 按钮1 : 线性布局
	@布局配置([[父布局=按钮1,宽度="24dp",高度="24dp"]])
	变量 画板_菜单 : 画板
	@布局配置([[父布局=线性布局顶栏,宽度=0,高度=-1]])
	变量 文本框_顶栏标题 : 文本框
	@布局配置([[父布局=线性布局顶栏,宽度="52dp",高度=-1]])
	变量 按钮_下载 : 线性布局
	@布局配置([[父布局=按钮_下载,宽度="24dp",高度="24dp"]])
	变量 画板_下载 : 画板
	@布局配置([[父布局=线性布局根,宽度=-1,高度=0]])
	变量 分页布局1 : 分页布局
	@布局配置([[父布局=分页布局1,宽度=-1,高度=-1]])
	变量 滚动布局1 : 滚动布局
	@布局配置([[父布局=滚动布局1,宽度=-1,纵向布局=真,内边距="16dp"]])
	变量 线性布局1 : 线性布局
	@布局配置([[父布局=线性布局1,宽度=-1,纵向布局=真,内边距="14dp",@外边距="8dp"]])
	变量 卡片替换 : 线性布局
	@布局配置([[父布局=卡片替换,宽度=-1,纵向布局=真]])
	变量 线性布局替换 : 线性布局
	@布局配置([[父布局=线性布局替换,宽度=-1]])
	变量 文本框替换标题 : 文本框
	@布局配置([[父布局=线性布局替换,宽度=-1,@外边距="10dp"]])
	变量 按钮3 : 按钮
	@布局配置([[父布局=线性布局替换,宽度=-1,@上外边距="6dp"]])
	变量 进度条1 : 进度条
	@布局配置([[父布局=线性布局替换,宽度=-1,@上外边距="6dp"]])
	变量 文本框5 : 文本框
	@布局配置([[父布局=卡片替换,宽度=-1,高度DP=1,@上外边距="16dp"]])
	变量 布局_替换分隔线 : 线性布局
	@布局配置([[父布局=卡片替换,宽度=-1,内边距="0dp",@上外边距="12dp"]])
	变量 卡片2 : 线性布局
	@布局配置([[父布局=卡片2,宽度=-1,纵向布局=真]])
	变量 线性布局3 : 线性布局
	@布局配置([[父布局=线性布局3,宽度=-1]])
	变量 文本框4 : 文本框
	@布局配置([[父布局=线性布局3,宽度=-1,@下外边距="8dp"]])
	变量 文本框2 : 文本框
	@布局配置([[父布局=线性布局3,宽度=-1,@外边距="6dp"]])
	变量 编辑框1 : 编辑框
	@布局配置([[父布局=线性布局3,宽度=-1,@外边距="6dp"]])
	变量 按钮2 : 按钮
	@布局配置([[父布局=线性布局3,宽度=-1,@外边距="6dp"]])
	变量 文本列表框1 : 文本列表框
	@布局配置([[父布局=线性布局3,宽度=-1,@上外边距="8dp"]])
	变量 文本框3 : 文本框
	@布局配置([[父布局=线性布局3,宽度=-1,@上外边距="8dp"]])
	变量 按钮10 : 按钮
	@布局配置([[父布局=线性布局3,宽度=-1,@上外边距="8dp"]])
	变量 按钮8 : 按钮

	@布局配置([[父布局=分页布局1,宽度=-1,高度=-1]])
	变量 滚动布局3 : 滚动布局
	@布局配置([[父布局=滚动布局3,宽度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局页更多 : 线性布局
	@布局配置([[父布局=线性布局页更多,宽度=-1,内边距="14dp",@外边距="8dp"]])
	变量 卡片更多 : 线性布局
	@布局配置([[父布局=卡片更多,宽度=-1,纵向布局=真]])
	变量 线性布局更多 : 线性布局
	@布局配置([[父布局=线性布局更多,宽度=-1]])
	变量 文本框更多标题 : 文本框
	@布局配置([[父布局=线性布局更多,宽度=-1,@外边距="6dp"]])
	变量 按钮6 : 按钮
	@布局配置([[父布局=线性布局更多,宽度=-1,@外边距="6dp"]])
	变量 按钮7 : 按钮
	@布局配置([[父布局=空布局根,宽度=-1,高度=-1]])
	变量 线性布局_抽屉遮罩 : 线性布局
	@布局配置([[父布局=线性布局_抽屉遮罩,宽度="280dp",高度=-1,纵向布局=真]])
	变量 线性布局_抽屉 : 线性布局
	@布局配置([[父布局=线性布局_抽屉,宽度=-1,@上外边距="10dp",@下外边距="6dp",内边距="16dp"]])
	变量 线性布局_抽屉头部 : 线性布局
	@布局配置([[父布局=线性布局_抽屉头部,宽度="44dp",高度="44dp"]])
	变量 图片框_抽屉头像 : 图片框
	@布局配置([[父布局=线性布局_抽屉头部,宽度="12dp",高度=1]])
	变量 布局_头像间隔 : 线性布局
	@布局配置([[父布局=线性布局_抽屉头部,宽度=-2,高度=-2,纵向布局=真]])
	变量 线性布局_头部文字 : 线性布局
	@布局配置([[父布局=线性布局_头部文字,宽度=-1,高度=-2]])
	变量 文本框_抽屉标题 : 文本框
	@布局配置([[父布局=线性布局_头部文字,宽度=-1,高度=-2,@上外边距="4dp"]])
	变量 文本框_抽屉随机语 : 文本框
	@布局配置([[父布局=线性布局_抽屉,宽度=-1,高度DP=1]])
	变量 布局_抽屉线 : 线性布局
	@布局配置([[父布局=线性布局_抽屉,宽度=-1,高度=0]])
	变量 滚动布局_抽屉 : 滚动布局
	@布局配置([[父布局=滚动布局_抽屉,宽度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局_抽屉表单 : 线性布局
	@布局配置([[父布局=线性布局_抽屉表单,宽度=-1]])
	变量 文本框_抽屉标签1 : 文本框
	@布局配置([[父布局=线性布局_抽屉表单,宽度=-1,@外边距="6dp"]])
	变量 编辑框_抽屉母 : 编辑框
	@布局配置([[父布局=线性布局_抽屉表单,宽度=-1,@上外边距="10dp"]])
	变量 文本框_抽屉标签2 : 文本框
	@布局配置([[父布局=线性布局_抽屉表单,宽度=-1,@外边距="6dp"]])
	变量 编辑框_抽屉目标 : 编辑框
	@布局配置([[父布局=线性布局_抽屉表单,宽度=-1,@上外边距="12dp"]])
	变量 按钮_抽屉界面语言 : 按钮
	@布局配置([[父布局=线性布局_抽屉表单,宽度=-1,@上外边距="6dp"]])
	变量 多选框_抽屉自动 : 多选框
	@布局配置([[父布局=线性布局_抽屉表单,宽度=-1]])
	变量 多选框_抽屉备份 : 多选框
	@布局配置([[父布局=线性布局_抽屉表单,宽度=-1,@上外边距="4dp"]])
	变量 多选框_抽屉守护 : 多选框
	@布局配置([[父布局=线性布局_抽屉表单,宽度=-1,@上外边距="10dp"]])
	变量 按钮_抽屉选包 : 按钮
	@布局配置([[父布局=线性布局_抽屉表单,宽度=-1,高度DP=1,@上外边距="12dp"]])
	变量 布局_抽屉线2 : 线性布局

	// ===== 高级分组（按钮标题，置于关于上方；点击展开/收起内容） =====
	@布局配置([[父布局=线性布局_抽屉表单,宽度=-1,@上外边距="14dp"]])
	变量 按钮_抽屉高级 : 按钮
	@布局配置([[父布局=线性布局_抽屉表单,宽度=-1,纵向布局=真]])
	变量 线性布局_抽屉高级组 : 线性布局
	@布局配置([[父布局=线性布局_抽屉高级组,宽度=-1,@上外边距="10dp"]])
	变量 文本框_抽屉标签3 : 文本框
	@布局配置([[父布局=线性布局_抽屉高级组,宽度=-1,@外边距="6dp"]])
	变量 按钮_抽屉清单 : 按钮
	@布局配置([[父布局=线性布局_抽屉高级组,宽度=-1,@上外边距="4dp"]])
	变量 文本框_抽屉安全提示 : 文本框
	@布局配置([[父布局=线性布局_抽屉高级组,宽度=-1,@上外边距="10dp"]])
	变量 按钮_抽屉权限 : 按钮
	@布局配置([[父布局=线性布局_抽屉高级组,宽度=-1,@上外边距="10dp"]])
	变量 文本框_抽屉标签重试 : 文本框
	@布局配置([[父布局=线性布局_抽屉高级组,宽度=-1,@外边距="6dp"]])
	变量 编辑框_抽屉重试 : 编辑框
	@布局配置([[父布局=线性布局_抽屉高级组,宽度=-1,@上外边距="10dp"]])
	变量 文本框_抽屉标签超时 : 文本框
	@布局配置([[父布局=线性布局_抽屉高级组,宽度=-1,@外边距="6dp"]])
	变量 编辑框_抽屉超时 : 编辑框
	@布局配置([[父布局=线性布局_抽屉高级组,宽度=-1,@上外边距="10dp"]])
	变量 按钮_抽屉寻目录 : 按钮
	@布局配置([[父布局=线性布局_抽屉高级组,宽度=-1,@上外边距="10dp"]])
	变量 按钮_抽屉重置 : 按钮

	@布局配置([[父布局=线性布局_抽屉表单,宽度=-1,@上外边距="10dp"]])
	变量 按钮_抽屉关于 : 按钮
	@布局配置([[父布局=线性布局_抽屉表单,宽度=-1,@上外边距="10dp"]])
	变量 按钮_抽屉教程 : 按钮

	// ===== 首次启动设置页（仅本设备第一次打开时出现，用于定位游戏目录） =====
	@布局配置([[父布局=空布局根,宽度=-1,高度=-1,纵向布局=真,内边距="28dp"]])
	变量 线性布局_启动页 : 线性布局
	@布局配置([[父布局=线性布局_启动页,宽度=-1,高度=0]])
	变量 布局_启动占位1 : 线性布局
	@布局配置([[父布局=线性布局_启动页,宽度="96dp",高度="96dp"]])
	变量 图片框_启动LOGO : 图片框
	@布局配置([[父布局=线性布局_启动页,宽度=-1,@上外边距="8dp"]])
	变量 文本框_启动名 : 文本框
	@布局配置([[父布局=线性布局_启动页,宽度=-1,@上外边距="6dp"]])
	变量 文本框_启动版 : 文本框
	@布局配置([[父布局=线性布局_启动页,宽度=-1,@上外边距="24dp"]])
	变量 文本框_启动标题 : 文本框
	@布局配置([[父布局=线性布局_启动页,宽度=-1,@上外边距="8dp"]])
	变量 文本框_启动说明 : 文本框
	@布局配置([[父布局=线性布局_启动页,宽度=-1,@上外边距="10dp"]])
	变量 文本框_启动状态 : 文本框
	@布局配置([[父布局=线性布局_启动页,宽度=-1,@上外边距="18dp"]])
	变量 文本框_启动尾注 : 文本框
	@布局配置([[父布局=线性布局_启动页,宽度=-1,高度=0]])
	变量 布局_启动占位2 : 线性布局

	@布局配置([[父布局=线性布局根,宽度=-1,高度DP=1]])
	变量 布局底部分隔线 : 线性布局
	@布局配置([[父布局=线性布局根,宽度=-1,高度DP=58,纵向布局=假]])
	变量 线性布局底部 : 线性布局
	@布局配置([[父布局=线性布局底部,宽度=0,高度=-1,纵向布局=真]])
	变量 线性布局_页1 : 线性布局
	@布局配置([[父布局=线性布局_页1,宽度="24dp",高度="24dp",@上外边距="6dp"]])
	变量 画板_页1图标 : 画板
	@布局配置([[父布局=线性布局_页1,宽度=-1,高度=-2]])
	变量 文本框_页1标题 : 文本框
	@布局配置([[父布局=线性布局_页1,宽度="16dp",高度="3dp"]])
	变量 布局_页1指示 : 线性布局
	@布局配置([[父布局=线性布局底部,宽度=0,高度=-1,纵向布局=真]])
	变量 线性布局_页3 : 线性布局
	@布局配置([[父布局=线性布局_页3,宽度="24dp",高度="24dp",@上外边距="6dp"]])
	变量 画板_页3图标 : 画板
	@布局配置([[父布局=线性布局_页3,宽度=-1,高度=-2]])
	变量 文本框_页3标题 : 文本框
	@布局配置([[父布局=线性布局_页3,宽度="16dp",高度="3dp"]])
	变量 布局_页3指示 : 线性布局

	// ===== 包级数据（每个叶子语音包一条，列表按包聚合） =====
	变量 包名集合 : 文本集合
	变量 包目录集合 : 文本集合
	变量 包信息集合 : 文本集合
	变量 包试听路径 : 文本集合
	变量 包试听后缀 : 文本集合
	变量 可见索引 : 文本集合
	变量 已选包索引 : 整数 = -1
	变量 包数 : 整数 = 0
	变量 信息汇总 : 文本 = ""
	变量 播放器 : 音乐播放器

	// ===== 操作防抖与失败清单 =====
	变量 进行中 : 逻辑型 = 假
	变量 失败清单 : 文本集合
	变量 上次复制失败原因 : 文本 = ""
	变量 替换总数 : 整数 = 0
	变量 已替换数 : 整数 = 0
	变量 备份根目录 : 文本 = "/storage/emulated/0/VoicePackReplacer/backup"


	// ===== 版本更新检查 =====
	变量 当前版本 : 文本 = "6.7"
	变量 版本检查地址 : 文本 = "https://gitee.com/anceer/yuyiankdo/raw/master/version.txt"
	变量 最新版本 : 文本 = ""
	变量 更新内容 : 文本 = ""
	变量 更新地址 : 文本 = ""

	// ===== 默认目录（设置页留空时回退使用） =====
	变量 守护已启动 : 逻辑型 = 假
	变量 启动初始化完成 : 逻辑型 = 假
	变量 高级展开 : 逻辑型 = 假
	变量 色_替换图标 : 整数 = -4603700
	变量 色_功能图标 : 整数 = -4603700
	变量 色_顶栏图标 : 整数 = -854793
	变量 首次找到目录 : 文本 = ""
	变量 当前语言 : 文本 = "English"
	变量 默认母目录 : 文本 = "/storage/emulated/0/VoicePackReplacer/packs"
	变量 默认目标目录 : 文本 = "/storage/emulated/0/Android/data/com.gaijingames.wtm/files/sound"

	事件 启动窗口 : 被重新启动()
		// 提前挂载全局异常捕获：覆盖早于「创建完毕」触发的崩溃，避免漏写崩溃栈
		@code
		Thread.setDefaultUncaughtExceptionHandler(new Thread.UncaughtExceptionHandler() {
			public void uncaughtException(Thread t, Throwable e) {
				try {
					java.io.StringWriter sw = new java.io.StringWriter();
					java.io.PrintWriter pw = new java.io.PrintWriter(sw);
					e.printStackTrace(pw);
					#<日志工具.记录>("未捕获崩溃：" + sw.toString());
				} catch (Throwable ignored) {
					#<日志工具.记录>("启动窗口.t 异常：" + ignored.toString()); }
			}
		});
		@end
		// 用户在授权页主动退出：不再弹回授权页，直接结束窗口
		如果 共享数据.取文本("主动退出", "假") == "真" 则
			共享数据.置文本("主动退出", "假")
			日志工具.记录("用户已主动退出，结束窗口")
			@code
			try {
				finishAffinity();
			} catch (Throwable t) {
				#<日志工具.记录>("启动窗口.t 异常：" + t.toString());
				finish();
			}
			@end
			返回
		结束 如果
		// 从语言窗口/其它窗口返回：重新读取界面语言并重绘
		载入界面语言()
		刷新界面语言按钮()
		刷新包数文字()
		// 已去除授权闸门：不再强制跳转权限引导页，直接进入主界面（权限不足时在使用环节按需申请）
		// 从其它窗口返回时补跑首次启动流程（仅第一次）
		如果 启动初始化完成 == 假 则
			启动初始化完成 = 真
			启动自动替换()
			如果 共享数据.取文本("守护开关", "假") == "真" 则
				本对象.启动服务(自检守护)
				守护已启动 = 真
			结束 如果
			如果 共享数据.取文本("首次设置完成", "假") == "真" 则
				线性布局_启动页.可视 = 假
			否则
				显示启动页()
				执行首次自动设置()
			结束 如果
			载入启动图()
			执行扫描()
			如果 共享数据.取文本("教程已看", "假") != "真" 则
				共享数据.置文本("教程已看", "真")
				切换窗口(教程窗口)
			否则
				检查版本公告()
				检查远程弹窗()
				检查更新()
			结束 如果
		结束 如果
		// 从导入/在线/语言等窗口返回后自动重扫，无需手动点扫描
		如果 进行中 == 假 则
			执行扫描()
		结束 如果
	结束 事件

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
			#<日志工具.记录>("启动窗口 异常：" + t.toString());
		}
		@end
	结束 方法

	事件 启动窗口 : 创建完毕()
		// 全局未捕获异常落盘：崩溃前把栈写进 app.log，便于定位闪退点
		@code
		Thread.setDefaultUncaughtExceptionHandler(new Thread.UncaughtExceptionHandler() {
			public void uncaughtException(Thread t, Throwable e) {
				try {
					java.io.StringWriter sw = new java.io.StringWriter();
					java.io.PrintWriter pw = new java.io.PrintWriter(sw);
					e.printStackTrace(pw);
					#<日志工具.记录>("未捕获崩溃：" + sw.toString());
				} catch (Throwable ignored) {
					#<日志工具.记录>("启动窗口.t 异常：" + ignored.toString()); }
			}
		});
		@end
		日志工具.记录("========== 会话开始 v" + 当前版本 + " ==========")
		日志工具.记录("设备：" + 日志工具.设备信息())
		日志工具.记录("启动应用 v" + 当前版本)
		申请所需权限()
		共享数据.初始化(本对象, "语音包替换器")
		共享数据.置文本("主动退出", "假")
		文本框_抽屉随机语.字体大小 = 11
		文本框_抽屉随机语.字体颜色 = -1721011584
		文本框_抽屉随机语.对齐方式 = 对齐方式.靠左对齐
		文本框_抽屉随机语.内容 = ""
		刷新随机语()
		// ===== v4.5：旧中文目录 → 英文目录（一次性迁移，失败不影响启动） =====
		@code
			try {
				java.io.File oldRoot = new java.io.File("/storage/emulated/0/语音包替换器");
				java.io.File newRoot = new java.io.File("/storage/emulated/0/VoicePackReplacer");
				if (oldRoot.exists()) {
					newRoot.mkdirs();
					String[][] subs = {{"语音包", "packs"}, {"备份", "backup"}, {"导出", "export"}};
					for (String[] p : subs) {
						java.io.File o = new java.io.File(oldRoot, p[0]);
						java.io.File n = new java.io.File(newRoot, p[1]);
						if (o.exists() && !n.exists()) o.renameTo(n);
					}
					oldRoot.delete();
				}
			} catch (Exception e) {
				#<日志工具.记录>("启动窗口.t 异常：" + e.toString()); }
		@end
		// 已保存的路径若还指向旧目录，同步改写，避免老用户拿到失效路径
		变量 旧源 : 文本 = 共享数据.取文本("源目录", "")
		如果 旧源.为空() == 假 则
			共享数据.置文本("源目录", 旧源.替换("/storage/emulated/0/语音包替换器/语音包", "/storage/emulated/0/VoicePackReplacer/packs").替换("/storage/emulated/0/语音包替换器/备份", "/storage/emulated/0/VoicePackReplacer/backup").替换("/storage/emulated/0/语音包替换器", "/storage/emulated/0/VoicePackReplacer"))
		结束 如果
		变量 旧目标 : 文本 = 共享数据.取文本("目标目录", "")
		如果 旧目标.为空() == 假 则
			共享数据.置文本("目标目录", 旧目标.替换("/storage/emulated/0/语音包替换器/语音包", "/storage/emulated/0/VoicePackReplacer/packs").替换("/storage/emulated/0/语音包替换器/备份", "/storage/emulated/0/VoicePackReplacer/backup").替换("/storage/emulated/0/语音包替换器", "/storage/emulated/0/VoicePackReplacer"))
		结束 如果
		@code
			#播放器 = new #<音乐播放器>();
		@end

		本对象.状态栏颜色 = -15592682
		本对象.导航栏颜色 = -15592682
		本对象.状态栏字体黑色 = 假
		本对象.显示标题栏 = 假

		线性布局根.背景颜色 = -15592682
		滚动布局1.完全显示 = 真
		滚动布局1.背景颜色 = -15592682
		滚动布局3.完全显示 = 真
		滚动布局3.背景颜色 = -15592682

		分页布局1.可否滑动 = 真
		分页布局1.缓存数量 = 2
		线性布局根.权重(分页布局1, 1.0)


		文本框替换标题.粗体 = 真
		文本框替换标题.字体大小 = 15
		文本框替换标题.字体颜色 = -854793
		文本框替换标题.内容 = "替换到游戏"

		按钮3.背景颜色 = -13058568
		按钮3.字体颜色 = -16051688
		按钮3.粗体 = 真
		按钮3.字体大小 = 16
		按钮3.对齐方式 = 对齐方式.居中
		按钮3.内边距DP = 15
		按钮3.内容 = "手动同名覆盖替换（仅 .bank）"


		进度条1.可视 = 假
		进度条1.最大进度 = 100
		进度条1.进度 = 0
		进度条1.模糊进度 = 假

		文本框5.字体颜色 = -4603700
		文本框5.字体大小 = 13
		文本框5.对齐方式 = 对齐方式.居中
		文本框5.内容 = "就绪"

		文本框4.粗体 = 真
		文本框4.字体大小 = 15
		文本框4.字体颜色 = -854793
		文本框4.内容 = "语音包列表"

		文本框2.字体大小 = 12
		文本框2.字体颜色 = -4603700
		刷新包数文字()

		编辑框1.背景颜色 = -15263457
		编辑框1.字体颜色 = -854793
		编辑框1.提示文本颜色 = -9735552
		编辑框1.内边距DP = 11
		编辑框1.单行输入 = 真
		编辑框1.提示文本 = 文案("搜索语音包名称", "搜尋語音包名稱", "Search pack name", "パック名を検索", "Поиск пакета", "Buscar pacote", "پیک کا نام تلاش کریں")
		编辑框1.支持内容改变监听 = 真

		按钮2.背景颜色 = -14013132
		按钮2.字体颜色 = -1644050
		按钮2.字体大小 = 14
		按钮2.对齐方式 = 对齐方式.居中
		按钮2.内边距DP = 10
		按钮2.内容 = "重新扫描"

		文本列表框1.高度DP = 260
		文本列表框1.分割线颜色 = 0
		文本列表框1.分割线高度 = 像素操作.DP到PX(1)
		文本列表框1.显示滑块条 = 真

		文本框3.字体颜色 = -1643792
		文本框3.字体大小 = 13
		文本框3.显示行数 = 5
		文本框3.内容 = "尚未扫描"

		按钮10.背景颜色 = -14013132
		按钮10.字体颜色 = -1644050
		按钮10.字体大小 = 14
		按钮10.对齐方式 = 对齐方式.居中
		按钮10.内边距DP = 10
		按钮10.内容 = "编辑选中包信息"

		按钮8.背景颜色 = -14013132
		按钮8.字体颜色 = -1644050
		按钮8.字体大小 = 14
		按钮8.对齐方式 = 对齐方式.居中
		按钮8.内边距DP = 10
		按钮8.内容 = "删除选中语音包"

		文本框更多标题.粗体 = 真
		文本框更多标题.字体大小 = 15
		文本框更多标题.字体颜色 = -854793
		文本框更多标题.内容 = "导入与打包"


		按钮6.背景颜色 = -14013132
		按钮6.字体颜色 = -1644050
		按钮6.字体大小 = 14
		按钮6.对齐方式 = 对齐方式.居中
		按钮6.内边距DP = 10
		按钮6.内容 = "本地导入（ZIP / BANK）"

		按钮7.背景颜色 = -14013132
		按钮7.字体颜色 = -1644050
		按钮7.字体大小 = 14
		按钮7.对齐方式 = 对齐方式.居中
		按钮7.内边距DP = 10
		按钮7.内容 = "打包语音包"



		布局底部分隔线.背景颜色 = -14013132
		布局_替换分隔线.背景颜色 = -14013132
		线性布局底部.背景颜色 = -15263723

		线性布局顶栏.背景颜色 = -15592682
		线性布局顶栏.支持单击 = 假
		按钮1.支持单击 = 真
		按钮1.背景颜色 = -15592682
		按钮1.布局对齐方式(画板_菜单, 对齐方式.居中)
		线性布局顶栏.权重(文本框_顶栏标题, 1.0)
		文本框_顶栏标题.字体大小 = 18
		文本框_顶栏标题.粗体 = 真
		文本框_顶栏标题.字体颜色 = -854793
		文本框_顶栏标题.对齐方式 = 对齐方式.居中
		文本框_顶栏标题.内容 = "语音包替换器"
		按钮_下载.背景颜色 = -15592682
		按钮_下载.支持单击 = 真
		按钮_下载.布局对齐方式(画板_下载, 对齐方式.居中)

		线性布局底部.权重(线性布局_页1, 1.0)
		线性布局底部.权重(线性布局_页3, 1.0)
		线性布局_页1.布局对齐方式(画板_页1图标, 对齐方式.居中)
		文本框_页1标题.对齐方式 = 对齐方式.居中
		文本框_页1标题.字体大小 = 12
		文本框_页1标题.内容 = "替换"
		线性布局_页1.权重(文本框_页1标题, 1.0)
		线性布局_页1.布局对齐方式(布局_页1指示, 对齐方式.居中)
		布局_页1指示.背景颜色 = -13058568
		线性布局_页3.布局对齐方式(画板_页3图标, 对齐方式.居中)
		文本框_页3标题.对齐方式 = 对齐方式.居中
		文本框_页3标题.字体大小 = 12
		文本框_页3标题.内容 = "功能"
		线性布局_页3.权重(文本框_页3标题, 1.0)
		线性布局_页3.布局对齐方式(布局_页3指示, 对齐方式.居中)
		布局_页3指示.背景颜色 = -13058568
		线性布局_页1.支持单击 = 真
		线性布局_页3.支持单击 = 真
		高亮导航(0)

		空布局根.背景颜色 = -15592682
		线性布局_启动页.背景颜色 = -15592682
		线性布局_启动页.权重(布局_启动占位1, 1.0)
		线性布局_启动页.权重(布局_启动占位2, 1.0)
		线性布局_启动页.布局对齐方式(图片框_启动LOGO, 对齐方式.居中)
		图片框_启动LOGO.图像缩放类型 = 图像缩放类型.裁切居中
		文本框_启动名.字体大小 = 26
		文本框_启动名.粗体 = 真
		文本框_启动名.字体颜色 = -854793
		文本框_启动名.对齐方式 = 对齐方式.居中
		文本框_启动名.内容 = "语音包替换器"
		文本框_启动版.字体大小 = 12
		文本框_启动版.字体颜色 = -4603700
		文本框_启动版.对齐方式 = 对齐方式.居中
		文本框_启动版.内容 = "v" + 当前版本
		文本框_启动标题.字体大小 = 16
		文本框_启动标题.粗体 = 真
		文本框_启动标题.字体颜色 = -854793
		文本框_启动标题.内容 = "首次使用：自动定位游戏目录"
		文本框_启动说明.字体大小 = 12
		文本框_启动说明.字体颜色 = -4603700
		文本框_启动说明.内容 = "这是本设备第一次打开应用，正在自动定位《战争雷霆手游》的语音目录，无需操作。"
		文本框_启动状态.字体大小 = 13
		文本框_启动状态.字体颜色 = -1643792
		文本框_启动状态.内容 = "正在查找…"
		文本框_启动尾注.字体大小 = 11
		文本框_启动尾注.字体颜色 = -9735552
		文本框_启动尾注.对齐方式 = 对齐方式.居中
		文本框_启动尾注.内容 = "全自动完成，无需任何操作"
		线性布局_抽屉遮罩.背景颜色 = -1728053248
		线性布局_抽屉遮罩.可视 = 假
		线性布局_抽屉遮罩.支持单击 = 真
		线性布局_抽屉.背景颜色 = -14802906
		线性布局_抽屉.权重(滚动布局_抽屉, 1.0)

		文本框_抽屉标签1.字体大小 = 12
		文本框_抽屉标签1.字体颜色 = -1643792
		文本框_抽屉标签1.内容 = "语音包母目录"
		编辑框_抽屉母.背景颜色 = -15263457
		编辑框_抽屉母.字体颜色 = -854793
		编辑框_抽屉母.字体大小 = 12
		编辑框_抽屉母.内边距DP = 10
		编辑框_抽屉母.提示文本颜色 = -4603700
		编辑框_抽屉母.提示文本 = "留空用默认目录"
		文本框_抽屉标签2.字体大小 = 12
		文本框_抽屉标签2.字体颜色 = -1643792
		文本框_抽屉标签2.内容 = "游戏语音目录"
		编辑框_抽屉目标.背景颜色 = -15263457
		编辑框_抽屉目标.字体颜色 = -854793
		编辑框_抽屉目标.字体大小 = 12
		编辑框_抽屉目标.内边距DP = 10
		编辑框_抽屉目标.提示文本颜色 = -4603700
		编辑框_抽屉目标.提示文本 = "留空用默认目录"
		文本框_抽屉标签3.字体大小 = 12
		文本框_抽屉标签3.字体颜色 = -1643792
		文本框_抽屉标签3.内容 = "在线清单地址"
		按钮_抽屉清单.背景颜色 = -14013132
		按钮_抽屉清单.字体颜色 = -1643792
		按钮_抽屉清单.字体大小 = 13
		按钮_抽屉清单.内边距DP = 11
		按钮_抽屉清单.对齐方式 = 对齐方式.居中
		按钮_抽屉清单.内容 = "管理在线清单地址"
		按钮_抽屉界面语言.背景颜色 = -14013132
		按钮_抽屉界面语言.字体颜色 = -1643792
		按钮_抽屉界面语言.字体大小 = 13
		按钮_抽屉界面语言.内边距DP = 11
		按钮_抽屉界面语言.对齐方式 = 对齐方式.居中
		多选框_抽屉自动.字体颜色 = -1643792
		多选框_抽屉自动.字体大小 = 12
		多选框_抽屉自动.内容 = "启动时自动替换"
		多选框_抽屉备份.字体颜色 = -1643792
		多选框_抽屉备份.字体大小 = 12
		多选框_抽屉备份.内容 = "覆盖前自动备份"
		多选框_抽屉守护.字体颜色 = -1643792
		多选框_抽屉守护.字体大小 = 12
		多选框_抽屉守护.内容 = "游戏启动后自动替换备份原文件"
		多选框_抽屉守护.选中 = 共享数据.取文本("守护开关", "假") == "真"
		按钮_抽屉选包.背景颜色 = -14013132
		按钮_抽屉选包.字体颜色 = -1643792
		按钮_抽屉选包.字体大小 = 13
		按钮_抽屉选包.内边距DP = 11
		按钮_抽屉选包.对齐方式 = 对齐方式.居中
		按钮_抽屉选包.内容 = "功能勾选：选择替换的语音包"
		按钮_抽屉权限.背景颜色 = -14802906
		按钮_抽屉权限.字体颜色 = -1643792
		按钮_抽屉权限.字体大小 = 13
		按钮_抽屉权限.内边距DP = 12
		按钮_抽屉权限.对齐方式 = 对齐方式.靠左对齐
		按钮_抽屉权限.内容 = "权限与日志"
		文本框_抽屉安全提示.字体颜色 = -4603700
		文本框_抽屉安全提示.字体大小 = 11
		文本框_抽屉安全提示.内容 = "只填写可信来源的清单地址，来源不明的清单可能包含恶意内容，本应用不对第三方清单负责"

		// ===== 高级分组按钮样式 =====
		按钮_抽屉高级.背景颜色 = -14802906
		按钮_抽屉高级.字体颜色 = -1643792
		按钮_抽屉高级.粗体 = 真
		按钮_抽屉高级.字体大小 = 13
		按钮_抽屉高级.内边距DP = 12
		按钮_抽屉高级.对齐方式 = 对齐方式.靠左对齐
		按钮_抽屉高级.内容 = "▸ 高级"
		切换高级组可见(假)

		文本框_抽屉标签重试.字体大小 = 12
		文本框_抽屉标签重试.字体颜色 = -1643792
		文本框_抽屉标签重试.内容 = "重试下载次数（1-5，默认 3）"
		编辑框_抽屉重试.背景颜色 = -15263457
		编辑框_抽屉重试.字体颜色 = -854793
		编辑框_抽屉重试.字体大小 = 12
		编辑框_抽屉重试.内边距DP = 10
		编辑框_抽屉重试.提示文本颜色 = -4603700
		编辑框_抽屉重试.提示文本 = "3"
		文本框_抽屉标签超时.字体大小 = 12
		文本框_抽屉标签超时.字体颜色 = -1643792
		文本框_抽屉标签超时.内容 = "下载超时秒数（10-300，默认 60，大包可调大）"
		编辑框_抽屉超时.背景颜色 = -15263457
		编辑框_抽屉超时.字体颜色 = -854793
		编辑框_抽屉超时.字体大小 = 12
		编辑框_抽屉超时.内边距DP = 10
		编辑框_抽屉超时.提示文本颜色 = -4603700
		编辑框_抽屉超时.提示文本 = "60"
		按钮_抽屉寻目录.背景颜色 = -14013132
		按钮_抽屉寻目录.字体颜色 = -1643792
		按钮_抽屉寻目录.字体大小 = 13
		按钮_抽屉寻目录.内边距DP = 11
		按钮_抽屉寻目录.对齐方式 = 对齐方式.居中
		按钮_抽屉寻目录.内容 = "自动寻找游戏目录"
		按钮_抽屉重置.背景颜色 = -14013132
		按钮_抽屉重置.字体颜色 = -1643792
		按钮_抽屉重置.字体大小 = 13
		按钮_抽屉重置.内边距DP = 11
		按钮_抽屉重置.对齐方式 = 对齐方式.居中
		按钮_抽屉重置.内容 = "初始化（清空全部数据）"


		线性布局_抽屉头部.布局对齐方式(图片框_抽屉头像, 对齐方式.居中)
		图片框_抽屉头像.图像缩放类型 = 图像缩放类型.裁切居中
		图片框_抽屉头像.背景颜色 = -14802906
		线性布局_抽屉头部.布局对齐方式(线性布局_头部文字, 对齐方式.居中)
		线性布局_抽屉头部.权重(线性布局_头部文字, 1.0)
		文本框_抽屉标题.对齐方式 = 对齐方式.靠左对齐
		文本框_抽屉标题.字体大小 = 18
		文本框_抽屉标题.粗体 = 真
		文本框_抽屉标题.字体颜色 = -854793
		文本框_抽屉标题.内容 = "设置"

		布局_抽屉线.背景颜色 = -14013132

		按钮_抽屉关于.背景颜色 = -14802906
		按钮_抽屉关于.字体颜色 = -1643792
		按钮_抽屉关于.字体大小 = 15
		按钮_抽屉关于.内边距DP = 16
		按钮_抽屉关于.对齐方式 = 对齐方式.靠左对齐
		按钮_抽屉关于.内容 = "关于"
		按钮_抽屉教程.背景颜色 = -14802906
		按钮_抽屉教程.字体颜色 = -1643792
		按钮_抽屉教程.字体大小 = 15
		按钮_抽屉教程.内边距DP = 16
		按钮_抽屉教程.对齐方式 = 对齐方式.靠左对齐
		按钮_抽屉教程.内容 = "使用教程"

		载入界面语言()

		订阅事件()

		// 按钮按压回弹反馈（列表按压已在 提亮列表项 的触摸监听内处理）
		挂按钮按压()
		// 按钮圆角背景（液态玻璃）
		挂圆角按钮()
		// 三块卡片统一圆角浅色卡片底
		挂卡片背景()

		// 已去除授权闸门：不再因权限缺失跳转权限引导页，初始化继续执行，直接进入主界面

		// 启动时按设置页保存的开关自动替换；不关窗、不限次数
		启动自动替换()

		如果 共享数据.取文本("守护开关", "假") == "真" 则
			本对象.启动服务(自检守护)
			守护已启动 = 真
		结束 如果

		// 启动后台检查是否有新版本
		检查更新()

		// 仅本设备第一次打开时展示首次设置页
		如果 共享数据.取文本("首次设置完成", "假") == "真" 则
			线性布局_启动页.可视 = 假
		否则
			显示启动页()
			执行首次自动设置()
		结束 如果

		载入启动图()

		// 自动扫描：进入应用即读取母目录并刷新语音包列表
		执行扫描()
		// 本版本首次打开（含覆盖升级）弹一次更新公告
		检查版本公告()
		检查远程弹窗()
		启动初始化完成 = 真
	结束 事件

	// ===== 抽屉底部随机短句（60% 透明度，每次打开抽屉换一句） =====
	方法 刷新随机语()
		变量 序号 : 整数 = 数学运算.取随机数(0, 5)
		假如 序号
			是 0
				文本框_抽屉随机语.内容 = 文案("声音是记忆的另一种形状…", "聲音是記憶的另一種形狀…", "Sound is memory in another shape…", "音は記憶のもう一つの形…", "Звук — другая форма памяти…", "O som é a memória em outra forma…", "آواز یاد کی دوسری شکل ہے…")
			是 1
				文本框_抽屉随机语.内容 = 文案("换一段语音，像换一种心情…", "換一段語音，像換一種心情…", "Swap a voice, swap a mood…", "音を変えると、気分も変わる…", "Смени голос — смени настроение…", "Trocar uma voz é trocar um humor…", "آواز بدلیں، موڈ بدلیں…")
			是 2
				文本框_抽屉随机语.内容 = 文案("安静的时候，才听得见细节…", "安靜的時候，才聽得見細節…", "Details only surface in quiet…", "静かなとき、細部が聞こえる…", "Детали слышны только в тишине…", "Os detalhes só aparecem no silêncio…", "خاموشی میں تفصیل سنائی دیتی ہے…")
			是 3
				文本框_抽屉随机语.内容 = 文案("每一次替换，都是一次小重逢…", "每一次替換，都是一次小重逢…", "Every swap is a small reunion…", "置き換えるたび、小さな再会…", "Каждая замена — маленькая встреча…", "Cada troca é um pequeno reencontro…", "ہر تبدیلی ایک چھوٹی ملاقات ہے…")
			是 4
				文本框_抽屉随机语.内容 = 文案("有人在听，就会有人记得…", "有人在聽，就會有人記得…", "If someone listens, someone remembers…", "誰かが聴けば、誰かが覚えている…", "Кто-то слушает — кто-то помнит…", "Se alguém ouve, alguém lembra…", "کوئی سنے تو کوئی یاد رکھے…")
			是 5
				文本框_抽屉随机语.内容 = 文案("台词会旧，声音不会…", "台詞會舊，聲音不會…", "Lines age; voices don't…", "台詞は古びるが、声は古びない…", "Реплики стареют, голоса — нет…", "As falas envelhecem, as vozes não…", "مکالمے پرانے ہوتے ہیں، آوازیں نہیں…")
		结束 假如
	结束 方法

	// ===== 本版本首次打开弹一次更新公告（覆盖升级同样只弹一次） =====
	方法 检查版本公告()
		如果 共享数据.取文本("已看公告版本", "") == 当前版本 则
			返回
		结束 如果
		@code
		final android.app.Activity act = this;
		final String title = "v6.7 " + #<语言工具.长文>("更新公告", "更新公告", "update notes");
		StringBuilder body = new StringBuilder();
		body.append(#<语言工具.长文>("【新增】", "【新增】", "[Added]")).append("\n");
		body.append("· ").append(#<语言工具.长文>("下载在当前页面阻塞进行：暗淡遮罩 + 中央下载动画，动画下方可点取消", "下載在當前頁面阻塞進行：暗淡遮罩 + 中央下載動畫，動畫下方可點取消", "Downloads run on the current page: dimmed overlay, central animation, cancel below")).append("\n");
		body.append("· ").append(#<语言工具.长文>("下载期间锁定窗口，不可切换页面或退出应用", "下載期間鎖定視窗，不可切換頁面或退出程式", "Window locked during download; no switching or exiting")).append("\n\n");
		body.append(#<语言工具.长文>("【优化】", "【優化】", "[Improved]")).append("\n");
		body.append("· ").append(#<语言工具.长文>("移除在线语音包页的下载任务入口", "移除線上語音包頁的下載任務入口", "Removed the download-task entry on the online page")).append("\n");
		body.append("· ").append(#<语言工具.长文>("版本公告弹窗改为系统对话框样式", "版本公告彈窗改為系統對話框樣式", "Release notes dialog uses the system dialog style"));
		android.app.AlertDialog.Builder b = new android.app.AlertDialog.Builder(act);
		b.setTitle(title);
		b.setMessage(body.toString());
		b.setPositiveButton(#<语言工具.长文>("知道了", "知道了", "OK"), null);
		b.setCancelable(true);
		final android.app.Dialog d = b.show();
		#<弹窗辅助.暗色化>(d);
		final android.view.View decor = d.getWindow().getDecorView();
		final int lift = #<像素操作.DP到PX>(12);
		decor.setScaleX(0.9f);
		decor.setScaleY(0.9f);
		decor.setAlpha(0f);
		decor.setTranslationY((float) lift);
		decor.post(new Runnable() {
			public void run() {
				decor.animate().scaleX(1f).scaleY(1f).alpha(1f).translationY(0f)
					.setDuration(220)
					.setInterpolator(new android.view.animation.DecelerateInterpolator())
					.start();
			}
		});
		@end
		共享数据.置文本("已看公告版本", 当前版本)
		日志工具.记录("显示版本公告：" + 当前版本)
	结束 方法

	// ===== 远程可配置公告弹窗（远端 notice.txt，内容可后台下发） =====
	方法 检查远程弹窗()
		远程弹窗.检查并显示(本对象)
	结束 方法

	// ===== 是否已授予「使用情况访问」（守护检测游戏启动的兜底通道） =====
	方法 已授予使用情况访问() : 逻辑型
		@code
		try {
			android.app.AppOpsManager aom = (android.app.AppOpsManager) getSystemService("appops");
			int mode = aom.checkOpNoThrow("android:get_usage_stats", android.os.Process.myUid(), getPackageName());
			return mode == android.app.AppOpsManager.MODE_ALLOWED;
		} catch (Throwable t) {
			#<日志工具.记录>("启动窗口.t 异常：" + t.toString());
			return false;
		}
		@end
	结束 方法

	// ===== 守护权限提示：引导去开「使用情况访问」 =====
	方法 提示守护权限()
		@code
		final android.app.Activity act = this;
		android.app.AlertDialog.Builder b = new android.app.AlertDialog.Builder(act);
		b.setTitle(#<语言工具.长文>("守护需要一项权限", "守護需要一項權限", "The guard needs one permission"));
		b.setMessage(#<语言工具.长文>("「使用情况访问」用于判断游戏何时启动，未授予时守护查不到游戏、不会自动还原。是否现在去开启？", "「使用情況存取」用於判斷遊戲何時啟動，未授予時守護查不到遊戲、不會自動還原。是否現在去開啟？", "Usage access lets the guard know when the game starts. Without it the guard cannot detect the game and will not restore files. Open settings now?"));
		b.setPositiveButton(#<语言工具.长文>("去开启", "去開啟", "Open settings"), new android.content.DialogInterface.OnClickListener() {
			public void onClick(android.content.DialogInterface d, int w) {
				try {
					android.content.Intent it = new android.content.Intent(android.provider.Settings.ACTION_USAGE_ACCESS_SETTINGS);
					it.addFlags(android.content.Intent.FLAG_ACTIVITY_NEW_TASK);
					act.startActivity(it);
				} catch (Throwable t1) {
					#<日志工具.记录>("启动窗口.t 异常：" + t1.toString());
					try {
						android.content.Intent it2 = new android.content.Intent(android.provider.Settings.ACTION_SETTINGS);
						it2.addFlags(android.content.Intent.FLAG_ACTIVITY_NEW_TASK);
						act.startActivity(it2);
					} catch (Throwable t2) {
						#<日志工具.记录>("启动窗口.t 异常：" + t2.toString()); }
				}
			}
		});
		b.setNegativeButton(#<语言工具.长文>("以后再说", "以後再說", "Later"), null);
		#<弹窗辅助.暗色化>(b.show());
		@end
	结束 方法

	// ===== 高级组内容显隐（手风琴高度过渡 + 淡入，避免收起时界面瞬移） =====
	方法 切换高级组可见(是否可见 : 逻辑型)
		@code
		try {
			final android.view.View grp = (android.view.View) #线性布局_抽屉高级组.getView();
			if (grp == null) return;
			grp.animate().cancel();
			if (#是否可见) {
				grp.setVisibility(android.view.View.VISIBLE);
				int parentW = grp.getParent() instanceof android.view.View ? ((android.view.View) grp.getParent()).getWidth() : 0;
				int wSpec = android.view.View.MeasureSpec.makeMeasureSpec(parentW > 0 ? parentW : 1000, android.view.View.MeasureSpec.EXACTLY);
				grp.measure(wSpec, android.view.View.MeasureSpec.UNSPECIFIED);
				final int targetH = grp.getMeasuredHeight();
				android.view.ViewGroup.LayoutParams lp = grp.getLayoutParams();
				lp.height = 0;
				grp.setLayoutParams(lp);
				grp.setAlpha(0f);
				grp.animate().alpha(1f).setDuration(320).start();
				android.animation.ValueAnimator va = android.animation.ValueAnimator.ofInt(0, targetH);
				va.setDuration(320);
				va.addUpdateListener(new android.animation.ValueAnimator.AnimatorUpdateListener() {
					public void onAnimationUpdate(android.animation.ValueAnimator a) {
						grp.getLayoutParams().height = (int) a.getAnimatedValue();
						grp.requestLayout();
					}
				});
				va.addListener(new android.animation.AnimatorListenerAdapter() {
					public void onAnimationEnd(android.animation.Animator anim) {
						grp.getLayoutParams().height = android.view.ViewGroup.LayoutParams.WRAP_CONTENT;
						grp.requestLayout();
					}
				});
				va.start();
			} else {
				final int startH = grp.getHeight();
				grp.animate().alpha(0f).setDuration(260).start();
				android.animation.ValueAnimator va = android.animation.ValueAnimator.ofInt(startH, 0);
				va.setDuration(260);
				va.addUpdateListener(new android.animation.ValueAnimator.AnimatorUpdateListener() {
					public void onAnimationUpdate(android.animation.ValueAnimator a) {
						grp.getLayoutParams().height = (int) a.getAnimatedValue();
						grp.requestLayout();
					}
				});
				va.addListener(new android.animation.AnimatorListenerAdapter() {
					public void onAnimationEnd(android.animation.Animator anim) {
						grp.setVisibility(android.view.View.GONE);
					}
				});
				va.start();
			}
		} catch (Throwable t) {
			#<日志工具.记录>("启动窗口.t 异常：" + t.toString()); android.util.Log.e("VoicePack", t.toString()); }
		@end
	结束 方法

	// ===== 头像加载：先本地文件，再内置资源；两个图片框共用一张位图 =====
	方法 载入启动图()
		@code
		android.widget.ImageView iv1 = (android.widget.ImageView) #图片框_启动LOGO.getView();
		android.widget.ImageView iv2 = (android.widget.ImageView) #图片框_抽屉头像.getView();
		if (iv1 != null) iv1.setScaleType(android.widget.ImageView.ScaleType.CENTER_CROP);
		if (iv2 != null) iv2.setScaleType(android.widget.ImageView.ScaleType.CENTER_CROP);
		android.graphics.Bitmap bm = null;
		String src = "";
		try {
			byte[] raw = android.util.Base64.decode(#<头像嵌图.取数据>(), android.util.Base64.DEFAULT);
			bm = android.graphics.BitmapFactory.decodeByteArray(raw, 0, raw.length);
			if (bm != null) src = "embed";
		} catch (Exception e0) {
			#<日志工具.记录>("启动窗口.t 异常：" + e0.toString());
		}
		String[] files = {
			"/storage/emulated/0/VoicePackReplacer/startup_logo.png",
			"/storage/emulated/0/Android/data/anceer.yuyinbaotihuanqi.v40/files/startup_logo.png"
		};
		for (String fp : files) {
			if (bm != null) break;
			java.io.File f = new java.io.File(fp);
			if (f.exists() && f.length() > 0) {
				bm = android.graphics.BitmapFactory.decodeFile(fp);
				if (bm != null) src = "file:" + fp;
			}
		}
		String[] assets = {"startup_logo.png", "assets/startup_logo.png", "startup_logo.jpg"};
		String err = "";
		for (String nm : assets) {
			if (bm != null) break;
			try {
				java.io.InputStream is = getAssets().open(nm);
				bm = android.graphics.BitmapFactory.decodeStream(is);
				is.close();
				if (bm != null) src = "asset:" + nm;
			} catch (Exception e) {
				#<日志工具.记录>("启动窗口.t 异常：" + e.toString());
				err = e.getClass().getSimpleName();
			}
		}
		if (bm != null) {
			int side = Math.min(bm.getWidth(), bm.getHeight());
			android.graphics.Bitmap sq = android.graphics.Bitmap.createBitmap(side, side, android.graphics.Bitmap.Config.ARGB_8888);
			android.graphics.Canvas cv = new android.graphics.Canvas(sq);
			android.graphics.Paint pt = new android.graphics.Paint();
			pt.setAntiAlias(true);
			pt.setFilterBitmap(true);
			android.graphics.BitmapShader sh = new android.graphics.BitmapShader(
				android.graphics.Bitmap.createScaledBitmap(bm, side, side, true),
				android.graphics.Shader.TileMode.CLAMP, android.graphics.Shader.TileMode.CLAMP);
			pt.setShader(sh);
			cv.drawCircle(side / 2f, side / 2f, side / 2f, pt);
			if (iv1 != null) { iv1.setImageBitmap(sq); iv1.setVisibility(android.view.View.VISIBLE); }
			if (iv2 != null) { iv2.setImageBitmap(sq); iv2.setVisibility(android.view.View.VISIBLE); }
		} else {
			if (iv1 != null) iv1.setVisibility(android.view.View.GONE);
			if (iv2 != null) iv2.setVisibility(android.view.View.GONE);
			boolean fe = new java.io.File("/storage/emulated/0/VoicePackReplacer/startup_logo.png").exists();
			android.widget.TextView tv = (android.widget.TextView) #文本框_启动尾注.getView();
			if (tv != null) tv.setText("图:缺失 file=" + (fe ? "有" : "无") + " asset=" + err);
		}
		@end
	结束 方法

	// ===== 底栏：☰ 打开设置；⬇ 打开在线下载 =====
	事件 按钮_下载:被单击()
		日志工具.记录("顶栏：打开在线语音包页")
		切换窗口(在线窗口)
	结束 事件

	// ===== 底部标签：点按切换分页 =====
	事件 线性布局_页1:被单击()
		分页布局1.显示页面(0, 真)
	结束 事件

	事件 线性布局_页3:被单击()
		分页布局1.显示页面(1, 真)
	结束 事件

	// 左右滑动同步高亮
	事件 分页布局1:页面被选中(索引 : 整数)
		高亮导航(索引)
	结束 事件

	// ===== 高亮当前标签 =====
	方法 高亮导航(索引 : 整数)
		色_替换图标 = -4603700
		画板_页1图标.刷新()
		文本框_页1标题.字体颜色 = -4603700
		文本框_页1标题.粗体 = 假
		布局_页1指示.可视 = 假
		色_功能图标 = -4603700
		画板_页3图标.刷新()
		文本框_页3标题.字体颜色 = -4603700
		文本框_页3标题.粗体 = 假
		布局_页3指示.可视 = 假
		假如 索引
			是 0
				色_替换图标 = -854793
				画板_页1图标.刷新()
				文本框_页1标题.字体颜色 = -854793
				文本框_页1标题.粗体 = 真
				布局_页1指示.可视 = 真
			是 1
				色_功能图标 = -854793
				画板_页3图标.刷新()
				文本框_页3标题.字体颜色 = -854793
				文本框_页3标题.粗体 = 真
				布局_页3指示.可视 = 真
		结束 假如
	结束 方法

	事件 按钮6:被单击()
		日志工具.记录("打开本地导入页")
		切换窗口(本地导入窗口)
	结束 事件

	事件 按钮7:被单击()
		日志工具.记录("打开打包语音包页")
		切换窗口(打包导出窗口)
	结束 事件

	事件 按钮2:被单击()
		日志工具.记录("点击扫描")
		如果 进行中 则
			返回
		结束 如果
		执行扫描()
	结束 事件

	事件 按钮3:被单击()
		日志工具.记录("点击手动替换")
		如果 进行中 则
			返回
		结束 如果
		执行替换()
	结束 事件

	事件 按钮10:被单击()
		日志工具.记录("点击编辑包信息")
		编辑选中包信息()
	结束 事件

	事件 按钮8:被单击()
		日志工具.记录("点击删除语音包")
		删除选中包()
	结束 事件

	事件 文本列表框1:项目被单击(被单击组件 : 可视化组件, 索引 : 整数)
		日志工具.记录("列表选中第 " + (索引 + 1) + " 项")
		选中包(索引)
	结束 事件

	事件 编辑框1:内容被改变()
		刷新列表(假)
	结束 事件

	// ===== 收集母目录下的叶子语音包（后台线程内调用），按包聚合 =====
	方法 收集条目(母目录 : 文本) : 文本
		包名集合.清空()
		包目录集合.清空()
		包信息集合.清空()
		包试听路径.清空()
		包试听后缀.清空()
		已选包索引 = -1
		信息汇总 = ""
		变量 子项 : 文本集合 = 文件操作.取子文件集合2(母目录, 文件操作.文件排序_名称排序, 真)
		循环(子项 -> 项)
			// 只处理子文件夹；母目录根下的散落文件不纳入
			如果 文件操作.是否为目录(项) 则
				// 叶子包：内部不再含任何子文件夹
				如果 目录内含子目录(项) == 假 则
					变量 语音包名 : 文本 = 文件操作.取文件名(项)
					变量 包内文件 : 文本集合 = 文件操作.取子文件集合2(项, 文件操作.文件排序_名称排序, 真)
					变量 解析 : 文本 = ""
					变量 试听路径 : 文本 = ""
					变量 试听后缀 : 文本 = ""
					循环(包内文件 -> 文件路径)
						如果 文件操作.是否为目录(文件路径) == 假 则
							变量 后缀 : 文本 = 文件操作.取文件后缀名(文件路径).到小写()
							如果 后缀 == "txt" 则
								解析 = 解析信息文件(文件路径)
							否则
								如果 后缀 == "mp3" 则
									试听路径 = 文件路径
									试听后缀 = "mp3"
								否则
									如果 后缀 == "bank" 且 试听后缀 != "mp3" 则
										试听路径 = 文件路径
										试听后缀 = "bank"
									结束 如果
								结束 如果
							结束 如果
						结束 如果
					结束 循环
					包名集合.添加成员(语音包名)
					包目录集合.添加成员(项)
					包信息集合.添加成员(解析)
					包试听路径.添加成员(试听路径)
					包试听后缀.添加成员(试听后缀)
					如果 解析.为空() == 假 则
						信息汇总 = 信息汇总 + "【" + 语音包名 + "】\n" + 解析 + "\n"
					结束 如果
				结束 如果
			结束 如果
		结束 循环
		包数 = 包名集合.长度
		日志工具.记录("扫描完成，共 " + 包数 + " 个语音包")
		返回 信息汇总.删首尾空()
	结束 方法

	// ===== 手绘图标（线条风）：全部用 Canvas 画，任意分辨率清晰 =====
	事件 画板_菜单:绘制操作(画布 : 画布对象)
		@code
		float d = android.content.res.Resources.getSystem().getDisplayMetrics().density;
		android.graphics.Paint p = new android.graphics.Paint();
		p.setAntiAlias(true);
		p.setStyle(android.graphics.Paint.Style.STROKE);
		p.setStrokeWidth(2f * d);
		p.setColor(#色_顶栏图标);
		#画布.drawLine(3f * d, 6f * d, 21f * d, 6f * d, p);
		#画布.drawLine(3f * d, 12f * d, 21f * d, 12f * d, p);
		#画布.drawLine(3f * d, 18f * d, 21f * d, 18f * d, p);
		@end
	结束 事件

	事件 画板_下载:绘制操作(画布 : 画布对象)
		@code
		float d = android.content.res.Resources.getSystem().getDisplayMetrics().density;
		android.graphics.Paint p = new android.graphics.Paint();
		p.setAntiAlias(true);
		p.setStyle(android.graphics.Paint.Style.STROKE);
		p.setStrokeWidth(2f * d);
		p.setColor(#色_顶栏图标);
		#画布.drawLine(12f * d, 3f * d, 12f * d, 15f * d, p);
		#画布.drawLine(12f * d, 15f * d, 6f * d, 9f * d, p);
		#画布.drawLine(12f * d, 15f * d, 18f * d, 9f * d, p);
		#画布.drawLine(4f * d, 20f * d, 20f * d, 20f * d, p);
		@end
	结束 事件

	事件 画板_页1图标:绘制操作(画布 : 画布对象)
		@code
		float d = android.content.res.Resources.getSystem().getDisplayMetrics().density;
		android.graphics.Paint p = new android.graphics.Paint();
		p.setAntiAlias(true);
		p.setStyle(android.graphics.Paint.Style.STROKE);
		p.setStrokeWidth(1.8f * d);
		p.setColor(#色_替换图标);
		#画布.drawLine(4f * d, 9f * d, 20f * d, 9f * d, p);
		#画布.drawLine(20f * d, 9f * d, 16f * d, 6f * d, p);
		#画布.drawLine(20f * d, 9f * d, 16f * d, 12f * d, p);
		#画布.drawLine(4f * d, 15f * d, 20f * d, 15f * d, p);
		#画布.drawLine(4f * d, 15f * d, 8f * d, 12f * d, p);
		#画布.drawLine(4f * d, 15f * d, 8f * d, 18f * d, p);
		@end
	结束 事件

	事件 画板_页3图标:绘制操作(画布 : 画布对象)
		@code
		float d = android.content.res.Resources.getSystem().getDisplayMetrics().density;
		android.graphics.Paint p = new android.graphics.Paint();
		p.setAntiAlias(true);
		p.setStyle(android.graphics.Paint.Style.STROKE);
		p.setStrokeWidth(1.8f * d);
		p.setColor(#色_功能图标);
		#画布.drawRect(3f * d, 3f * d, 10f * d, 10f * d, p);
		#画布.drawRect(14f * d, 3f * d, 21f * d, 10f * d, p);
		#画布.drawRect(3f * d, 14f * d, 10f * d, 21f * d, p);
		#画布.drawRect(14f * d, 14f * d, 21f * d, 21f * d, p);
		@end
	结束 事件


	// ===== 判断目录内是否还含有子文件夹 =====
	方法 目录内含子目录(目录路径 : 文本) : 逻辑型
		变量 子项 : 文本集合 = 文件操作.取子文件集合2(目录路径, 文件操作.文件排序_名称排序, 真)
		循环(子项 -> 项)
			如果 文件操作.是否为目录(项) 则
				返回 真
			结束 如果
		结束 循环
		返回 假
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

	// ===== 自动寻找游戏语音目录：扫 Android/data 下含 wtm / gaijin 的包 =====
	方法 自动寻找游戏目录() : 文本
		@code
		String[] roots = {"/storage/emulated/0/Android/data", "/sdcard/Android/data"};
		for (String r : roots) {
			java.io.File d = new java.io.File(r);
			if (!d.exists() || !d.isDirectory()) continue;
			java.io.File[] subs = d.listFiles();
			if (subs == null) continue;
			for (java.io.File p : subs) {
				if (!p.isDirectory()) continue;
				String n = p.getName().toLowerCase();
				if (n.indexOf("gaijin") < 0 && n.indexOf("wtm") < 0 && n.indexOf("warthunder") < 0) continue;
				java.io.File s1 = new java.io.File(p, "files/sound");
				if (s1.exists() && s1.isDirectory()) return s1.getAbsolutePath();
				java.io.File s2 = new java.io.File(p, "files");
				if (s2.exists() && s2.isDirectory()) return s2.getAbsolutePath();
			}
		}
		// Android 11+ 上 File API 读不到 /Android/data → 用 Shizuku shell 兜底；并把 shell 输出写日志便于排查
		try {
			android.os.IBinder binder = rikka.shizuku.Shizuku.getBinder();
			if (binder != null) {
				moe.shizuku.server.IShizukuService svc = moe.shizuku.server.IShizukuService.Stub.asInterface(binder);
				String cmd = "echo USERS; pm list users; echo CAND; for u in 0 10 11 999; do for d in /storage/emulated/$u/Android/data/*; do case $d in *gaijin*|*wtm*|*warthunder*) if [ -d $d/files/sound ]; then echo SOUND:$d/files/sound; elif [ -d $d/files ]; then echo FILES:$d/files; fi;; esac; done; done; echo OTHER; for u in 0 10 11 999; do for d in /storage/emulated/$u/Android/media/* /storage/emulated/$u/Android/obb/*; do case $d in *gaijin*|*wtm*|*warthunder*) echo PATH:$d;; esac; done; done; echo DATA0; ls /storage/emulated/0/Android/data 2>&1 | head -120; echo DATA999; ls /storage/emulated/999/Android/data 2>&1 | head -60; echo PKG; pm list packages 2>&1 | grep -iE 'gaijin|wtm|warthunder'";
				String[] argv = {"sh", "-c", cmd};
				moe.shizuku.server.IRemoteProcess rp = svc.newProcess(argv, null, null);
				StringBuilder out = new StringBuilder();
				android.os.ParcelFileDescriptor pfd = rp.getInputStream();
				if (pfd != null) {
					java.io.FileInputStream fis = new java.io.FileInputStream(pfd.getFileDescriptor());
					byte[] buf = new byte[4096];
					int n;
					while ((n = fis.read(buf)) > 0) out.append(new String(buf, 0, n, "UTF-8"));
				}
				rp.waitFor();
				String msg = out.toString();
				#<日志工具.记录>("寻目录 shell：" + msg.replace("\n", " | "));
								String found = "";
				String[] lines = msg.split("\n");
				String sec = "";
				for (String line : lines) {
					String s = line.trim();
					if (s.equals("USERS") || s.equals("CAND") || s.equals("OTHER") || s.equals("DATA0") || s.equals("DATA999") || s.equals("PKG")) { sec = s; continue; }
					if (s.startsWith("SOUND:")) return s.substring(6).trim();
					if (s.startsWith("FILES:") && found.isEmpty()) found = s.substring(6).trim();
				}
				if (!found.isEmpty()) return found;
			}
		} catch (Throwable t) {
			#<日志工具.记录>("启动窗口.t 异常：" + t.toString()); }
		return "";
		@end
	结束 方法

	// ===== 启动页 渐显 / 渐隐 =====
	方法 显示启动页()
		@code
		final android.view.View page = (android.view.View) #线性布局_启动页.getView();
		if (page == null) { return; }
		page.setVisibility(android.view.View.VISIBLE);
		android.view.View[] vs = {
			(android.view.View) #文本框_启动名.getView(),
			(android.view.View) #文本框_启动版.getView(),
			(android.view.View) #文本框_启动标题.getView(),
			(android.view.View) #文本框_启动说明.getView(),
			(android.view.View) #文本框_启动状态.getView(),
			(android.view.View) #文本框_启动尾注.getView()
		};
		page.setAlpha(1f);
		for (int i = 0; i < vs.length; i++) {
			if (vs[i] == null) continue;
			vs[i].setAlpha(1f);
			vs[i].setTranslationY(0f);
		}
		@end
	结束 方法

	方法 隐藏启动页()
		@code
		final android.view.View v = (android.view.View) #线性布局_启动页.getView();
		if (v == null) { return; }
		v.animate().cancel();
		v.setAlpha(1f);
		v.setVisibility(android.view.View.GONE);
		@end
	结束 方法

	方法 启动状态淡入()
		@code
		final android.view.View v = (android.view.View) #文本框_启动状态.getView();
		if (v == null) { return; }
		v.animate().cancel();
		v.setAlpha(1f);
		@end
	结束 方法

	// ===== 首次启动：全自动定位目录并写回，无需操作 =====
	方法 执行首次自动设置()
		变量 目录 : 文本 = 自动寻找游戏目录()
		如果 目录.为空() 则
			目录 = 默认目标目录
			文本框_启动状态.字体颜色 = -9735552
			文本框_启动状态.内容 = 文案("未检测到游戏，已先用默认目录：\n", "未偵測到遊戲，已先使用預設目錄：\n", "Game not found, using default folder:\n", "ゲームが見つかりません。既定のフォルダを使用します：\n", "Игра не найдена, используется папка по умолчанию:\n", "Jogo não encontrado, usando a pasta padrão:\n", "گیم نہیں ملا، ڈیفالٹ فولڈر استعمال ہو رہا ہے:\n") + 目录
			启动状态淡入()
			日志工具.记录("首次启动：未找到，回退默认目录 " + 目录)
		否则
			文本框_启动状态.字体颜色 = -1643792
			文本框_启动状态.内容 = 文案("已定位游戏目录：\n", "已定位遊戲目錄：\n", "Game folder located:\n", "ゲームフォルダを検出しました：\n", "Папка игры найдена:\n", "Pasta do jogo localizada:\n", "گیم فولڈر مل گیا:\n") + 目录
			启动状态淡入()
			日志工具.记录("首次启动：定位游戏目录 " + 目录)
		结束 如果
		首次找到目录 = 目录
		共享数据.置文本("目标目录", 目录)
		共享数据.置文本("首次设置完成", "真")
		// 状态已显示，直接收起，不再依赖延时线程
		隐藏启动页()
	结束 方法

	// ===== 解析生效目标目录：留空则用默认路径（不再在设置里自动扫描） =====
	方法 取生效目标目录() : 文本
		变量 已填 : 文本 = 共享数据.取文本("目标目录", "").删首尾空()
		如果 已填.为空() 则
			返回 默认目标目录
		结束 如果
		返回 已填
	结束 方法

	方法 目标目录为默认() : 逻辑型
		返回 共享数据.取文本("目标目录", "").删首尾空().为空()
	结束 方法

	// ===== 判断某语音包是否在勾选替换范围内；未保存过选择（空）视为全选，兼容旧版本 =====
	方法 包已勾选(语音包名 : 文本) : 逻辑型
		@code
		String saved = #<共享数据.取文本>("已选语音包", "");
		if (saved == null) saved = "";
		saved = saved.trim();
		if (saved.isEmpty()) return true;
		if (saved.equals("-")) return false;
		String name = #语音包名 == null ? "" : #语音包名.trim();
		for (String s : saved.split(",")) {
			if (s.trim().equals(name)) return true;
		}
		return false;
		@end
	结束 方法

	// ===== 手动扫描并刷新界面（路径取自设置页保存的共享数据） =====
	方法 执行扫描()
		如果 进行中 则
			返回
		结束 如果
		日志工具.记录("开始扫描：" + 取生效母目录())
		进行中 = 真
		变量 源目录 : 文本 = 取生效母目录()
		变量 用默认母目录 : 逻辑型 = 母目录为默认()
		如果 用默认母目录 则
			如果 文件操作.是否为目录(源目录) == 假 则
				文件操作.创建目录(源目录)
			结束 如果
		否则
			如果 目录存在可访问(源目录) == 假 则
				进行中 = 假
				变量 _V101 : 文本 = 语言工具.文案("目录不存在或不是文件夹", "目錄不存在或不是資料夾", "Folder missing or not a folder", "フォルダが存在しないか、フォルダではありません", "Папка не существует или это не папка", "Pasta inexistente ou não é uma pasta", "فولڈر موجود نہیں یا فولڈر نہیں ہے")
				置状态(_V101)
				返回
			结束 如果
		结束 如果

		流程处理.提交到新线程运行()
			容错处理()
			变量 展示信息 : 文本 = 收集条目(源目录)
			变量 本地包数 : 整数 = 包数
			流程处理.提交到主线程运行2()
				进行中 = 假
				刷新列表(真)
				包数 = 本地包数
				刷新包数文字()
				如果 展示信息.为空() 则
					如果 本地包数 > 0 则
						变量 _M1 : 文本 = 文案("这些语音包暂无 TXT 说明信息，单击列表中的语音包查看", "這些語音包暫無 TXT 說明資訊，點選清單中的語音包查看", "These packs have no TXT notes yet; tap a pack in the list to view it", "これらのパックにはまだ TXT 説明がありません。一覧のパックをタップしてください", "У этих пакетов пока нет TXT-описания; нажмите пакет в списке", "Estes pacotes ainda não têm notas TXT; toque num pacote da lista", "ان پیکس میں ابھی TXT وضاحت نہیں، فہرست میں پیک دبائیں")
						切换信息(_M1)
					否则
						变量 _M2 : 文本 = 文案("母目录暂无语音包\n可点「在线下载语音包」获取，或在「本地导入」中添加", "母目錄暫無語音包\n可點「線上語音包」取得，或在「本機匯入」中加入", "No packs in the source folder yet\nGet them online, or add them locally", "元フォルダにパックがありません\nオンライン取得かローカル取り込みで追加してください", "В папке пакетов пока пусто\nСкачайте онлайн или импортируйте локально", "A pasta de origem ainda está vazia\nBaixe online ou importe localmente", "سورس فولڈر میں ابھی کوئی پیک نہیں\nآن لائن حاصل کریں یا لوکل درآمد کریں")
						切换信息(_M2)
					结束 如果
				否则
					切换信息(展示信息)
				结束 如果
				变量 _V102 : 文本 = 语言工具.文案("扫描完成：" + 本地包数 + " 个语音包", "掃描完成：" + 本地包数 + " 個語音包", "Scan finished: " + 本地包数 + " packs", "スキャン完了：" + 本地包数 + " 個のパック", "Сканирование завершено: " + 本地包数 + " пакетов", "Escaneamento concluído: " + 本地包数 + " pacotes", "اسکین مکمل: " + 本地包数 + " پیک")
				置状态(_V102)
			结束提交到主线程()
			结束容错()
			进行中 = 假
		结束提交到新线程()
	结束 方法

	// ===== TXT 解析 =====
	方法 解析信息文件(路径 : 文本) : 文本
		变量 原文 : 文本 = 文件操作.读入文本文件(路径, "UTF-8")
		变量 行数组 : 文本[] = 原文.分割文本("\n")
		变量 结果 : 文本 = ""
		循环(行数组 -> 行)
			变量 行内容 : 文本 = 行.删首尾空().替换("\r", "")
			如果 行内容.为空() == 假 则
				变量 分隔位置 : 整数 = 行内容.寻找文本(":", 0)
				如果 分隔位置 < 0 则
					分隔位置 = 行内容.寻找文本("=", 0)
				结束 如果
				如果 分隔位置 > 0 则
					变量 键 : 文本 = 行内容.取文本左边(分隔位置).删首尾空()
					变量 值 : 文本 = 行内容.取文本右边(分隔位置 + 1).删首尾空()
					结果 = 结果 + 中文键名(键) + "：" + 值 + "\n"
				否则
					结果 = 结果 + 行内容 + "\n"
				结束 如果
			结束 如果
		结束 循环
		返回 结果.删首尾空()
	结束 方法

	方法 中文键名(原键 : 文本) : 文本
		变量 键 : 文本 = 原键.到小写()
		如果 键 == "title" 则
			返回 文案("标题", "標題", "Title", "タイトル", "Название", "Título", "عنوان")
		否则
			如果 键 == "name" 则
				返回 文案("名称", "名稱", "Name", "名前", "Имя", "Nome", "نام")
			否则
				如果 键 == "author" 则
					返回 文案("作者", "作者", "Author", "作者", "Автор", "Autor", "مصنف")
				否则
					如果 键 == "version" 则
						返回 文案("版本", "版本", "Version", "バージョン", "Версия", "Versão", "ورژن")
					否则
						如果 键 == "desc" 或 键 == "description" 则
							返回 文案("说明", "說明", "Notes", "説明", "Описание", "Descrição", "وضاحت")
						否则
							返回 原键
						结束 如果
					结束 如果
				结束 如果
			结束 如果
		结束 如果
	结束 方法

	// ===== 刷新语音包列表（按搜索关键词过滤；可见索引映射回全量包索引） =====
	方法 刷新列表(播动画 : 逻辑型)
		可见索引.清空()
		文本列表框1.清空()
		变量 关键词 : 文本 = 编辑框1.内容.删首尾空().到小写()
		循环(i, 0, 包名集合.长度)
			变量 原名 : 文本 = 包名集合[i]
			变量 匹配串 : 文本 = 原名.到小写()
			如果 关键词.为空() 或 匹配串.寻找文本(关键词) >= 0 则
				变量 展示名 : 文本 = 原名 + "\n" + 包信息集合[i]
				可见索引.添加成员(i.到文本())
				文本列表框1.添加项目(展示名)
			结束 如果
		结束 循环
		如果 可见索引.长度 <= 0 则
			如果 关键词.为空() 则
				变量 _M3 : 文本 = 文案("（母目录暂无语音包，可在线下载或本地导入）", "（母目錄暫無語音包，可線上取得或本機匯入）", "(No packs in the source folder; download online or import locally)", "（元フォルダにパックがありません。オンライン取得かローカル取り込みで追加）", "(В папке пакетов пусто; скачайте онлайн или импортируйте локально)", "(Sem pacotes na pasta de origem; baixe online ou importe localmente)", "(سورس فولڈر میں کوئی پیک نہیں، آن لائن حاصل کریں یا لوکل درآمد کریں)")
				文本列表框1.添加项目(_M3)
			否则
				变量 _M4 : 文本 = 文案("（没有匹配「", "（沒有符合「", "(No packs matching ", "（「", "(Нет пакетов по запросу \"", "(Nenhum pacote com \"", "(کوئی پیک نہیں ملا \" ") + 编辑框1.内容.删首尾空() + 文案("」的语音包）", "」的語音包）", ")", "」に一致するパックなし）", ")", ")", ")")
				文本列表框1.添加项目(_M4)
			结束 如果
		结束 如果
		文本列表框1.更新项目()
		提亮列表项()
		如果 播动画 则
			条目渐显()
		结束 如果
	结束 方法

	// 按钮按压回弹：按下缩至 0.97，抬起回弹 1.0（轻量 Overshoot）
	方法 挂按钮按压()
		@code
		android.view.View[] btns = {
			#按钮2.getView(), #按钮3.getView(), #按钮6.getView(),
			#按钮7.getView(), #按钮8.getView(), #按钮10.getView()
		};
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

	// ===== 按钮液态玻璃：半透填充 + 高光描边，圆角 16dp（主青蓝 / 次白透 / 深次白透） =====
	// ===== 按钮圆角背景：主青蓝 / 次灰 / 深次灰，圆角 12dp =====
	方法 挂圆角按钮()
		@code
		float r = #<像素操作.DP到PX>(12);
		android.view.View[] btns = {
			#按钮3.getView(), #按钮2.getView(), #按钮10.getView(), #按钮8.getView(),
			#按钮6.getView(), #按钮7.getView(), #按钮_抽屉清单.getView(),
			#按钮_抽屉界面语言.getView(), #按钮_抽屉选包.getView(),
			#按钮_抽屉高级.getView(), #按钮_抽屉权限.getView(), #按钮_抽屉关于.getView(),
			#按钮_抽屉教程.getView(), #按钮_抽屉寻目录.getView(), #按钮_抽屉重置.getView()
		};
		int[] colors = {
			-13058568, -14013132, -14013132, -14013132,
			-14013132, -14013132, -14013132,
			-14013132, -14013132, -14802906, -14802906, -14802906,
			-14802906, -14013132, -14013132
		};
		for (int i = 0; i < btns.length; i++) {
			if (btns[i] == null) continue;
			android.graphics.drawable.GradientDrawable gd = new android.graphics.drawable.GradientDrawable();
			gd.setShape(android.graphics.drawable.GradientDrawable.RECTANGLE);
			gd.setCornerRadius(r);
			gd.setColor(colors[i]);
			gd.setStroke(#<像素操作.DP到PX>(1), colors[i] == -13058568 ? 0x33FFFFFF : 0x12FFFFFF);
			btns[i].setBackground(gd);
			btns[i].setElevation(#<像素操作.DP到PX>(3));
		}
		@end
	结束 方法

	// ===== 三块卡片统一圆角卡片底：卡片色 -14802906，圆角 16dp，内边距 14dp =====
	方法 挂卡片背景()
		@code
		float r = #<像素操作.DP到PX>(16);
		int pad = #<像素操作.DP到PX>(14);
		float elev = #<像素操作.DP到PX>(6);
		android.view.View[] cards = {
			#卡片替换.getView(), #卡片2.getView(), #卡片更多.getView()
		};
		for (android.view.View c : cards) {
			if (c == null) continue;
			android.graphics.drawable.GradientDrawable gd = new android.graphics.drawable.GradientDrawable();
			gd.setShape(android.graphics.drawable.GradientDrawable.RECTANGLE);
			gd.setCornerRadius(r);
			gd.setColors(new int[]{0xFF23252C, 0xFF181A1F});
			gd.setStroke(#<像素操作.DP到PX>(1), 0x16FFFFFF);
			c.setBackground(gd);
			c.setPadding(pad, pad, pad, pad);
			c.setElevation(elev);
		}
		@end
	结束 方法

	// 遍历列表已展示条目：未选条目提亮字色；当前选中条目青蓝底深字明显高亮（文本列表框未暴露条目选中接口）
	方法 提亮列表项()
		@code
		android.widget.ListView lv = (android.widget.ListView) #文本列表框1.getView();
		if (lv == null) { return; }
		final Runnable paint = new Runnable() {
			public void run() {
				int sel = #已选包索引;
				final int SPAN = android.text.Spannable.SPAN_EXCLUSIVE_EXCLUSIVE;
				final float radius = #<像素操作.DP到PX>(12);
				final int padL = #<像素操作.DP到PX>(12);
				final int padV = #<像素操作.DP到PX>(14);
				for (int i = 0; i < lv.getChildCount(); i++) {
					android.view.View v = lv.getChildAt(i);
					if (v instanceof android.widget.TextView) {
						android.widget.TextView tv = (android.widget.TextView) v;
						int pos = lv.getFirstVisiblePosition() + i;
						boolean hasData = false;
						boolean selected = false;
						String info = "";
						try {
							if (pos >= 0 && pos < #可见索引.size()) {
								int full = Integer.parseInt(#可见索引.get(pos));
								hasData = full >= 0 && full < #包名集合.size();
								selected = (full == sel);
								if (hasData) info = #包信息集合.get(full);
							}
						} catch (Exception e) {
							#<日志工具.记录>("启动窗口.t 异常：" + e.toString()); }

						if (!hasData) {
							// 空态提示条目：保持透明默认样式，不套卡片
							tv.setBackgroundColor(0);
							tv.setTextColor(-1643792);
							tv.setPadding(padL, padV, padL, padV);
							continue;
						}

						String raw = tv.getText() == null ? "" : tv.getText().toString();
						int nl = raw.indexOf('\n');
						String name = nl >= 0 ? raw.substring(0, nl) : raw;
						String desc = info == null ? "" : info;
						int dn = desc.indexOf('\n');
						if (dn >= 0) desc = desc.substring(0, dn);
						desc = desc.trim();
						if (desc.length() > 24) desc = desc.substring(0, 24) + "…";
						if (desc.isEmpty()) desc = "（暂无说明）";

						android.text.SpannableString ss = new android.text.SpannableString(name + "\n" + desc);
						int titleColor = selected ? -16051688 : -854793;
						int subColor = selected ? -17280576 : -1643792;
						ss.setSpan(new android.text.style.StyleSpan(android.graphics.Typeface.BOLD), 0, name.length(), SPAN);
						ss.setSpan(new android.text.style.AbsoluteSizeSpan(15, true), 0, name.length(), SPAN);
						ss.setSpan(new android.text.style.ForegroundColorSpan(titleColor), 0, name.length(), SPAN);
						int subStart = name.length() + 1;
						ss.setSpan(new android.text.style.StyleSpan(android.graphics.Typeface.NORMAL), subStart, ss.length(), SPAN);
						ss.setSpan(new android.text.style.AbsoluteSizeSpan(12, true), subStart, ss.length(), SPAN);
						ss.setSpan(new android.text.style.ForegroundColorSpan(subColor), subStart, ss.length(), SPAN);
						tv.setText(ss);

						android.graphics.drawable.GradientDrawable gd = new android.graphics.drawable.GradientDrawable();
						gd.setShape(android.graphics.drawable.GradientDrawable.RECTANGLE);
						gd.setCornerRadius(radius);
						gd.setColor(selected ? -13058568 : -14802906);
						tv.setBackground(gd);
						tv.setPadding(padL, padV, padL, padV);
					}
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

	// ===== 列表条目从上到下逐条渐显（仅本次刷新首次挂载时播放，滚动复用不再重播） =====
	方法 条目渐显()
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

	// ===== 选中列表中的语音包：高亮明显化、显示该包信息、试听该包音频 =====
	// ===== 信息正文切换：先淡出旧内容，再换内容淡入（卡片常驻） =====
	方法 切换信息(新内容 : 文本)
		@code
		final android.widget.TextView tv = (android.widget.TextView) #文本框3.getView();
		final String next = #新内容 == null ? "" : #新内容;
		if (tv == null) return;
		final int gen = (int) (android.os.SystemClock.elapsedRealtime() % 100000);
		tv.setTag(gen);
		tv.animate().alpha(0f).setDuration(200).withEndAction(new Runnable() {
			public void run() {
				Object t = tv.getTag();
				if (t == null || ((Integer) t).intValue() != gen) return;
				tv.setText(next);
				tv.setAlpha(0f);
				tv.animate().alpha(1f).setDuration(300).start();
			}
		}).start();
		@end
	结束 方法

	方法 选中包(列表索引 : 整数)
		如果 列表索引 < 0 或 列表索引 >= 可见索引.长度 则
			返回
		结束 如果
		变量 原始索引 : 整数 = 可见索引[列表索引].到整数()
		如果 原始索引 < 0 或 原始索引 >= 包名集合.长度 则
			返回
		结束 如果
		已选包索引 = 原始索引
		变量 当前包名 : 文本 = 包名集合[原始索引]
		// 信息区显示此语音包的 TXT 说明
		变量 信息 : 文本 = 包信息集合[原始索引]
		如果 信息.为空() 则
			变量 _M5 : 文本 = "【" + 当前包名 + "】\n" + 文案("该语音包暂无说明信息", "該語音包暫無說明資訊", "This pack has no notes yet", "このパックにはまだ説明がありません", "У этого пакета пока нет описания", "Este pacote ainda não tem notas", "اس پیک میں ابھی وضاحت نہیں")
			切换信息(_M5)
		否则
			切换信息("【" + 当前包名 + "】\n" + 信息)
		结束 如果
		// 试听该包音频（mp3 优先，其次 bank）
		变量 路径 : 文本 = 包试听路径[原始索引]
		变量 后缀 : 文本 = 包试听后缀[原始索引]
		如果 路径.为空() == 假 则
			如果 文件操作.文件是否存在(路径) 且 文件非空(路径) 则
				容错处理()
					播放器.停止播放()
					播放器.置播放路径(路径, 真)
				结束容错()
				如果 后缀 == "mp3" 则
					变量 _V103 : 文本 = 语言工具.文案("已选中：" + 当前包名 + "　试听中", "已選中：" + 当前包名 + "　試聽中", "Selected: " + 当前包名 + "  playing", "選択：" + 当前包名 + "　試聴中", "Выбрано: " + 当前包名 + "  прослушивание", "Selecionado: " + 当前包名 + "  ouvindo", "منتخب: " + 当前包名 + "  سن رہا ہے")
					置状态(_V103)
				否则
					变量 _V104 : 文本 = 语言工具.文案("已选中：" + 当前包名 + "　试听（.bank 若为容器格式可能无法解码）", "已選中：" + 当前包名 + "　試聽（.bank 若為容器格式可能無法解碼）", "Selected: " + 当前包名 + "  preview (.bank may not decode if it is a container)", "選択：" + 当前包名 + "　試聴（.bank がコンテナ形式の場合は再生できないことがあります）", "Выбрано: " + 当前包名 + "  прослушивание (.bank может не декодироваться)", "Selecionado: " + 当前包名 + "  ouvir (.bank pode não decodificar)", "منتخب: " + 当前包名 + "  سنیں (.bank کنٹینر ہو تو نہ چل سکے)")
					置状态(_V104)
				结束 如果
			否则
				容错处理()
					播放器.停止播放()
				结束容错()
				变量 _V105 : 文本 = 语言工具.文案("已选中：" + 当前包名 + "　该文件缺失或为空，无法试听", "已選中：" + 当前包名 + "　該檔案缺失或為空，無法試聽", "Selected: " + 当前包名 + "  file missing or empty, cannot play", "選択：" + 当前包名 + "　ファイルが無いか空です。再生できません", "Выбрано: " + 当前包名 + "  файл отсутствует или пуст", "Selecionado: " + 当前包名 + "  arquivo ausente ou vazio", "منتخب: " + 当前包名 + "  فائل موجود نہیں یا خالی ہے")
				置状态(_V105)
			结束 如果
		否则
			变量 _V106 : 文本 = 语言工具.文案("已选中：" + 当前包名 + "　（无可试听音频）", "已選中：" + 当前包名 + "　（無可試聽音訊）", "Selected: " + 当前包名 + "  (no audio to preview)", "選択：" + 当前包名 + "　（試聴できる音声なし）", "Выбрано: " + 当前包名 + "  (нет аудио)", "Selecionado: " + 当前包名 + "  (sem áudio)", "منتخب: " + 当前包名 + "  (کوئی آڈیو نہیں)")
			置状态(_V106)
		结束 如果
		刷新列表(假)
	结束 方法

	// ===== 手动替换（仅 .bank，同名覆盖，v1 不备份；目标目录取自设置页共享数据） =====
	// ===== Shizuku 已授权但连接断了（binder 失效 / 命令无 exit 码） =====
	方法 Shizuku连接已断开() : 逻辑型
		如果 Shizuku已授权() == 假 则
			返回 假
		结束 如果
		变量 测试输出 : 文本 = Shizuku执行命令("echo OK")
		如果 测试输出.寻找文本("exit=0") < 0 则
			返回 真
		结束 如果
		返回 假
	结束 方法

	方法 执行替换()
		日志工具.记录("开始替换：目标 " + 取生效目标目录())
		如果 包名集合.长度 <= 0 则
			变量 _V107 : 文本 = 语言工具.文案("请先扫描语音包母目录", "請先掃描語音包母目錄", "Scan the pack source folder first", "先に音声パックの元フォルダをスキャンしてください", "Сначала сканируйте папку пакетов", "Escaneie primeiro a pasta dos pacotes", "پہلے پیک سورس فولڈر اسکین کریں")
			置状态(_V107)
			返回
		结束 如果
		变量 目标目录 : 文本 = 取生效目标目录()
		变量 用默认目标 : 逻辑型 = 目标目录为默认()
		如果 用默认目标 则
			如果 文件操作.是否为目录(目标目录) == 假 则
				文件操作.创建目录(目标目录)
			结束 如果
		否则
			如果 目录存在可访问(目标目录) == 假 则
				如果 Shizuku连接已断开() 则
					变量 _V108A : 文本 = 语言工具.长文("Shizuku 连接已断开，请打开 Shizuku 管理器重新启动后重试", "Shizuku 連線已中斷，請開啟 Shizuku 管理器重新啟動後重試", "Shizuku connection lost. Restart Shizuku, then retry.")
					置状态(_V108A)
					返回
				结束 如果
				变量 _V108 : 文本 = 语言工具.文案("目标目录不存在或不是文件夹", "目標目錄不存在或不是資料夾", "Target folder missing or not a folder", "保存先フォルダが存在しないか、フォルダではありません", "Папка назначения не существует или это не папка", "Pasta de destino inexistente ou não é pasta", "ہدف فولڈر موجود نہیں یا فولڈر نہیں ہے")
				置状态(_V108)
				返回
			结束 如果
		结束 如果

		如果 目标可写探测(目标目录) == 假 则
			变量 _V108B : 文本 = 语言工具.长文("目标目录不可写，请检查 Shizuku 授权 / Root / 存储权限", "目標目錄不可寫，請檢查 Shizuku 授權 / Root / 儲存權限", "Target folder not writable. Check Shizuku authorization / Root / storage permission.")
			置状态(_V108B)
			返回
		结束 如果
		执行复制到目标(目标目录)
	结束 方法

	// ===== 启动自动替换：按开关扫描并替换；不关窗、不限次数 =====
	方法 启动自动替换()
		日志工具.记录("启动自动替换")
		变量 开关 : 文本 = 共享数据.取文本("自动替换开关", "假")
		如果 开关 != "真" 则
			返回
		结束 如果
		变量 源目录 : 文本 = 取生效母目录()
		变量 目标目录 : 文本 = 取生效目标目录()
		变量 用默认母目录 : 逻辑型 = 母目录为默认()
		变量 用默认目标 : 逻辑型 = 目标目录为默认()
		如果 用默认母目录 则
			如果 文件操作.是否为目录(源目录) == 假 则
				文件操作.创建目录(源目录)
			结束 如果
		否则
			如果 目录存在可访问(源目录) == 假 则
				变量 _V109 : 文本 = 语言工具.文案("自动替换中止：母目录不存在", "自動替換中止：母目錄不存在", "Auto replace stopped: source folder missing", "自動置換を中止：元フォルダがありません", "Автозамена прервана: нет папки пакетов", "Substituição automática interrompida: pasta de origem ausente", "خودکار تبدیلی بند: سورس فولڈر موجود نہیں")
				置状态(_V109)
				返回
			结束 如果
		结束 如果
		如果 用默认目标 则
			如果 文件操作.是否为目录(目标目录) == 假 则
				文件操作.创建目录(目标目录)
			结束 如果
		否则
			如果 目录存在可访问(目标目录) == 假 则
				变量 _V110 : 文本 = 语言工具.文案("自动替换中止：目标目录不存在", "自動替換中止：目標目錄不存在", "Auto replace stopped: target folder missing", "自動置換を中止：保存先フォルダがありません", "Автозамена прервана: нет папки назначения", "Substituição automática interrompida: pasta de destino ausente", "خودکار تبدیلی بند: ہدف فولڈر موجود نہیں")
				置状态(_V110)
				返回
			结束 如果
		结束 如果

		流程处理.提交到新线程运行()
			容错处理()
			收集条目(源目录)
			如果 包名集合.长度 <= 0 则
				流程处理.提交到主线程运行2()
					变量 _V111 : 文本 = 语言工具.文案("未扫描到可替换的语音包", "未掃描到可替換的語音包", "No voice packs found to replace", "置換できるパックが見つかりません", "Пакеты для замены не найдены", "Nenhum pacote para substituir", "تبدیلی کے لیے کوئی پیک نہیں ملا")
					置状态(_V111)
				结束提交到主线程()
				返回
			结束 如果
			执行复制到目标(目标目录)
			结束容错()
		结束提交到新线程()
	结束 方法

	// ===== Shell 路径单引号转义（路径含中文/空格/单引号时安全包裹） =====
	方法 壳转义(路径 : 文本) : 文本
		@code
		String s = #路径 == null ? "" : #路径;
		return "'" + s.replace("'", "'\\''") + "'";
		@end
	结束 方法

	// ===== 判断文件存在且非空（@code 直接取 length，规避长整数在结绳层的比较限制） =====
	方法 文件非空(路径 : 文本) : 逻辑型
		@code
		java.io.File f = new java.io.File(#路径);
		return f.exists() && f.length() > 0;
		@end
	结束 方法

	// ===== 完整性校验：源与目标都存在且字节长度一致（写一半/被中断判失败） =====
	方法 长度一致(源路径 : 文本, 目标路径 : 文本) : 逻辑型
		@code
		try {
			java.io.File s = new java.io.File(#源路径);
			java.io.File d = new java.io.File(#目标路径);
			return s.exists() && d.exists() && s.length() == d.length();
		} catch (Throwable t) {
			#<日志工具.记录>("启动窗口.t 异常：" + t.toString()); return false; }
		@end
	结束 方法

	// ===== 目录存在性判断：Java File 读不到时，Shizuku 已授权改 shell [ -d ] 判断，避免误报 /Android/data 目录不存在 =====
	方法 目录存在可访问(目录路径 : 文本) : 逻辑型
		@code
		try {
			java.io.File d = new java.io.File(#目录路径);
			if (d.exists() && d.isDirectory()) return true;
		} catch (Throwable t) {
			#<日志工具.记录>("启动窗口.t 异常：" + t.toString()); }
		@end
		如果 Shizuku已授权() 则
			变量 shell输出 : 文本 = Shizuku执行命令("[ -d " + 壳转义(目录路径) + " ] && echo OK")
			如果 shell输出.寻找文本("exit=0") >= 0 且 shell输出.寻找文本("OK") >= 0 则
				返回 真
			结束 如果
		结束 如果
		返回 假
	结束 方法

	// ===== Shizuku 是否已授权（未连接 / 旧版本 / 异常均视为未授权） =====
	方法 Shizuku已授权() : 逻辑型
		@code
		try {
			if (rikka.shizuku.Shizuku.isPreV11()) return false;
			return rikka.shizuku.Shizuku.checkSelfPermission() == android.content.pm.PackageManager.PERMISSION_GRANTED;
		} catch (Throwable t) {
			#<日志工具.记录>("启动窗口.t 异常：" + t.toString()); return false; }
		@end
	结束 方法

	// ===== 经 Shizuku shell 执行命令，返回输出与退出码 =====
	// stderr 独立线程排空，避免错误输出占满管道缓冲区反向阻塞；waitFor 加 15 秒超时保护，命令卡死可恢复
	方法 Shizuku执行命令(命令 : 文本) : 文本
		@code
		String cmd = #命令;
		try {
			android.os.IBinder binder = rikka.shizuku.Shizuku.getBinder();
			if (binder == null) return "ERR binder null";
			moe.shizuku.server.IShizukuService service = moe.shizuku.server.IShizukuService.Stub.asInterface(binder);
			String[] argv = {"sh", "-c", cmd};
			final moe.shizuku.server.IRemoteProcess p = service.newProcess(argv, null, null);
			final StringBuilder err = new StringBuilder();
			Thread errThread = new Thread(new Runnable() {
				public void run() {
					try {
						android.os.ParcelFileDescriptor epfd = p.getErrorStream();
						if (epfd != null) {
							java.io.FileInputStream fe = new java.io.FileInputStream(epfd.getFileDescriptor());
							byte[] b = new byte[4096];
							int m;
							while ((m = fe.read(b)) > 0) err.append(new String(b, 0, m, "UTF-8"));
						}
					} catch (Throwable ignore) {
						#<日志工具.记录>("启动窗口.t 异常：" + ignore.toString()); }
				}
			});
			errThread.start();
			final StringBuilder sb = new StringBuilder();
			android.os.ParcelFileDescriptor inPfd = p.getInputStream();
			if (inPfd != null) {
				java.io.FileInputStream fis = new java.io.FileInputStream(inPfd.getFileDescriptor());
				byte[] buf = new byte[4096];
				int n;
				while ((n = fis.read(buf)) > 0) sb.append(new String(buf, 0, n, "UTF-8"));
			}
			final java.util.concurrent.atomic.AtomicInteger codeRef = new java.util.concurrent.atomic.AtomicInteger(-1);
			Thread waitThread = new Thread(new Runnable() {
				public void run() {
					try { codeRef.set(p.waitFor()); } catch (Throwable t) { android.util.Log.e("VoicePack", t.toString()); #<日志工具.记录>("VoicePack：" + t.toString()); }
				}
			});
			waitThread.start();
			waitThread.join(15000);
			if (waitThread.isAlive()) {
				try { p.destroy(); } catch (Throwable ignore) {
					#<日志工具.记录>("启动窗口.t 异常：" + ignore.toString()); }
				return "ERR timeout";
			}
			errThread.join(1000);
			try { p.destroy(); } catch (Throwable ignore) {
				#<日志工具.记录>("启动窗口.t 异常：" + ignore.toString()); }
			return sb.toString() + err.toString() + " [exit=" + codeRef.get() + "]";
		} catch (Throwable t) {
			#<日志工具.记录>("启动窗口.t 异常：" + t.toString());
			return "ERR " + t.toString();
		}
		@end
	结束 方法

	// ===== 取当前时间戳（毫秒，用于备份目录名） =====
	方法 取时间戳() : 文本
		@code
		return String.valueOf(System.currentTimeMillis());
		@end
	结束 方法

	// ===== 覆盖前备份：同一替换批次共用一个时间戳根目录，包名作子目录；返回备份是否成功（开关关/目标不存在视为成功） =====
	方法 备份目标文件(目标文件 : 文本, 语音包名 : 文本, 批次根目录 : 文本) : 逻辑型
		变量 开关 : 文本 = 共享数据.取文本("覆盖备份开关", "真")
		如果 开关 != "真" 则
			返回 真
		结束 如果
		如果 文件操作.文件是否存在(目标文件) == 假 则
			返回 真
		结束 如果
		变量 安全包名 : 文本 = 语音包名.替换("/", "_").替换(":", "_").删首尾空()
		如果 安全包名.为空() 则
			安全包名 = "未命名包"
		结束 如果
		变量 备份目录 : 文本 = 批次根目录 + "/" + 安全包名
		文件操作.创建目录(备份目录)
		变量 备份文件 : 文本 = 备份目录 + "/" + 文件操作.取文件名(目标文件)
		如果 按通道复制(目标文件, 备份文件) 则
			日志工具.记录("已备份 " + 文件操作.取文件名(目标文件) + " → " + 备份目录)
			返回 真
		否则
			日志工具.记录("备份失败 " + 目标文件 + " → " + 备份文件)
			返回 假
		结束 如果
	结束 方法

	// ===== 多通道复制：Shizuku 已授权走 Shizuku shell → Root su → 普通 File API =====
	// 原子换入：先写到 .part 临时文件，校验长度一致后再 rename 覆盖目标，避免原地截断写坏被占用的 bank
	// ===== Root 判定：不能只看 su 存在，要真的提权成功（su -c id 含 uid=0） =====
	方法 有Root() : 逻辑型
		@code
		try {
			final java.lang.Process p = java.lang.Runtime.getRuntime().exec(new String[]{"su", "-c", "id"});
			final StringBuilder sb = new StringBuilder();
			Thread rd = new Thread(new Runnable() {
				public void run() {
					try {
						java.io.BufferedReader br = new java.io.BufferedReader(new java.io.InputStreamReader(p.getInputStream()));
						String l;
						while ((l = br.readLine()) != null) sb.append(l).append("\n");
					} catch (Throwable t2) { }
				}
			});
			rd.start();
			rd.join(3000);
			try { p.destroy(); } catch (Throwable t3) { }
			return sb.indexOf("uid=0") >= 0;
		} catch (Throwable t) {
			#<日志工具.记录>("启动窗口.t 异常：" + t.toString()); return false; }
		@end
	结束 方法

	// ===== 替换前可写探针：在目标目录试写 .vp_probe 再删 =====
	方法 目标可写探测(目录 : 文本) : 逻辑型
		如果 Shizuku已授权() 则
			变量 探针 : 文本 = 目录 + "/.vp_probe"
			变量 输出 : 文本 = Shizuku执行命令("touch " + 壳转义(探针) + " && rm -f " + 壳转义(探针) + " && echo OK")
			如果 输出.寻找文本("exit=0") >= 0 且 输出.寻找文本("OK") >= 0 则
				返回 真
			结束 如果
			返回 假
		结束 如果
		@code
		try {
			java.io.File f = new java.io.File(#目录, ".vp_probe");
			f.createNewFile();
			boolean ok = f.exists();
			f.delete();
			return ok;
		} catch (Throwable t) {
			#<日志工具.记录>("启动窗口.t 异常：" + t.toString()); return false; }
		@end
	结束 方法

	方法 按通道复制(源路径 : 文本, 目标路径 : 文本) : 逻辑型
		上次复制失败原因 = ""
		变量 临时路径 : 文本 = 目标路径 + ".part"
		如果 Shizuku已授权() 则
			变量 命令 : 文本 = "cp -f " + 壳转义(源路径) + " " + 壳转义(临时路径) + " && mv -f " + 壳转义(临时路径) + " " + 壳转义(目标路径)
			变量 输出 : 文本 = Shizuku执行命令(命令)
			如果 输出.寻找文本("exit=0") < 0 则
				上次复制失败原因 = "Shizuku 执行失败：" + 输出
				返回 假
			结束 如果
			// 目标在 /Android/data 等 App 不可见区，Java File.length 读不到会误判；以 shell 退出码 exit=0 为准
			返回 真
		结束 如果
		如果 有Root() 则
			ROOT操作.执行ROOT命令("cp -f " + 壳转义(源路径) + " " + 壳转义(临时路径) + " && mv -f " + 壳转义(临时路径) + " " + 壳转义(目标路径))
			// Root 通道以命令执行结果为准，不用 Java File.length 跨权限区比对
			返回 真
		结束 如果
		变量 复制结果 : 逻辑型 = 文件操作.复制文件(源路径, 临时路径)
		如果 复制结果 == 假 则
			上次复制失败原因 = "文件复制失败（App 无权写目标目录）"
			返回 假
		结束 如果
		如果 长度一致(源路径, 临时路径) == 假 则
			上次复制失败原因 = "写入后长度不一致"
			返回 假
		结束 如果
		如果 临时文件换入(临时路径, 目标路径) == 假 则
			上次复制失败原因 = "重命名换入失败"
			返回 假
		结束 如果
		返回 真
	结束 方法

	// ===== File 通道：临时文件校验通过后 rename 原子换入目标 =====
	方法 临时文件换入(临时路径 : 文本, 目标路径 : 文本) : 逻辑型
		@code
		try {
			java.io.File part = new java.io.File(#临时路径);
			java.io.File dst = new java.io.File(#目标路径);
			if (dst.exists()) { dst.delete(); }
			return part.renameTo(dst);
		} catch (Throwable t) {
			#<日志工具.记录>("启动窗口.t 异常：" + t.toString()); return false; }
		@end
	结束 方法

	// ===== 复制已勾选语音包内的 .bank 到目标目录；完成后弹窗汇总成功/失败与失败清单 =====
	方法 执行复制到目标(目标目录 : 文本)
		进行中 = 真
		失败清单.清空()
		// ===== 先数一遍要替换的 .bank 总数，用于进度条 =====
		替换总数 = 0
		循环(统计包索引, 0, 包名集合.长度)
			如果 包已勾选(包名集合[统计包索引]) 则
				变量 统计文件集 : 文本集合 = 文件操作.取子文件集合2(包目录集合[统计包索引], 文件操作.文件排序_名称排序, 真)
				循环(统计文件集 -> 统计文件)
						如果 文件操作.是否为目录(统计文件) == 假 则
							如果 文件操作.取文件后缀名(统计文件).到小写() == "bank" 则
								替换总数 = 替换总数 + 1
							结束 如果
						结束 如果
					结束 循环
			结束 如果
		结束 循环
		如果 替换总数 <= 0 则
			变量 _V112 : 文本 = 语言工具.文案("没有勾选任何语音包，请先在设置里勾选", "沒有勾選任何語音包，請先在設定裡勾選", "No packs selected. Choose packs in settings first.", "パックが未選択です。設定で選択してください。", "Пакеты не выбраны. Выберите их в настройках.", "Nenhum pacote selecionado. Escolha nos ajustes.", "کوئی پیک منتخب نہیں، پہلے ترتیبات میں منتخب کریں")
			置状态(_V112)
			进度条1.可视 = 假
			进行中 = 假
			返回
		结束 如果
		已替换数 = 0
		进度条1.最大进度 = 替换总数
		进度条1.进度 = 0
		@code
		final android.view.View pbShow = #进度条1.getView();
		if (pbShow != null) { pbShow.setVisibility(android.view.View.VISIBLE); }
		@end
		流程处理.提交到新线程运行()
			容错处理()
			变量 成功数 : 整数 = 0
			变量 失败数 : 整数 = 0
			变量 备份失败数 : 整数 = 0
			变量 批次根目录 : 文本 = 备份根目录 + "/" + 取时间戳()
			文件操作.创建目录(批次根目录)
			循环(包索引, 0, 包名集合.长度)
				如果 包已勾选(包名集合[包索引]) 则
					变量 包目录 : 文本 = 包目录集合[包索引]
					变量 当前包名 : 文本 = 包名集合[包索引]
					变量 包内文件 : 文本集合 = 文件操作.取子文件集合2(包目录, 文件操作.文件排序_名称排序, 真)
					循环(包内文件 -> 文件路径)
						如果 文件操作.是否为目录(文件路径) == 假 则
							变量 后缀 : 文本 = 文件操作.取文件后缀名(文件路径).到小写()
							如果 后缀 == "bank" 则
								变量 文件名 : 文本 = 文件操作.取文件名(文件路径)
								变量 目标路径 : 文本 = 目标目录 + "/" + 文件名
								变量 备份结果 : 逻辑型 = 备份目标文件(目标路径, 当前包名, 批次根目录)
								如果 备份结果 == 假 则
									备份失败数 = 备份失败数 + 1
									失败清单.添加成员(当前包名 + " / " + 文件名 + "（备份失败）")
								结束 如果
								变量 结果 : 逻辑型 = 按通道复制(文件路径, 目标路径)
								如果 结果 则
									成功数 = 成功数 + 1
								否则
									失败数 = 失败数 + 1
									如果 上次复制失败原因.为空() 则
										失败清单.添加成员(当前包名 + " / " + 文件名)
									否则
										失败清单.添加成员(当前包名 + " / " + 文件名 + "：" + 上次复制失败原因)
									结束 如果
								结束 如果
								已替换数 = 已替换数 + 1
								变量 进度副本 : 整数 = 已替换数
								变量 替换文案 : 文本 = 语言工具.文案("正在替换 " + 已替换数 + "/" + 替换总数 + "：" + 当前包名 + " / " + 文件名, "正在替換 " + 已替换数 + "/" + 替换总数 + "：" + 当前包名 + " / " + 文件名, "Replacing " + 已替换数 + "/" + 替换总数 + ": " + 当前包名 + " / " + 文件名, "置換中 " + 已替换数 + "/" + 替换总数 + "：" + 当前包名 + " / " + 文件名, "Замена " + 已替换数 + "/" + 替换总数 + ": " + 当前包名 + " / " + 文件名, "Substituindo " + 已替换数 + "/" + 替换总数 + ": " + 当前包名 + " / " + 文件名, "تبدیل جاری " + 已替换数 + "/" + 替换总数 + ": " + 当前包名 + " / " + 文件名)
								流程处理.提交到主线程运行2()
									进度条1.进度 = 进度副本
									置状态(替换文案)
								结束提交到主线程()
							结束 如果
						结束 如果
					结束 循环
				结束 如果
			结束 循环

			变量 成功 : 整数 = 成功数
			变量 失败 : 整数 = 失败数
			变量 备份失败 : 整数 = 备份失败数
			流程处理.提交到主线程运行2()
				进行中 = 假
				进度条1.进度 = 进度条1.最大进度
				@code
				final android.view.View pbHide = #进度条1.getView();
				if (pbHide != null) { pbHide.postDelayed(new Runnable() { public void run() { pbHide.setVisibility(android.view.View.GONE); } }, 800); }
				@end
				变量 _V113 : 文本 = 语言工具.文案("替换完成：成功 " + 成功 + "，失败 " + 失败, "替換完成：成功 " + 成功 + "，失敗 " + 失败, "Done: " + 成功 + " ok, " + 失败 + " failed", "置換完了：成功 " + 成功 + "、失敗 " + 失败, "Готово: успешно " + 成功 + ", ошибок " + 失败, "Concluído: " + 成功 + " ok, " + 失败 + " falhas", "مکمل: کامیاب " + 成功 + "، ناکام " + 失败)
				置状态(_V113)
				日志工具.记录("替换完成：成功 " + 成功 + "，失败 " + 失败 + "，备份失败 " + 备份失败 + "，目标目录 " + 目标目录)
				弹出替换汇总(成功, 失败, 备份失败)
			结束提交到主线程()
			结束容错()
			进行中 = 假
		结束提交到新线程()
	结束 方法

	// ===== 替换结果汇总弹窗：成功/失败/备份失败数 + 失败文件清单 =====
	方法 弹出替换汇总(成功 : 整数, 失败 : 整数, 备份失败 : 整数)
		@code
		final android.app.Activity act = this;
		final int ok = #成功;
		final int bad = #失败;
		final int backupBad = #备份失败;
		StringBuilder msg = new StringBuilder();
		msg.append(#<语言工具.文案>("成功 " + ok + " 个", "成功 " + ok + " 個", "Success " + ok, "成功 " + ok + " 件", "Успешно: " + ok, "Sucesso: " + ok, "کامیاب: " + ok));
		if (ok == 0) {
			msg.append(#<语言工具.文案>("：未替换到任何 .bank 文件。若目标目录是空的，请先进入游戏一次；否则请检查语音包内文件层级（是否多套了一层目录）。", "：未替換到任何 .bank 檔案。若目標目錄是空的，請先進入遊戲一次；否則請檢查語音包內文件層級（是否多套了一層目錄）。", ": No .bank file was replaced. If the target folder is empty, enter the game once first; otherwise check the pack's folder nesting.", "：.bank ファイルが一つも置換されませんでした。パックのフォルダ階層を確認してください。", "：Не заменено ни одного .bank файла. Проверьте вложенность папок пакета.", "：Nenhum arquivo .bank foi substituído. Verifique a hierarquia de pastas.", "：کوئی .bank فائل تبدیل نہیں ہوئی۔ پیک کی فولڈر سطح بندی کو چیک کریں۔"));
		} else if (bad > 0) {
			msg.append(#<语言工具.文案>("，失败 " + bad + " 个\n\n失败文件：\n", "，失敗 " + bad + " 個\n\n失敗檔案：\n", ", failed " + bad + "\n\nFailed files:\n", "、失敗 " + bad + " 件\n\n失敗ファイル：\n", "，ошибок: " + bad + "\n\nФайлы с ошибками:\n", ", falhas: " + bad + "\n\nArquivos com falha:\n", "، ناکام " + bad + "\n\nناکام فائلیں:\n"));
			for (int i = 0; i < #失败清单.size(); i++) {
				msg.append("· ").append(#失败清单.get(i)).append("\n");
			}
			msg.append(#<语言工具.文案>("\n失败多为通道未授权、存储权限不足或目标目录不可写，请在设置页检查 Shizuku / Root / 所有文件访问。", "\n失敗多為通道未授權、儲存權限不足或目標目錄不可寫，請在設定頁檢查 Shizuku / Root / 所有檔案存取。", "\nMost failures are missing authorization, insufficient storage permission, or an unwritable target folder. Check Shizuku / Root / All files access in settings.", "\n失敗の多くは権限未許可・ストレージ権限不足・書き込み不可が原因です。設定で Shizuku / Root / 全ファイルアクセスを確認してください。", "\nЧаще всего причина — нет прав, мало прав хранилища или папка только для чтения. Проверьте Shizuku / Root / доступ ко всем файлам.", "\nAs falhas geralmente são permissão não concedida, armazenamento sem permissão ou pasta sem escrita. Verifique Shizuku / Root / acesso a todos os arquivos.", "\nزیادہ تر ناکامیاں اجازت نہ ہونے، اسٹوریج اجازت کی کمی یا فولڈر میں تحریر نہ ہونے سے ہیں۔ ترتیبات میں Shizuku / Root / تمام فائلوں تک رسائی چیک کریں۔"));
		} else {
			msg.append(#<语言工具.文案>("，全部替换完成。", "，全部替換完成。", ", all replacements done.", "、すべて置換完了。", "，замена полностью завершена.", "，substituição concluída.", "، تمام تبدیلیاں مکمل۔"));
		}
		if (backupBad > 0) {
			msg.append(#<语言工具.文案>("\n另有 " + backupBad + " 个原文件备份失败，建议手动留存。", "\n另有 " + backupBad + " 個原檔案備份失敗，建議手動留存。", "\n" + backupBad + " original file(s) failed to back up; keep a manual copy.", "\n" + backupBad + " 個の元ファイルのバックアップに失敗しました。手動で保存してください。", "\nНе удалось создать резервную копию " + backupBad + " исходных файлов.", "\nFalha no backup de " + backupBad + " arquivos originais.", "\n" + backupBad + " اصل فائلوں کا بیک اپ ناکام۔ دستی محفوظ کریں۔"));
		}
		android.app.AlertDialog.Builder b = new android.app.AlertDialog.Builder(act);
		b.setTitle(ok == 0
			? #<语言工具.文案>("未替换", "未替換", "Nothing replaced", "未置換", "Ничего не заменено", "Nada substituído", "کوئی تبدیلی نہیں")
			: bad > 0
			? #<语言工具.文案>("替换完成（有失败项）", "替換完成（有失敗項）", "Replace finished (with failures)", "置換完了（失敗あり）", "Замена завершена (с ошибками)", "Substituição concluída (com falhas)", "تبدیلی مکمل (ناکامیاں)")
			: #<语言工具.文案>("替换完成", "替換完成", "Replace finished", "置換完了", "Замена завершена", "Substituição concluída", "تبدیلی مکمل"));
		b.setMessage(msg.toString());
		b.setPositiveButton(#<语言工具.文案>("知道了", "知道了", "OK", "OK", "Понятно", "Entendi", "ٹھیک ہے"), null);
		#<弹窗辅助.暗色化>(b.show());
		@end
	结束 方法

	// ===== 删除选中语音包（递归删除包文件夹，二次确认） =====
	方法 删除选中包()
		如果 已选包索引 < 0 或 已选包索引 >= 包名集合.长度 则
			变量 _V114 : 文本 = 语言工具.文案("请先在列表选择要删除的语音包", "請先在列表選擇要刪除的語音包", "Select a pack to delete first", "削除するパックを先に選択してください", "Сначала выберите пакет для удаления", "Selecione um pacote para excluir", "پہلے حذف کرنے کے لیے پیک منتخب کریں")
			置状态(_V114)
			返回
		结束 如果
		@code
		final android.app.Activity act = this;
		final String dir = #包目录集合.get(#已选包索引);
		final String name = #包名集合.get(#已选包索引);
		android.app.AlertDialog.Builder bb1 = new android.app.AlertDialog.Builder(act)
			.setTitle(#<语言工具.文案>("删除语音包", "刪除語音包", "Delete voice pack", "音声パックを削除", "Удалить пакет", "Excluir pacote", "پیک حذف کریں"))
			.setMessage(#<语言工具.文案>("确定删除「" + name + "」及其全部文件吗？\n目录：", "確定刪除「" + name + "」及其全部檔案嗎？\n目錄：", "Delete \"" + name + "\" and all its files?\nFolder: ", "「" + name + "」とその全ファイルを削除しますか？\nフォルダ：", "«" + name + "» и все его файлы?\nПапка: ", "\"" + name + "\" e todos os arquivos?\nPasta: ", "«" + name + "» اور اس کی تمام فائلیں حذف کریں؟\nفولڈر: ") + dir + #<语言工具.文案>("\n此操作不可恢复。", "\n此操作不可復原。", "\nThis cannot be undone.", "\nこの操作は元に戻せません。", "\nДействие необратимо.", "\nEsta ação não pode ser desfeita.", "\nیہ عمل واپس نہیں ہو سکتا۔"))
			.setPositiveButton(#<语言工具.文案>("删除", "刪除", "Delete", "削除", "Удалить", "Excluir", "حذف کریں"), new android.content.DialogInterface.OnClickListener() {
				public void onClick(android.content.DialogInterface d, int w) {
					boolean ok = #<文件操作.删除文件>(dir);
					android.app.AlertDialog.Builder b2 = new android.app.AlertDialog.Builder(act);
					b2.setTitle(ok
						? #<语言工具.文案>("已删除", "已刪除", "Deleted", "削除しました", "Удалено", "Excluído", "حذف ہو گیا")
						: #<语言工具.文案>("删除失败", "刪除失敗", "Delete failed", "削除に失敗", "Ошибка удаления", "Falha ao excluir", "حذف ناکام"));
					b2.setMessage(ok
						? #<语言工具.文案>("已删除「" + name + "」，请点「扫描查看」刷新列表。", "已刪除「" + name + "」，請點「掃描查看」重新整理列表。", "Deleted \"" + name + "\". Tap \"Scan\" to refresh the list.", "「" + name + "」を削除しました。「スキャン」で一覧を更新してください。", "«" + name + "» удалён. Нажмите «Сканировать», чтобы обновить список.", "\"" + name + "\" excluído. Toque em \"Escanear\" para atualizar a lista.", "«" + name + "» حذف ہو گیا۔ فہرست تازہ کرنے کے لیے «اسکین» دبائیں۔")
						: #<语言工具.文案>("删除失败，请检查目录权限后重试。", "刪除失敗，請檢查目錄權限後重試。", "Delete failed. Check folder permissions and try again.", "削除に失敗しました。フォルダの権限を確認して再試行してください。", "Не удалось удалить. Проверьте права на папку и повторите.", "Falha ao excluir. Verifique as permissões da pasta e tente de novo.", "حذف ناکام۔ فولڈر کی اجازت چیک کر کے دوبارہ کوشش کریں۔"));
					b2.setPositiveButton(#<语言工具.文案>("知道了", "知道了", "OK", "OK", "Понятно", "Entendi", "ٹھیک ہے"), null);
					#<弹窗辅助.暗色化>(b2.show());
				}
			})
			.setNegativeButton(#<语言工具.文案>("取消", "取消", "Cancel", "キャンセル", "Отмена", "Cancelar", "منسوخ"), null)
			;
			#<弹窗辅助.暗色化>(bb1.show());
		@end
	结束 方法

	// ===== 编辑选中包信息：改名称（同步文件夹名与 info 标题）+ 说明回写 info.txt =====
	方法 编辑选中包信息()
		如果 已选包索引 < 0 或 已选包索引 >= 包名集合.长度 则
			变量 _V115 : 文本 = 语言工具.文案("请先在列表选择要编辑的语音包", "請先在列表選擇要編輯的語音包", "Select a pack to edit first", "編集するパックを先に選択してください", "Сначала выберите пакет для правки", "Selecione um pacote para editar", "پہلے ترمیم کے لیے پیک منتخب کریں")
			置状态(_V115)
			返回
		结束 如果
		@code
		final android.app.Activity act = this;
		final String oldDir = #包目录集合.get(#已选包索引);
		final String oldName = #包名集合.get(#已选包索引);
		final String oldDesc = PackHelper.readDesc(oldDir);
		final java.util.List<java.io.File> bankFiles = new java.util.ArrayList<java.io.File>();
		java.io.File[] bfs = new java.io.File(oldDir).listFiles();
		if (bfs != null) {
			for (java.io.File bf : bfs) {
				if (bf.isFile() && bf.getName().toLowerCase().endsWith(".bank")) bankFiles.add(bf);
			}
		}
		android.widget.LinearLayout box = new android.widget.LinearLayout(act);
		box.setOrientation(android.widget.LinearLayout.VERTICAL);
		int pad = #<像素操作.DP到PX>(16);
		box.setPadding(pad, pad, pad, pad);
		final android.widget.EditText etName = new android.widget.EditText(act);
		etName.setHint(#<语言工具.文案>("名称（文件夹名）", "名稱（資料夾名）", "Name (folder name)", "名前（フォルダ名）", "Имя (название папки)", "Nome (pasta)", "نام (فولڈر نام)"));
		etName.setText(oldName);
		final android.widget.EditText etDesc = new android.widget.EditText(act);
		etDesc.setHint(#<语言工具.文案>("说明（可留空，留空沿用原说明或默认文案）", "說明（可留空，留空沿用原說明或預設文案）", "Notes (optional; empty keeps the old notes or the default text)", "説明（空欄可。空欄なら元の説明または既定の文面を使用）", "Описание (можно пусто; пусто = прежнее описание или текст по умолчанию)", "Notas (opcional; vazio mantém as notas antigas ou o texto padrão)", "وضاحت (خالی چھوڑ سکتے ہیں؛ خالی = پرانی وضاحت یا ڈیفالٹ متن)"));
		etDesc.setText(oldDesc);
		etDesc.setMinLines(3);
		final java.util.List<android.widget.EditText> bankEdits = new java.util.ArrayList<android.widget.EditText>();
		for (java.io.File bf : bankFiles) {
			android.widget.EditText eBank = new android.widget.EditText(act);
			eBank.setHint(#<语言工具.文案>("Bank 文件名（留空不改名）", "Bank 檔名（留空不改名）", "Bank file name (leave empty to keep)", "Bank ファイル名（空欄で変更しない）", "Имя файла bank (пусто = не менять)", "Nome do banco (vazio mantém)", "بینک فائل نام (خالی = تبدیل نہیں)"));
			eBank.setText(bf.getName());
			box.addView(eBank);
			bankEdits.add(eBank);
		}
		box.addView(etName);
		box.addView(etDesc);
		android.app.AlertDialog.Builder bb2 = new android.app.AlertDialog.Builder(act)
			.setTitle(#<语言工具.文案>("编辑包信息", "編輯包資訊", "Edit pack info", "パック情報を編集", "Изменить информацию пакета", "Editar informações do pacote", "پیک معلومات میں ترمیم"))
			.setView(box)
			.setPositiveButton(#<语言工具.文案>("保存", "儲存", "Save", "保存", "Сохранить", "Salvar", "محفوظ کریں"), new android.content.DialogInterface.OnClickListener() {
				public void onClick(android.content.DialogInterface d, int w) {
					String name = etName.getText().toString().trim();
					String desc = etDesc.getText().toString().trim();
					if (name.isEmpty() || name.matches(".*[/\\\\:*?\"<>|].*")) {
						android.app.AlertDialog.Builder bc1 = new android.app.AlertDialog.Builder(act).setTitle(#<语言工具.文案>("名称不合法", "名稱不合法", "Invalid name", "無効な名前", "Недопустимое имя", "Nome inválido", "غلط نام"))
							.setMessage(#<语言工具.文案>("名称不能为空，且不能含 / : * ? \" < > | 等字符。", "名稱不能為空，且不能含 / : * ? \" < > | 等字元。", "Name cannot be empty or contain / : * ? \" < > |.", "名前は空にできません。/ : * ? \" < > | などの文字は使えません。", "Имя не может быть пустым и не должно содержать / : * ? \" < > |.", "O nome não pode ficar vazio nem conter / : * ? \" < > |.", "نام خالی نہیں ہو سکتا اور / : * ? \" < > | شامل نہیں ہو سکتے۔"))
							.setPositiveButton(#<语言工具.文案>("知道了", "知道了", "OK", "OK", "Понятно", "Entendi", "ٹھیک ہے"), null);
							#<弹窗辅助.暗色化>(bc1.show());
						return;
					}
					java.io.File target = new java.io.File(oldDir);
					if (!name.equals(oldName)) {
						java.io.File parent = target.getParentFile();
						java.io.File newF = new java.io.File(parent, name);
						if (newF.exists()) {
							android.app.AlertDialog.Builder bc2 = new android.app.AlertDialog.Builder(act).setTitle(#<语言工具.文案>("已存在同名包", "已存在同名包", "Pack with this name exists", "同じ名前のパックが存在します", "Пакет с таким именем уже есть", "Já existe pacote com esse nome", "اسی نام کا پیک موجود ہے"))
								.setMessage(#<语言工具.文案>("母目录下已存在同名文件夹：", "母目錄下已存在同名資料夾：", "A folder with this name already exists: ", "元フォルダに同名フォルダがあります：", "В папке уже есть папка с таким именем: ", "Já existe uma pasta com esse nome: ", "سورس فولڈر میں اسی نام کا فولڈر موجود ہے: ") + name).setPositiveButton(#<语言工具.文案>("知道了", "知道了", "OK", "OK", "Понятно", "Entendi", "ٹھیک ہے"), null);
								#<弹窗辅助.暗色化>(bc2.show());
							return;
						}
						if (!target.renameTo(newF)) {
							android.app.AlertDialog.Builder bc3 = new android.app.AlertDialog.Builder(act).setTitle(#<语言工具.文案>("重命名失败", "重新命名失敗", "Rename failed", "名前の変更に失敗", "Ошибка переименования", "Falha ao renomear", "نام تبدیل ناکام"))
								.setMessage(#<语言工具.文案>("改名失败，请检查目录权限后重试。", "改名失敗，請檢查目錄權限後重試。", "Rename failed. Check folder permissions and try again.", "名前の変更に失敗しました。権限を確認して再試行してください。", "Не удалось переименовать. Проверьте права и повторите.", "Falha ao renomear. Verifique as permissões e tente de novo.", "نام تبدیل ناکام۔ اجازت چیک کر کے دوبارہ کوشش کریں۔")).setPositiveButton(#<语言工具.文案>("知道了", "知道了", "OK", "OK", "Понятно", "Entendi", "ٹھیک ہے"), null);
								#<弹窗辅助.暗色化>(bc3.show());
							return;
						}
						target = newF;
					}
					for (int bi = 0; bi < bankFiles.size(); bi++) {
						String oldBankName = bankFiles.get(bi).getName();
						String newBankName = bankEdits.get(bi).getText().toString().trim();
						if (newBankName.isEmpty() || newBankName.equals(oldBankName)) continue;
						if (newBankName.matches(".*[/\\\\:*?\"<>|].*")) {
							android.app.AlertDialog.Builder bcB = new android.app.AlertDialog.Builder(act).setTitle(#<语言工具.文案>("Bank 名称不合法", "Bank 名稱不合法", "Invalid bank name", "無効な Bank 名", "Недопустимое имя bank", "Nome do banco inválido", "غلط بینک نام"))
								.setMessage(#<语言工具.文案>("Bank 文件名不能含 / : * ? \" < > | 等字符。", "Bank 檔名不能含 / : * ? \" < > | 等字元。", "Bank name cannot contain / : * ? \" < > |.", "Bank 名前に / : * ? \" < > | などの文字は使えません。", "Имя bank не должно содержать / : * ? \" < > |.", "O nome do banco não pode conter / : * ? \" < > |.", "بینک نام میں / : * ? \" < > | شامل نہیں ہو سکتے۔"))
								.setPositiveButton(#<语言工具.文案>("知道了", "知道了", "OK", "OK", "Понятно", "Entendi", "ٹھیک ہے"), null);
							#<弹窗辅助.暗色化>(bcB.show());
							return;
						}
						if (!newBankName.toLowerCase().endsWith(".bank")) newBankName = newBankName + ".bank";
						java.io.File oldBankFile = new java.io.File(target, oldBankName);
						if (!oldBankFile.exists()) continue;
						java.io.File newBank = new java.io.File(target, newBankName);
						if (newBank.exists()) {
							android.app.AlertDialog.Builder bcB2 = new android.app.AlertDialog.Builder(act).setTitle(#<语言工具.文案>("已存在同名 Bank", "已存在同名 Bank", "Bank with this name exists", "同じ名前の Bank が存在します", "Bank с таким именем уже есть", "Já existe banco com esse nome", "اسی نام کا بینک موجود ہے"))
								.setMessage(#<语言工具.文案>("包内已存在同名 Bank 文件：", "包內已存在同名 Bank 檔案：", "A bank file with this name already exists: ", "パック内に同名の Bank ファイルがあります：", "В пакете уже есть bank-файл с таким именем: ", "Já existe um arquivo banco com esse nome: ", "پیک میں اسی نام کی بینک فائل موجود ہے: ") + newBankName).setPositiveButton(#<语言工具.文案>("知道了", "知道了", "OK", "OK", "Понятно", "Entendi", "ٹھیک ہے"), null);
							#<弹窗辅助.暗色化>(bcB2.show());
							return;
						}
						if (!oldBankFile.renameTo(newBank)) {
							android.app.AlertDialog.Builder bcB3 = new android.app.AlertDialog.Builder(act).setTitle(#<语言工具.文案>("Bank 改名失败", "Bank 改名失敗", "Bank rename failed", "Bank 名前の変更に失敗", "Не удалось переименовать bank", "Falha ao renomear banco", "بینک نام تبدیل ناکام"))
								.setMessage(#<语言工具.文案>("Bank 改名失败，请检查目录权限后重试。", "Bank 改名失敗，請檢查目錄權限後重試。", "Bank rename failed. Check folder permissions and try again.", "Bank 名前の変更に失敗しました。権限を確認して再試行してください。", "Не удалось переименовать bank. Проверьте права и повторите.", "Falha ao renomear o banco. Verifique as permissões e tente de novo.", "بینک نام تبدیل ناکام۔ اجازت چیک کر کے دوبارہ کوشش کریں۔")).setPositiveButton(#<语言工具.文案>("知道了", "知道了", "OK", "OK", "Понятно", "Entendi", "ٹھیک ہے"), null);
							#<弹窗辅助.暗色化>(bcB3.show());
							return;
						}
					}
					if (desc.isEmpty()) desc = oldDesc.isEmpty() ? #<语言工具.文案>("这个语音包很神秘，创建他的人什么都没说……", "這個語音包很神祕，建立他的人什麼都沒說……", "This pack is a mystery; its creator said nothing…", "このパックは謎です。作成者は何も語っていません…", "Этот пакет — загадка: создатель ничего не сказал…", "Este pacote é um mistério; o criador não disse nada…", "یہ پیک ایک معمہ ہے، بنانے والے نے کچھ نہیں بتایا…") : oldDesc;
					boolean ok = PackHelper.writeInfo(target.getAbsolutePath(), name, desc);
					android.app.AlertDialog.Builder b2 = new android.app.AlertDialog.Builder(act);
					b2.setTitle(ok
						? #<语言工具.文案>("已保存", "已儲存", "Saved", "保存しました", "Сохранено", "Salvo", "محفوظ ہو گیا")
						: #<语言工具.文案>("保存失败", "儲存失敗", "Save failed", "保存に失敗", "Ошибка сохранения", "Falha ao salvar", "محفوظ کرنا ناکام"));
					b2.setMessage(ok
						? #<语言工具.文案>("包信息已保存，请点「扫描查看」刷新列表。", "包資訊已儲存，請點「掃描查看」重新整理列表。", "Pack info saved. Tap \"Scan\" to refresh the list.", "パック情報を保存しました。「スキャン」で一覧を更新してください。", "Информация сохранена. Нажмите «Сканировать», чтобы обновить список.", "Informações salvas. Toque em \"Escanear\" para atualizar a lista.", "پیک معلومات محفوظ ہو گئیں۔ فہرست تازہ کرنے کے لیے «اسکین» دبائیں۔")
						: #<语言工具.文案>("保存失败，请检查目录权限后重试。", "儲存失敗，請檢查目錄權限後重試。", "Save failed. Check folder permissions and try again.", "保存に失敗しました。権限を確認して再試行してください。", "Не удалось сохранить. Проверьте права на папку и повторите.", "Falha ao salvar. Verifique as permissões da pasta e tente de novo.", "محفوظ کرنا ناکام۔ فولڈر کی اجازت چیک کر کے دوبارہ کوشش کریں۔"));
					b2.setPositiveButton(#<语言工具.文案>("知道了", "知道了", "OK", "OK", "Понятно", "Entendi", "ٹھیک ہے"), null);
					#<弹窗辅助.暗色化>(b2.show());
				}
			})
			.setNegativeButton(#<语言工具.文案>("取消", "取消", "Cancel", "キャンセル", "Отмена", "Cancelar", "منسوخ"), null)
			;
			#<弹窗辅助.暗色化>(bb2.show());
		@end
	结束 方法

	// ===== 备份与还原：页面内列表选择，选中所选批次回写游戏目录 =====

	方法 检查更新()
		日志工具.记录("检查更新：" + 版本检查地址)
		流程处理.提交到新线程运行()
			容错处理()
			变量 网络 : 网络工具
			变量 版本文本 : 文本 = 网络.取网页源码_同步(版本检查地址, 空, 15000)
			变量 有更新 : 逻辑型 = 假
			如果 版本文本.为空() == 假 则
				解析版本信息(版本文本)
				如果 最新版本.为空() == 假 则
					有更新 = 版本号更高(最新版本, 当前版本)
				结束 如果
			结束 如果
			变量 有更新回传 : 逻辑型 = 有更新
			流程处理.提交到主线程运行2()
				如果 有更新回传 则
					弹出更新提示()
				结束 如果
			结束提交到主线程()
			结束容错()
		结束提交到新线程()
	结束 方法

	// ===== 解析 version.txt 键值：版本 / 更新内容 / 下载地址 =====
	方法 解析版本信息(原文 : 文本)
		最新版本 = ""
		更新内容 = ""
		更新地址 = ""
		变量 行数组 : 文本[] = 原文.分割文本("\n")
		循环(行数组 -> 行)
			变量 行内容 : 文本 = 行.删首尾空().替换("\r", "")
			如果 行内容.为空() == 假 则
				变量 分隔 : 整数 = 行内容.寻找文本("=", 0)
				如果 分隔 > 0 则
					变量 键 : 文本 = 行内容.取文本左边(分隔).删首尾空()
					变量 值 : 文本 = 行内容.取文本右边(分隔 + 1).删首尾空()
					如果 键 == "版本" 则
						最新版本 = 值
					否则
						如果 键 == "更新内容" 则
							更新内容 = 值
						否则
							如果 键 == "下载地址" 则
								更新地址 = 值
							结束 如果
						结束 如果
					结束 如果
				结束 如果
			结束 如果
		结束 循环
	结束 方法

	// ===== 版本号比较：远端高于本地返回真（主.次[.修订]，逐段比整数） =====
	方法 版本号更高(远端 : 文本, 本地 : 文本) : 逻辑型
		@code
		String r = #远端 == null ? "" : #远端.trim();
		String l = #本地 == null ? "" : #本地.trim();
		String[] ra = r.split("\\.");
		String[] la = l.split("\\.");
		int n = Math.max(ra.length, la.length);
		for (int i = 0; i < n; i++) {
			int rv = 0;
			int lv = 0;
			try { rv = i < ra.length ? Integer.parseInt(ra[i].trim()) : 0; } catch (Exception e) {
				#<日志工具.记录>("启动窗口.t 异常：" + e.toString()); rv = 0; }
			try { lv = i < la.length ? Integer.parseInt(la[i].trim()) : 0; } catch (Exception e) {
				#<日志工具.记录>("启动窗口.t 异常：" + e.toString()); lv = 0; }
			if (rv > lv) { return true; }
			if (rv < lv) { return false; }
		}
		return false;
		@end
	结束 方法

	// ===== 弹窗提示新版本：去更新打开下载链接，以后再说关闭 =====
	方法 弹出更新提示()
		@code
		final android.app.Activity act = this;
		final String ver = #最新版本;
		final String note = #更新内容;
		final String url = #更新地址;
		android.app.AlertDialog.Builder b = new android.app.AlertDialog.Builder(act);
		b.setTitle(#<语言工具.文案>("发现新版本 v", "發現新版本 v", "New version available: v", "新しいバージョン v", "Доступна новая версия v", "Nova versão disponível: v", "نیا ورژن دستیاب: v") + ver);
		b.setMessage(note == null || note.isEmpty() ? #<语言工具.文案>("有新版本可用，请更新到最新版本。", "有新版本可用，請更新到最新版本。", "A new version is available. Please update.", "新しいバージョンがあります。最新版に更新してください。", "Доступна новая версия. Обновитесь до последней.", "Há uma nova versão disponível. Atualize.", "نیا ورژن دستیاب ہے، تازہ ترین پر اپ ڈیٹ کریں۔") : note);
		b.setPositiveButton(#<语言工具.文案>("去更新", "去更新", "Update", "更新する", "Обновить", "Atualizar", "اپ ڈیٹ کریں"), new android.content.DialogInterface.OnClickListener() {
			public void onClick(android.content.DialogInterface d, int w) {
				if (url != null && !url.isEmpty()) {
					android.content.Intent it = new android.content.Intent(android.content.Intent.ACTION_VIEW);
					it.setData(android.net.Uri.parse(url));
					act.startActivity(it);
				}
			}
		});
		b.setNegativeButton(#<语言工具.文案>("以后再说", "以後再說", "Later", "あとで", "Позже", "Depois", "بعد میں"), null);
		#<弹窗辅助.暗色化>(b.show());
		@end
	结束 方法

	// ===== 状态提示 =====
	方法 置状态(文本 : 文本)
		@code
		final android.widget.TextView tv = (android.widget.TextView) #文本框5.getView();
		final String next = #文本 == null ? "" : #文本;
		if (tv == null) return;
		String cur = tv.getText() == null ? "" : tv.getText().toString();
		if (next.equals(cur)) return;
		tv.setText(next);
		tv.setAlpha(0f);
		tv.animate().alpha(1f).setDuration(180).start();
		@end
	结束 方法

	// ===== 返回键：抽屉开着先收起抽屉，否则直接退出整个应用 =====
	方法 返回键被按下()
		如果 线性布局_抽屉遮罩.可视 == 真 则
			关闭抽屉()
		否则
			退出应用()
		结束 如果
	结束 方法

	// ===== 彻底退出：停守护服务、清通知、结束同一任务栈所有窗口 =====
	方法 退出应用()
		日志工具.记录("退出应用：停止守护并清通知")
		@code
		try {
			android.content.Intent si = new android.content.Intent();
			si.setClassName(getPackageName(), getPackageName() + ".自检守护");
			stopService(si);
		} catch (Throwable t) { android.util.Log.e("VoicePack", t.toString()); #<日志工具.记录>("VoicePack：" + t.toString()); }
		try {
			android.app.NotificationManager nm = (android.app.NotificationManager) getSystemService("notification");
			if (nm != null) { nm.cancelAll(); }
		} catch (Throwable t) { android.util.Log.e("VoicePack", t.toString()); #<日志工具.记录>("VoicePack：" + t.toString()); }
		@end
		守护已启动 = 假
		@code
		try {
			finishAffinity();
		} catch (Throwable t) {
			#<日志工具.记录>("启动窗口.t 异常：" + t.toString());
			finish();
		}
		@end
	结束 方法

	方法 被销毁()
		日志工具.记录("退出应用")
		容错处理()
			播放器.释放资源()
		结束容错()
	结束 方法

	// ===== 包信息文件读写静态辅助（Java 内部类，先例 Packer） =====
	@code
	static class PackHelper {
		static boolean writeInfo(String dir, String name, String desc) {
			try {
				java.io.File d = new java.io.File(dir);
				d.mkdirs();
				java.io.File info = null;
				java.io.File[] fs = d.listFiles();
				if (fs != null) {
					for (java.io.File f : fs) {
						if (f.isFile() && f.getName().toLowerCase().endsWith(".txt")) { info = f; break; }
					}
				}
				if (info == null) info = new java.io.File(d, "info.txt");
				// 保留原包除标题/说明外的其余信息行（作者/原视频/搬运等）
				java.util.List<String> keep = new java.util.ArrayList<String>();
				if (info.exists()) {
					java.io.BufferedReader r = new java.io.BufferedReader(new java.io.InputStreamReader(new java.io.FileInputStream(info), "UTF-8"));
					String line;
					while ((line = r.readLine()) != null) {
						String t = line.trim();
						if (t.length() == 0) continue;
						String low = t.toLowerCase();
						int sep = low.indexOf(':');
						if (sep < 0) sep = low.indexOf('=');
						if (sep > 0) {
							String key = low.substring(0, sep).trim();
							if (key.equals("标题") || key.equals("title") || key.equals("名称") || key.equals("name")
									|| key.equals("说明") || key.equals("desc") || key.equals("description")) continue;
						}
						keep.add(line);
					}
					r.close();
				}
				StringBuilder sb = new StringBuilder();
				sb.append(name).append("\n");
				sb.append(desc).append("\n");
				for (int i = 0; i < keep.size(); i++) sb.append(keep.get(i)).append("\n");
				java.io.FileOutputStream o = new java.io.FileOutputStream(info);
				o.write(sb.toString().getBytes("UTF-8"));
				o.flush();
				o.close();
				long len = info.length();
				#<日志工具.记录>("编辑包信息已写入：" + info.getAbsolutePath() + "，字节=" + len);
				return len > 0;
			} catch (Throwable t) {
				#<日志工具.记录>("启动窗口.t 异常：" + t.toString());
				return false;
			}
		}

		static String readDesc(String dir) {
			try {
				java.io.File d = new java.io.File(dir);
				java.io.File[] txts = d.listFiles();
				java.io.File info = null;
				if (txts != null) {
					for (java.io.File f : txts) {
						if (f.isFile() && f.getName().toLowerCase().endsWith(".txt")) { info = f; break; }
					}
				}
				if (info == null) return "";
				java.io.BufferedReader r = new java.io.BufferedReader(new java.io.InputStreamReader(new java.io.FileInputStream(info), "UTF-8"));
				String line;
				String desc = "";
				java.util.List<String> plain = new java.util.ArrayList<String>();
				while ((line = r.readLine()) != null) {
					String t = line.trim();
					if (t.length() == 0) continue;
					String low = t.toLowerCase();
					int sep = low.indexOf(':');
					if (sep < 0) sep = low.indexOf('=');
					if (sep > 0) {
						String key = low.substring(0, sep).trim();
						String val = t.substring(sep + 1).trim();
						if (key.equals("说明") || key.equals("desc") || key.equals("description")) { desc = val; break; }
					} else {
						plain.add(t);
					}
				}
				r.close();
				if (desc.length() > 0) return desc;
				// 无键前缀：第一行是标题，第二行是说明
				if (plain.size() >= 2) return plain.get(1);
				return "";
			} catch (Throwable t) {
				#<日志工具.记录>("启动窗口.t 异常：" + t.toString()); return ""; }
		}
	}
	@end
	// ===== 顶栏 ☰：打开侧滑栏并载入当前设置 =====
	事件 按钮1:被单击()
		日志工具.记录("顶栏：打开侧滑栏")
		应用界面语言()
		打开抽屉()
		载入抽屉设置()
	结束 事件

	事件 线性布局_抽屉遮罩:被单击()
		关闭抽屉()
	结束 事件

	// ===== 抽屉动画：遮罩淡入 + 面板左→右滑入；关闭反向 =====
	方法 打开抽屉()
		刷新随机语()
		@code
		final android.view.View mask = (android.view.View) #线性布局_抽屉遮罩.getView();
		final android.view.View panel = (android.view.View) #线性布局_抽屉.getView();
		if (mask == null || panel == null) { return; }
		mask.setAlpha(1f);
		mask.setVisibility(android.view.View.VISIBLE);
		panel.setAlpha(1f);
		panel.post(new Runnable() {
			public void run() {
				int w = panel.getWidth() > 0 ? panel.getWidth() : (int)(280 * panel.getResources().getDisplayMetrics().density);
				panel.setTranslationX(-w);
				panel.animate().translationX(0f).setDuration(230).start();
			}
		});
		@end
	结束 方法

	方法 关闭抽屉()
		变量 旧母目录 : 文本 = 共享数据.取文本("源目录", "")
		保存抽屉设置()
		变量 新母目录 : 文本 = 共享数据.取文本("源目录", "")
		如果 旧母目录 != 新母目录 则
			如果 进行中 == 假 则
					执行扫描()
			结束 如果
		结束 如果
		@code
		final android.view.View mask = (android.view.View) #线性布局_抽屉遮罩.getView();
		final android.view.View panel = (android.view.View) #线性布局_抽屉.getView();
		if (mask == null || panel == null) { return; }
		int w = panel.getWidth() > 0 ? panel.getWidth() : (int)(280 * panel.getResources().getDisplayMetrics().density);
		panel.animate().translationX(-w).setDuration(200)
			.withEndAction(new Runnable() {
				public void run() { mask.setVisibility(android.view.View.GONE); }
			}).start();
		@end
	结束 方法

	方法 载入抽屉设置()
		编辑框_抽屉母.内容 = 共享数据.取文本("源目录", "")
		编辑框_抽屉目标.内容 = 共享数据.取文本("目标目录", "")
		多选框_抽屉自动.选中 = 共享数据.取文本("自动替换开关", "假") == "真"
		多选框_抽屉备份.选中 = 共享数据.取文本("覆盖备份开关", "真") == "真"
		编辑框_抽屉重试.内容 = 共享数据.取文本("重试下载次数", "3")
		编辑框_抽屉超时.内容 = 共享数据.取文本("下载超时秒数", "60")
		载入界面语言()
		刷新抽屉选包文字()
		刷新界面语言按钮()
	结束 方法

	// 抽屉关闭即保存（不再单独放“保存设置”按钮）
	方法 保存抽屉设置()
		共享数据.置文本("源目录", 编辑框_抽屉母.内容.删首尾空())
		共享数据.置文本("目标目录", 编辑框_抽屉目标.内容.删首尾空())
		如果 多选框_抽屉自动.选中 则
			共享数据.置文本("自动替换开关", "真")
		否则
			共享数据.置文本("自动替换开关", "假")
		结束 如果
		如果 多选框_抽屉备份.选中 则
			共享数据.置文本("覆盖备份开关", "真")
		否则
			共享数据.置文本("覆盖备份开关", "假")
		结束 如果
		如果 多选框_抽屉守护.选中 则
			共享数据.置文本("守护开关", "真")
		否则
			共享数据.置文本("守护开关", "假")
		结束 如果
		// 高级：重试次数（空值回退默认；范围裁剪在消费侧解析）
		变量 重试原文 : 文本 = 编辑框_抽屉重试.内容.删首尾空()
		如果 重试原文.为空() 则
			重试原文 = "3"
		结束 如果
		共享数据.置文本("重试下载次数", 重试原文)
		变量 超时原文 : 文本 = 编辑框_抽屉超时.内容.删首尾空()
		如果 超时原文.为空() 则
			超时原文 = "60"
		结束 如果
		共享数据.置文本("下载超时秒数", 超时原文)
		日志工具.记录("侧滑栏自动保存：母目录=" + 编辑框_抽屉母.内容.删首尾空() + "，语言=" + 当前语言)
	结束 方法

	方法 刷新包数文字()
		文本框2.内容 = 文案("共 " + 包数 + " 个语音包（单击某行选中并试听）", "共 " + 包数 + " 個語音包（點選某行選中並試聽）", "Total " + 包数 + " packs (tap a row to select and preview)", "合計 " + 包数 + " 個のパック（行をタップで選択・試聴）", "Всего " + 包数 + " пакетов (нажмите строку для выбора и прослушивания)", "Total de " + 包数 + " pacotes (toque numa linha para selecionar e ouvir)", "کل " + 包数 + " پیک (منتخب اور سننے کے لیے قطار دبائیں)")
	结束 方法

	// ===== 界面语言：默认跟随系统；非中文系统用 English =====
	方法 文案(简 : 文本, 繁 : 文本, 英 : 文本, 日 : 文本, 俄 : 文本, 葡 : 文本, 乌 : 文本) : 文本
		如果 当前语言 == "简体中文" 则
			返回 简
		结束 如果
		如果 当前语言 == "台湾" 则
			返回 繁
		结束 如果
		如果 当前语言 == "日本" 则
			返回 日
		结束 如果
		如果 当前语言 == "苏联" 则
			返回 俄
		结束 如果
		如果 当前语言 == "巴西" 则
			返回 葡
		结束 如果
		如果 当前语言 == "巴基斯坦" 则
			返回 乌
		结束 如果
			返回 英
	结束 方法

	方法 界面语言名(名称 : 文本) : 文本
		变量 结果 : 文本 = "English"
		如果 名称 == "简体中文" 则
			结果 = "简体中文"
		结束 如果
		如果 名称 == "台湾" 则
			结果 = "繁體中文（台灣）"
		结束 如果
		如果 名称 == "日本" 则
			结果 = "日本語"
		结束 如果
		如果 名称 == "苏联" 则
			结果 = "Русский"
		结束 如果
		如果 名称 == "巴西" 则
			结果 = "Português (Brasil)"
		结束 如果
		如果 名称 == "巴基斯坦" 则
			结果 = "اردو"
		结束 如果
		返回 结果
	结束 方法

	方法 有效语言(名称 : 文本) : 逻辑型
		如果 名称 == "简体中文" 或 名称 == "台湾" 或 名称 == "English" 或 名称 == "日本" 或 名称 == "苏联" 或 名称 == "巴西" 或 名称 == "巴基斯坦" 则
			返回 真
		结束 如果
		返回 假
	结束 方法

	方法 载入界面语言()
		当前语言 = 共享数据.取文本("界面语言", 系统语言对应())
		如果 有效语言(当前语言) == 假 则
			当前语言 = "English"
		结束 如果
		共享数据.置文本("界面语言", 当前语言)
		应用界面语言()
	结束 方法

	// ===== 系统语言 → 界面语言（未设置时猜一次） =====
	方法 系统语言对应() : 文本
		@code
		java.util.Locale loc = java.util.Locale.getDefault();
		if (loc == null) return "English";
		String lang = loc.getLanguage() == null ? "" : loc.getLanguage().toLowerCase();
		String country = loc.getCountry() == null ? "" : loc.getCountry().toUpperCase();
		if (lang.equals("zh")) {
			if (country.equals("TW") || country.equals("HK") || country.equals("MO")) return "台湾";
			return "简体中文";
		}
		if (lang.equals("ja")) return "日本";
		if (lang.equals("ru")) return "苏联";
		if (lang.equals("pt")) return "巴西";
		if (lang.equals("ur")) return "巴基斯坦";
		return "English";
		@end
	结束 方法

	// ===== 按当前界面语言刷新全部文字 =====
	方法 应用界面语言()
		文本框_顶栏标题.内容 = 文案("语音包替换器", "語音包替換器", "Voicepack Replacer", "音声パック置換ツール", "Замена голосовых пакетов", "Substituidor de pacotes de voz", "وائس پیک ریپلیسر")
		文本框_页1标题.内容 = 文案("替换", "替換", "Replace", "置換", "Замена", "Substituir", "تبدیل کریں")
		文本框_页3标题.内容 = 文案("功能", "功能", "Features", "機能", "Функции", "Recursos", "خصوصیات")
		文本框替换标题.内容 = 文案("替换到游戏", "替換到遊戲", "Replace in game", "ゲームに置換", "Заменить в игре", "Substituir no jogo", "گیم میں تبدیل کریں")
		按钮3.内容 = 文案("手动同名覆盖替换（仅 .bank）", "手動同名覆蓋替換（僅 .bank）", "Manual overwrite ( .bank only )", "手動で同名上書き（.bank のみ）", "Ручная замена одноимённых файлов (только .bank)", "Substituição manual por nome (apenas .bank)", "دستی ہم نام تبدیلی (صرف .bank)")
		文本框5.内容 = 文案("就绪", "就緒", "Ready", "準備完了", "Готово", "Pronto", "تیار")
		文本框4.内容 = 文案("语音包列表", "語音包列表", "Voice packs", "音声パック一覧", "Список пакетов", "Lista de pacotes", "پیک فہرست")
		按钮2.内容 = 文案("重新扫描", "重新掃描", "Rescan", "再スキャン", "Сканировать снова", "Escanear de novo", "دوبارہ اسکین")
		编辑框1.提示文本 = 文案("搜索语音包名称", "搜尋語音包名稱", "Search pack name", "パック名を検索", "Поиск пакета", "Buscar pacote", "پیک کا نام تلاش کریں")
		文本框3.内容 = 文案("尚未扫描", "尚未掃描", "Not scanned yet", "未スキャン", "Ещё не сканировано", "Ainda não escaneado", "ابھی اسکین نہیں ہوا")
		按钮10.内容 = 文案("编辑选中包信息", "編輯選中包資訊", "Edit pack info", "選択パックの情報を編集", "Изменить информацию пакета", "Editar informações do pacote", "منتخب پیک کی معلومات میں ترمیم")
		按钮8.内容 = 文案("删除选中语音包", "刪除選中語音包", "Delete selected pack", "選択パックを削除", "Удалить выбранный пакет", "Excluir pacote selecionado", "منتخب پیک حذف کریں")
		文本框更多标题.内容 = 文案("导入与打包", "匯入與打包", "Import & Build", "インポートと作成", "Импорт и сборка", "Importar e empacotar", "درآمد اور پیک بنائی")
		按钮6.内容 = 文案("本地导入（ZIP / BANK）", "本地匯入（ZIP / BANK）", "Local import (ZIP / BANK)", "ローカル取り込み（ZIP / BANK）", "Локальный импорт (ZIP / BANK)", "Importação local (ZIP / BANK)", "لوکل درآمد (ZIP / BANK)")
		按钮7.内容 = 文案("打包语音包", "打包語音包", "Build voice pack", "音声パックを作成", "Собрать пакет", "Criar pacote de voz", "پیک بنائیں")
		文本框_启动名.内容 = 文案("语音包替换器", "語音包替換器", "Voicepack Replacer", "音声パック置換ツール", "Замена голосовых пакетов", "Substituidor de pacotes de voz", "وائس پیک ریپلیسر")
		文本框_启动标题.内容 = 文案("首次使用：自动定位游戏目录", "首次使用：自動定位遊戲目錄", "First run: locating game folder", "初回起動：ゲームフォルダを自動検索", "Первый запуск: поиск папки игры", "Primeira vez: localizar pasta do jogo", "پہلا استعمال: گیم فولڈر خودکار تلاش")
		文本框_启动说明.内容 = 文案("这是本设备第一次打开应用，正在自动定位《战争雷霆手游》的语音目录，无需操作。", "這是本裝置第一次開啟應用，正在自動定位《戰爭雷霆手遊》的語音目錄，無需操作。", "This is the first launch on this device. Locating the voice folder of War Thunder Mobile automatically — no action needed.", "この端末で初めて起動しました。《War Thunder Mobile》の音声フォルダを自動検索中です。操作は不要です。", "Это первый запуск на этом устройстве. Автоматически ищем папку голосов War Thunder Mobile. Действия не требуются.", "Primeira execução neste aparelho. Localizando automaticamente a pasta de voz do War Thunder Mobile. Nenhuma ação necessária.", "یہ ڈیوائس پر پہلی بار ایپ کھلی ہے، War Thunder Mobile کا وائس فولڈر خودکار تلاش کیا جا رہا ہے، کسی عمل کی ضرورت نہیں۔")
		文本框_启动状态.内容 = 文案("正在查找…", "正在查找…", "Searching…", "検索中…", "Поиск…", "Localizando…", "تلاش جاری ہے…")
		文本框_启动尾注.内容 = 文案("全自动完成，无需任何操作", "全自動完成，無需任何操作", "Fully automatic, no action required", "全自動で完了、操作は不要", "Всё автоматически, действий не требуется", "Totalmente automático, sem ação", "مکمل خودکار، کوئی عمل درکار نہیں")
		文本框_抽屉标题.内容 = 文案("设置", "設定", "Settings", "設定", "Настройки", "Configurações", "ترتیبات")
		文本框_抽屉标签1.内容 = 文案("语音包母目录", "語音包母目錄", "Pack source folder", "音声パック元フォルダ", "Папка пакетов", "Pasta dos pacotes", "پیک سورس فولڈر")
		文本框_抽屉标签2.内容 = 文案("游戏语音目录", "遊戲語音目錄", "Game voice folder", "ゲーム音声フォルダ", "Папка голосов игры", "Pasta de voz do jogo", "گیم وائس فولڈر")
		文本框_抽屉标签3.内容 = 文案("在线清单地址", "線上清單位址", "Online manifest URL", "オンラインリストURL", "URL онлайн-списка", "URL do manifesto online", "آن لائن مینفسٹ URL")
		按钮_抽屉清单.内容 = 文案("管理在线清单地址", "管理線上清單位址", "Manage manifest URLs", "オンラインリストURLを管理", "Управление списками", "Gerenciar URLs de manifesto", "مینفسٹ URL کا نظم")
		编辑框_抽屉母.提示文本 = 文案("留空用默认目录", "留空用預設目錄", "Empty = default folder", "空欄で既定のフォルダ", "Пусто = папка по умолчанию", "Vazio = pasta padrão", "خالی = ڈیفالٹ فولڈر")
		编辑框_抽屉目标.提示文本 = 文案("留空用默认目录", "留空用預設目錄", "Empty = default folder", "空欄で既定のフォルダ", "Пусто = папка по умолчанию", "Vazio = pasta padrão", "خالی = ڈیفالٹ فولڈر")
		多选框_抽屉自动.内容 = 文案("启动时自动替换", "啟動時自動替換", "Auto replace on launch", "起動時に自動置換", "Автозамена при запуске", "Substituir automaticamente ao abrir", "لانچ پر خودکار تبدیلی")
		多选框_抽屉备份.内容 = 文案("覆盖前自动备份", "覆蓋前自動備份", "Back up before overwriting", "上書き前に自動バックアップ", "Автокопия перед заменой", "Backup automático antes de sobrescrever", "اوور رائٹ سے پہلے خودکار بیک اپ")
		多选框_抽屉守护.内容 = 文案("游戏启动后自动替换备份原文件", "遊戲啟動後自動替換備份原檔案", "Auto restore original after game exits", "ゲーム起動後に元ファイルを自動復元", "Автовосстановление оригинала после игры", "Restaurar original automaticamente após o jogo", "گیم بند ہونے پر اصل فائل خودکار بحال")
		按钮_抽屉权限.内容 = 文案("权限与日志", "權限與日誌", "Permissions & Logs", "権限とログ", "Разрешения и журнал", "Permissões e logs", "اجازتیں اور لاگ")
			按钮_抽屉关于.内容 = 文案("关于", "關於", "About", "このアプリについて", "О приложении", "Sobre", "ایپ کے بارے میں")
			按钮_抽屉教程.内容 = 文案("使用教程", "使用教學", "How to use", "使い方", "Как пользоваться", "Como usar", "استعمال کا طریقہ")
		文本框_抽屉安全提示.内容 = 文案("只填写可信来源的清单地址，来源不明的清单可能包含恶意内容，本应用不对第三方清单负责", "只填寫可信來源的清單位址，來源不明的清單可能包含惡意內容，本應用不對第三方清單負責", "Use manifests from trusted sources only. Unknown manifests may contain malicious content; this app is not responsible for third-party manifests.", "信頼できる配布元のURLのみ入力してください。出所不明のリストは悪意ある内容を含む可能性があり、本アプリは第三者リストに責任を負いません。", "Указывайте только проверенные источники. Неизвестные списки могут содержать вредоносный код; приложение не отвечает за третьи стороны.", "Use apenas fontes confiáveis. Manifestos desconhecidos podem conter conteúdo malicioso; o app não se responsabiliza por terceiros.", "صرف قابل اعتماد ذرائع کا URL درج کریں، نامعلوم مینفسٹ نقصان دہ مواد رکھ سکتا ہے، ایپ تیسرے فریق کی ذمہ دار نہیں۔")
		按钮_抽屉选包.内容 = 文案("功能勾选：选择替换的语音包", "功能勾選：選擇替換的語音包", "Selection: choose packs to replace", "対象パックを選択", "Выбор пакетов для замены", "Selecionar pacotes para substituir", "تبدیل کے لیے پیک منتخب کریں")
		变量 高级文案 : 文本 = 文案("高级", "進階", "Advanced", "高度", "Дополнительно", "Avançado", "ایڈوانسڈ")
		如果 高级展开 则
			按钮_抽屉高级.内容 = "▾ " + 高级文案
		否则
			按钮_抽屉高级.内容 = "▸ " + 高级文案
		结束 如果
		文本框_抽屉标签重试.内容 = 文案("重试下载次数（1-5，默认 3）", "重試下載次數（1-5，預設 3）", "Download retries (1-5, default 3)", "リトライ回数（1-5、既定 3）", "Повторы загрузки (1-5, по умолч. 3)", "Tentativas de download (1-5, padrão 3)", "ڈاؤن لوڈ ری ٹرائی (1-5، پہلے سے طے شدہ 3)")
		文本框_抽屉标签超时.内容 = 文案("下载超时秒数（10-300，默认 60，大包可调大）", "下載逾時秒數（10-300，預設 60，大包可調大）", "Download timeout seconds (10-300, default 60; raise for large packs)", "ダウンロード時間切れ秒数（10-300、既定 60、大容量は大きめに）", "Таймаут загрузки, сек (10-300, по умолч. 60; больше для больших пакетов)", "Timeout de download, seg (10-300, padrão 60; aumente em pacotes grandes)", "ڈاؤن لوڈ ٹائم آؤٹ سیکنڈز (10-300، پہلے سے 60؛ بڑے پیک کے لیے بڑھائیں)")
		刷新包数文字()
		刷新界面语言按钮()
	结束 方法

	// ===== 抽屉「界面语言」按钮显示当前语言 =====
	方法 刷新界面语言按钮()
		按钮_抽屉界面语言.内容 = 文案("界面语言：", "介面語言：", "App language: ", "表示言語：", "Язык интерфейса: ", "Idioma da interface: ", "انٹرفیس زبان: ") + 界面语言名(当前语言)
	结束 方法

	事件 按钮_抽屉界面语言:被单击()
		日志工具.记录("侧滑栏：打开界面语言窗口")
		切换窗口(界面语言窗口)
	结束 事件

	事件 按钮_抽屉清单:被单击()
		日志工具.记录("侧滑栏：打开清单地址窗口")
		切换窗口(清单地址窗口)
	结束 事件

	事件 多选框_抽屉自动:选中状态改变(选中 : 逻辑型)
		如果 选中 则
			共享数据.置文本("自动替换开关", "真")
		否则
			共享数据.置文本("自动替换开关", "假")
		结束 如果
	结束 事件

	事件 多选框_抽屉守护:选中状态改变(选中 : 逻辑型)
		如果 选中 则
			共享数据.置文本("守护开关", "真")
			如果 守护已启动 == 假 则
				本对象.启动服务(自检守护)
				守护已启动 = 真
			结束 如果
			日志工具.记录("守护开关：开启")
			// 缺少「使用情况访问」时守护查不到游戏，先引导一次
			如果 已授予使用情况访问() == 假 则
				提示守护权限()
			结束 如果
		否则
			共享数据.置文本("守护开关", "假")
			如果 守护已启动 则
				本对象.关闭服务(自检守护)
				守护已启动 = 假
			结束 如果
			日志工具.记录("守护开关：关闭")
		结束 如果
	结束 事件

	事件 多选框_抽屉备份:选中状态改变(选中 : 逻辑型)
		如果 选中 则
			共享数据.置文本("覆盖备份开关", "真")
		否则
			共享数据.置文本("覆盖备份开关", "假")
		结束 如果
	结束 事件

	// 抽屉里的“功能勾选”：多选要参与替换的语音包

	事件 按钮_抽屉选包:被单击()
		日志工具.记录("侧滑栏：功能勾选")
		如果 包名集合.长度 <= 0 则
			执行扫描()
		结束 如果
		打开抽屉选包对话框()
	结束 事件

	方法 刷新抽屉选包文字()
		变量 已选 : 整数 = 0
		变量 保存 : 文本 = 共享数据.取文本("已选语音包", "")
		如果 保存.为空() 则
			已选 = 包名集合.长度
		否则
			如果 保存 == "-" 则
				已选 = 0
			否则
				变量 名称数组 : 文本[] = 保存.分割文本(",")
				循环(名称数组 -> 单项)
						如果 单项.删首尾空().为空() == 假 则
							已选 = 已选 + 1
						结束 如果
					结束 循环
			结束 如果
		结束 如果
		按钮_抽屉选包.内容 = 文案("功能勾选：已选 " + 已选 + " / " + 包名集合.长度 + " 个语音包", "功能勾選：已選 " + 已选 + " / " + 包名集合.长度 + " 個語音包", "Selection: " + 已选 + " / " + 包名集合.长度 + " packs", "選択：" + 已选 + " / " + 包名集合.长度 + " パック", "Выбрано: " + 已选 + " / " + 包名集合.长度 + " пакетов", "Selecionados: " + 已选 + " / " + 包名集合.长度 + " pacotes", "منتخب: " + 已选 + " / " + 包名集合.长度 + " پیک")
	结束 方法

	方法 打开抽屉选包对话框()
		@code
		final android.app.Activity act = this;
		final int n = #包名集合.size();
		final String[] names = new String[n];
		for (int i = 0; i < n; i++) names[i] = #包名集合.get(i);
		final boolean[] checked = new boolean[n];
		String saved = #<共享数据.取文本>("已选语音包", "");
		if (saved == null) saved = "";
		saved = saved.trim();
		if (saved.isEmpty()) {
			for (int i = 0; i < n; i++) checked[i] = true;
		} else if (saved.equals("-")) {
			for (int i = 0; i < n; i++) checked[i] = false;
		} else {
			java.util.Set<String> sel = new java.util.HashSet<>();
			for (String t : saved.split(",")) sel.add(t.trim());
			for (int i = 0; i < n; i++) checked[i] = sel.contains(names[i].trim());
		}
		android.app.AlertDialog.Builder b = new android.app.AlertDialog.Builder(act);
		b.setTitle(#<语言工具.文案>("功能勾选：参与替换的语音包", "功能勾選：參與替換的語音包", "Selection: packs to replace", "対象パックの選択", "Выбор пакетов для замены", "Seleção: pacotes a substituir", "تبدیلی کے لیے پیک منتخب کریں"));
		if (n == 0) {
			b.setMessage(#<语言工具.文案>("母目录下暂未扫描到语音包，请先在「语音包」页扫描", "母目錄下暫未掃描到語音包，請先在「語音包」頁掃描", "No packs found yet. Scan the pack folder first.", "まだパックが見つかりません。先にスキャンしてください。", "Пакеты не найдены. Сначала сканируйте папку.", "Nenhum pacote encontrado. Escaneie primeiro.", "ابھی کوئی پیک نہیں ملا، پہلے اسکین کریں۔"));
			b.setPositiveButton(#<语言工具.文案>("确定", "確定", "OK", "OK", "ОК", "OK", "ٹھیک ہے"), null);
		} else {
			b.setMultiChoiceItems(names, checked, new android.content.DialogInterface.OnMultiChoiceClickListener() {
				public void onClick(android.content.DialogInterface d, int idx, boolean state) {
					checked[idx] = state;
				}
			});
			b.setPositiveButton(#<语言工具.文案>("确定", "確定", "OK", "OK", "ОК", "OK", "ٹھیک ہے"), new android.content.DialogInterface.OnClickListener() {
				public void onClick(android.content.DialogInterface d, int w) {
					StringBuilder sb = new StringBuilder();
					int cnt = 0;
					for (int i = 0; i < n; i++) {
						if (checked[i]) {
							cnt++;
							if (sb.length() > 0) sb.append(",");
							sb.append(names[i]);
						}
					}
					#<共享数据.置文本>("已选语音包", cnt == 0 ? "-" : sb.toString());
					android.widget.Button selBtn = (android.widget.Button) #按钮_抽屉选包.getView();
					if (selBtn != null) selBtn.setText(#<语言工具.文案>("功能勾选：已选 ", "功能勾選：已選 ", "Selection: ", "選択：", "Выбрано: ", "Seleção: ", "منتخب: ") + cnt + " / " + n + #<语言工具.文案>(" 个语音包", " 個語音包", " packs", " パック", " пакетов", " pacotes", " پیک"));
				}
			});
			b.setNegativeButton(#<语言工具.文案>("取消", "取消", "Cancel", "キャンセル", "Отмена", "Cancelar", "منسوخ"), null);
		}
		#<弹窗辅助.暗色化>(b.show());
		@end
	结束 方法

	事件 按钮_抽屉高级:被单击()
		如果 高级展开 则
			高级展开 = 假
		否则
			高级展开 = 真
		结束 如果
		切换高级组可见(高级展开)
		变量 高级文案 : 文本 = 语言工具.长文("高级", "進階", "Advanced")
		如果 高级展开 则
			按钮_抽屉高级.内容 = "▾ " + 高级文案
		否则
			按钮_抽屉高级.内容 = "▸ " + 高级文案
		结束 如果
	结束 事件

	事件 按钮_抽屉权限:被单击()
		关闭抽屉()
		日志工具.记录("侧滑栏：打开权限与日志页")
		切换窗口(权限日志窗口)
	结束 事件

	事件 按钮_抽屉教程:被单击()
		关闭抽屉()
		日志工具.记录("侧滑栏：打开使用教程")
		切换窗口(教程窗口)
	结束 事件

	事件 按钮_抽屉关于:被单击()
		关闭抽屉()
		日志工具.记录("侧滑栏：打开关于页")
		切换窗口(关于窗口)
	结束 事件

	事件 按钮_抽屉寻目录:被单击()
		执行寻目录()
	结束 事件

	// ===== 手动自动寻找游戏语音目录，找到则回填目标目录 =====
	方法 执行寻目录()
		变量 目录 : 文本 = 自动寻找游戏目录()
		如果 目录.为空() 则
			日志工具.记录("手动寻目录：未检测到游戏目录")
			@code
			final android.app.Activity act = this;
			android.app.AlertDialog.Builder bb3 = new android.app.AlertDialog.Builder(act)
				.setTitle(#<语言工具.文案>("未检测到游戏", "未偵測到遊戲", "Game not found", "ゲームが見つかりません", "Игра не найдена", "Jogo não encontrado", "گیم نہیں ملا"))
				.setMessage(#<语言工具.文案>("未在常见目录找到游戏语音目录，请手动在「游戏语音目录」填写路径。", "未在常見目錄找到遊戲語音目錄，請手動在「遊戲語音目錄」填寫路徑。", "No voice folder found in common locations. Please enter the game voice folder path manually.", "一般的なフォルダに音声フォルダが見つかりませんでした。手動で入力してください。", "Папка голосов не найдена в обычных местах. Укажите путь вручную.", "Pasta de voz não encontrada nos locais comuns. Digite o caminho manualmente.", "عام فولڈر میں گیم وائس فولڈر نہیں ملا۔ دستی راستہ درج کریں۔"))
				.setPositiveButton(#<语言工具.文案>("知道了", "知道了", "OK", "OK", "Понятно", "Entendi", "ٹھیک ہے"), null)
				;
				#<弹窗辅助.暗色化>(bb3.show());
			@end
		否则
			共享数据.置文本("目标目录", 目录)
			编辑框_抽屉目标.内容 = 目录
			日志工具.记录("手动寻目录：定位 " + 目录)
			@code
			final android.app.Activity act = this;
			android.app.AlertDialog.Builder bb4 = new android.app.AlertDialog.Builder(act)
				.setTitle(#<语言工具.文案>("已定位游戏目录", "已定位遊戲目錄", "Game folder located", "ゲームフォルダを検出", "Папка игры найдена", "Pasta do jogo localizada", "گیم فولڈر مل گیا"))
				.setMessage(#目录)
				.setPositiveButton(#<语言工具.文案>("知道了", "知道了", "OK", "OK", "Понятно", "Entendi", "ٹھیک ہے"), null)
				;
				#<弹窗辅助.暗色化>(bb4.show());
			@end
		结束 如果
	结束 方法

	事件 按钮_抽屉重置:被单击()
		执行重置()
	结束 事件

	// ===== 初始化：清空全部语音包、备份、日志与设置，恢复新装状态（二次确认） =====
	方法 执行重置()
		@code
		final android.app.Activity act = this;
		android.app.AlertDialog.Builder bb5 = new android.app.AlertDialog.Builder(act)
			.setTitle(#<语言工具.文案>("初始化应用", "初始化應用", "Reset app", "アプリを初期化", "Сброс приложения", "Restaurar app", "ایپ ری سیٹ کریں"))
			.setMessage(#<语言工具.文案>("将删除全部已导入/下载的语音包、备份与日志，并清空所有设置，恢复到刚安装的状态。\n此操作不可恢复。", "將刪除全部已匯入/下載的語音包、備份與日誌，並清空所有設定，恢復到剛安裝的狀態。\n此操作不可復原。", "This will delete all imported/downloaded packs, backups and logs, and clear all settings, restoring a fresh install.\nThis cannot be undone.", "インポート/ダウンロードした音声パック・バックアップ・ログをすべて削除し、設定を初期化します。\n元に戻せません。", "Будут удалены все пакеты, резервные копии и журналы, сброшены настройки — как после установки.\nДействие необратимо.", "Serão excluídos todos os pacotes importados/baixados, backups e logs, e todas as configurações, como numa instalação nova.\nNão pode ser desfeito.", "تمام درآمد/ڈاؤن لوڈ پیک، بیک اپ اور لاگ حذف ہو جائیں گے اور تمام سیٹنگز صاف ہوں گی، نئی تنصیب جیسی حالت میں۔\nیہ عمل واپس نہیں ہو سکتا۔"))
			.setPositiveButton(#<语言工具.文案>("初始化", "初始化", "Reset", "初期化", "Сбросить", "Restaurar", "ری سیٹ کریں"), new android.content.DialogInterface.OnClickListener() {
				public void onClick(android.content.DialogInterface d, int w) {
					try {
						android.content.Intent si = new android.content.Intent();
						si.setClassName(getPackageName(), getPackageName() + ".自检守护");
						stopService(si);
					} catch (Throwable t) {
						#<日志工具.记录>("启动窗口.t 异常：" + t.toString()); android.util.Log.e("VoicePack", t.toString()); }
					try {
						android.app.NotificationManager nm = (android.app.NotificationManager) getSystemService("notification");
						if (nm != null) { nm.cancelAll(); }
					} catch (Throwable t) {
						#<日志工具.记录>("启动窗口.t 异常：" + t.toString()); android.util.Log.e("VoicePack", t.toString()); }
					int cnt = #包目录集合.size();
					for (int i = 0; i < cnt; i++) {
						String dir = #包目录集合.get(i);
						#<文件操作.删除文件>(dir);
					}
					#<文件操作.删除文件>(#备份根目录);
					#<文件操作.删除文件>("/storage/emulated/0/VoicePackReplacer/logs");
					String[] keys = {"源目录", "目标目录", "清单地址", "界面语言", "自动替换开关", "覆盖备份开关", "守护开关", "重试下载次数", "下载超时秒数", "已选语音包", "首次设置完成", "已看公告版本", "主动退出", "详情_公告", "详情_包名", "详情_图片", "详情_地址", "详情_大小", "详情_版本", "详情_简介", "远程弹窗已看_"};
					for (String k : keys) {
						#<共享数据.置文本>(k, "");
					}
					#<日志工具.记录>("初始化重置完成：本地包/备份/日志/设置已清空，自动退出");
					try {
						finishAffinity();
					} catch (Throwable t) {
						#<日志工具.记录>("启动窗口.t 异常：" + t.toString());
						finish();
					}
				}
			})
			.setNegativeButton(#<语言工具.文案>("取消", "取消", "Cancel", "キャンセル", "Отмена", "Cancelar", "منسوخ"), null)
			;
			#<弹窗辅助.暗色化>(bb5.show());
		@end
	结束 方法

结束 类
