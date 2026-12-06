/*
	语音包替换器 v4 —— 主页面（启动窗口）· 深色暗夜 UI
	页面划分：
	- 本窗口（主页面）：语音包信息展示、音频列表、单击试听、扫描查看、手动同名覆盖替换、状态提示。
	- 设置窗口：母目录 / 目标目录 / 启动自动替换开关。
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

@外部依赖库("dev.rikka.shizuku:api:13.1.5")
@外部依赖库("dev.rikka.shizuku:provider:13.1.5")
@外部依赖库("dev.rikka.shizuku:aidl:13.1.5")
@外部依赖库("dev.rikka.shizuku:shared:13.1.5")
@外部依赖库("androidx.annotation:annotation:1.3.0")
@导入Java("rikka.shizuku.Shizuku")
@导入Java("moe.shizuku.server.IShizukuService")
@导入Java("moe.shizuku.server.IRemoteProcess")
@附加权限(安卓权限.文件权限_读取)
@附加权限(安卓权限.文件权限_写入)
@附加权限(安卓权限.管理外部文件权限)
@附加权限(安卓权限.网络权限)
@附加权限("moe.shizuku.manager.permission.API_V23")
@附加清单([[
<provider
	android:name="rikka.shizuku.ShizukuProvider"
	android:authorities="anceer.yuyinbaotihuanqi.v40.shizuku"
	android:multiprocess="false"
	android:enabled="true"
	android:exported="true"
	android:permission="android.permission.INTERACT_ACROSS_USERS_FULL" />
]])
类 启动窗口 : 窗口

	@布局配置([[根布局=真,宽度=-1,高度=-1]])
	变量 滚动布局1 : 滚动布局
	@布局配置([[父布局=滚动布局1,宽度=-1,高度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局1 : 线性布局
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 文本框1 : 文本框
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 按钮1 : 按钮
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="12dp"]])
	变量 按钮4 : 按钮
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 按钮5 : 按钮
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 按钮6 : 按钮
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 按钮7 : 按钮
	@布局配置([[父布局=线性布局1,宽度=-1,圆角=14,卡片阴影=2,@外边距="12dp"]])
	变量 卡片1 : 卡片布局
	@布局配置([[父布局=卡片1,宽度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局2 : 线性布局
	@布局配置([[父布局=线性布局2,宽度=-1]])
	变量 文本框2 : 文本框
	@布局配置([[父布局=线性布局2,宽度=-1]])
	变量 文本框3 : 文本框
	@布局配置([[父布局=线性布局1,宽度=-1,圆角=14,卡片阴影=2,@外边距="12dp"]])
	变量 卡片2 : 卡片布局
	@布局配置([[父布局=卡片2,宽度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局3 : 线性布局
	@布局配置([[父布局=线性布局3,宽度=-1]])
	变量 文本框4 : 文本框
	@布局配置([[父布局=线性布局3,宽度=-1,@外边距="8dp"]])
	变量 编辑框1 : 编辑框
	@布局配置([[父布局=线性布局3,宽度=-1,@外边距="8dp"]])
	变量 文本列表框1 : 文本列表框
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 按钮2 : 按钮
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 按钮3 : 按钮
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 按钮8 : 按钮
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 按钮10 : 按钮
	@布局配置([[父布局=线性布局1,宽度=-1]])
	变量 文本框5 : 文本框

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
	变量 本次成功 : 整数 = 0
	变量 本次失败 : 整数 = 0
	变量 备份根目录 : 文本 = "/storage/emulated/0/语音包替换器/备份"

	// ===== 版本更新检查 =====
	变量 当前版本 : 文本 = "4.0.2.1"
	变量 版本检查地址 : 文本 = "https://gitee.com/Anceer/yuyiankdo/raw/master/version.txt"
	变量 最新版本 : 文本 = ""
	变量 更新内容 : 文本 = ""
	变量 更新地址 : 文本 = ""

	// ===== 默认目录（设置页留空时回退使用） =====
	变量 默认母目录 : 文本 = "/storage/emulated/0/语音包替换器/语音包"
	变量 默认目标目录 : 文本 = "/storage/emulated/0/Android/data/com.gaijingames.wtm/files/sound"

	事件 启动窗口 : 创建完毕()
		申请所有权限()
		共享数据.初始化(取全局环境(), "语音包替换器")
		@code
			#播放器 = new #<音乐播放器>();
		@end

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
		文本框1.内容 = "语音包替换器"

		按钮1.背景颜色 = -14013132
		按钮1.字体颜色 = -1644050
		按钮1.对齐方式 = 对齐方式.居中
		按钮1.内边距 = "11dp"
		按钮1.内容 = "设置（语音包路径 / 自动替换）"

		按钮4.背景颜色 = -14013132
		按钮4.字体颜色 = -1644050
		按钮4.对齐方式 = 对齐方式.居中
		按钮4.内边距 = "11dp"
		按钮4.内容 = "在线下载语音包"

		按钮5.背景颜色 = -14013132
		按钮5.字体颜色 = -1644050
		按钮5.对齐方式 = 对齐方式.居中
		按钮5.内边距 = "11dp"
		按钮5.内容 = "关于本应用"

		按钮6.背景颜色 = -14013132
		按钮6.字体颜色 = -1644050
		按钮6.对齐方式 = 对齐方式.居中
		按钮6.内边距 = "11dp"
		按钮6.内容 = "本地导入"
		按钮7.背景颜色 = -14013132
		按钮7.字体颜色 = -1644050
		按钮7.对齐方式 = 对齐方式.居中
		按钮7.内边距 = "11dp"
		按钮7.内容 = "打包语音包"

		卡片1.卡片背景颜色 = -14802906
		卡片1.圆角 = 14
		文本框2.粗体 = 真
		文本框2.字体颜色 = -854793
		文本框2.下内边距 = "8dp"
		文本框2.内容 = "语音包信息（TXT）　共 0 个语音包"
		文本框3.字体颜色 = -1643792
		文本框3.显示行数 = 5
		文本框3.内容 = "尚未扫描"

		卡片2.卡片背景颜色 = -14802906
		卡片2.圆角 = 14
		文本框4.粗体 = 真
		文本框4.字体颜色 = -854793
		文本框4.下内边距 = "8dp"
		文本框4.内容 = "语音包（单击选中并试听）"
		编辑框1.背景颜色 = -15263457
		编辑框1.字体颜色 = -854793
		编辑框1.提示文本颜色 = -9735552
		编辑框1.内边距 = "11dp"
		编辑框1.单行输入 = 真
		编辑框1.提示文本 = "搜索语音包名称"
		编辑框1.支持内容改变监听 = 真
		文本列表框1.高度 = "220dp"
		文本列表框1.分割线颜色 = -4603700
		文本列表框1.分割线高度 = 像素操作.DP到PX(1)
		文本列表框1.显示滑块条 = 真

		按钮2.背景颜色 = -14013132
		按钮2.字体颜色 = -1644050
		按钮2.对齐方式 = 对齐方式.居中
		按钮2.内边距 = "11dp"
		按钮2.内容 = "扫描查看"

		按钮3.背景颜色 = -13058568
		按钮3.字体颜色 = -16051688
		按钮3.粗体 = 真
		按钮3.对齐方式 = 对齐方式.居中
		按钮3.内边距 = "11dp"
		按钮3.内容 = "手动同名覆盖替换（仅 .bank）"

		按钮8.背景颜色 = -14013132
		按钮8.字体颜色 = -1644050
		按钮8.对齐方式 = 对齐方式.居中
		按钮8.内边距 = "11dp"
		按钮8.内容 = "删除选中语音包"
		按钮10.背景颜色 = -14013132
		按钮10.字体颜色 = -1644050
		按钮10.对齐方式 = 对齐方式.居中
		按钮10.内边距 = "11dp"
		按钮10.内容 = "编辑选中包信息"

		文本框5.字体颜色 = -4603700
		文本框5.对齐方式 = 对齐方式.居中
		文本框5.内容 = "就绪"

		订阅事件()

		// 入场动画：淡入
		变量 淡入 : 透明动画 = 透明动画.新建(0.0, 1.0)
		淡入.播放时间 = 300
		淡入.保持最终状态 = 真
		线性布局1.播放动画(淡入)

		// 启动时按设置页保存的开关自动替换；不关窗、不限次数
		启动自动替换()

		// 启动后台检查是否有新版本
		检查更新()
	结束 事件

	事件 按钮1:被单击()
		切换窗口(设置窗口)
	结束 事件

	事件 按钮4:被单击()
		切换窗口(在线窗口)
	结束 事件

	事件 按钮5:被单击()
		切换窗口(关于窗口)
	结束 事件

	事件 按钮6:被单击()
		切换窗口(本地导入窗口)
	结束 事件

	事件 按钮7:被单击()
		切换窗口(打包导出窗口)
	结束 事件

	事件 按钮2:被单击()
		如果 进行中 则
			返回
		结束 如果
		执行扫描()
	结束 事件

	事件 按钮3:被单击()
		如果 进行中 则
			返回
		结束 如果
		执行替换()
	结束 事件

	事件 按钮8:被单击()
		删除选中包()
	结束 事件

	事件 按钮10:被单击()
		编辑选中包信息()
	结束 事件

	事件 文本列表框1:项目被单击(被单击组件 : 可视化组件, 索引 : 整数)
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
		返回 信息汇总.删首尾空()
	结束 方法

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

	// ===== 解析生效目标目录：设置页留空时回退默认目标目录 =====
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
		String name = #语音包名 == null ? "" : #语音包名.trim();
		for (String s : saved.split(",")) {
			if (s.trim().equals(name)) return true;
		}
		return false;
		@end
	结束 方法

	// ===== 手动扫描并刷新界面（路径取自设置页保存的共享数据） =====
	方法 执行扫描()
		进行中 = 真
		变量 源目录 : 文本 = 取生效母目录()
		变量 用默认母目录 : 逻辑型 = 母目录为默认()
		如果 用默认母目录 则
			如果 文件操作.是否为目录(源目录) == 假 则
				文件操作.创建目录(源目录)
			结束 如果
		否则
			如果 文件操作.文件是否存在(源目录) == 假 或 文件操作.是否为目录(源目录) == 假 则
				进行中 = 假
				置状态("目录不存在或不是文件夹")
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
				文本框2.内容 = "语音包信息（TXT）　共 " + 本地包数 + " 个语音包"
				如果 展示信息.为空() 则
					如果 本地包数 > 0 则
						切换信息("这些语音包暂无 TXT 说明信息，单击列表中的语音包查看")
					否则
						切换信息("母目录暂无语音包\n可点「在线下载语音包」获取，或在「本地导入」中添加")
					结束 如果
				否则
					切换信息(展示信息)
				结束 如果
				置状态("扫描完成：" + 本地包数 + " 个语音包")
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
			返回 "标题"
		否则
			如果 键 == "name" 则
				返回 "名称"
			否则
				如果 键 == "author" 则
					返回 "作者"
				否则
					如果 键 == "version" 则
						返回 "版本"
					否则
						如果 键 == "desc" 或 键 == "description" 则
							返回 "说明"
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
				变量 展示名 : 文本 = 原名
				如果 i == 已选包索引 则
					展示名 = "▶ " + 原名
				否则
					展示名 = "　　" + 原名
				结束 如果
				可见索引.添加成员(i.到文本())
				文本列表框1.添加项目(展示名)
			结束 如果
		结束 循环
		如果 可见索引.长度 <= 0 则
			如果 关键词.为空() 则
				文本列表框1.添加项目("（母目录暂无语音包，可在线下载或本地导入）")
			否则
				文本列表框1.添加项目("（没有匹配「" + 编辑框1.内容.删首尾空() + "」的语音包）")
			结束 如果
		结束 如果
		文本列表框1.更新项目()
		提亮列表项()
		如果 播动画 则
			条目渐显()
		结束 如果
	结束 方法

	// 遍历列表已展示条目：未选条目提亮字色；当前选中条目青蓝底深字明显高亮（文本列表框未暴露条目选中接口）
	方法 提亮列表项()
		@code
		android.widget.ListView lv = (android.widget.ListView) #文本列表框1.getView();
		final Runnable paint = new Runnable() {
			public void run() {
				int sel = #已选包索引;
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
		已选包索引 = 原始索引
		变量 当前包名 : 文本 = 包名集合[原始索引]
		// 信息区显示此语音包的 TXT 说明
		变量 信息 : 文本 = 包信息集合[原始索引]
		如果 信息.为空() 则
			切换信息("【" + 当前包名 + "】\n该语音包暂无说明信息")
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
					置状态("已选中：" + 当前包名 + "　试听中")
				否则
					置状态("已选中：" + 当前包名 + "　试听（.bank 若为容器格式可能无法解码）")
				结束 如果
			否则
				容错处理()
					播放器.停止播放()
				结束容错()
				置状态("已选中：" + 当前包名 + "　该文件缺失或为空，无法试听")
			结束 如果
		否则
			置状态("已选中：" + 当前包名 + "　（无可试听音频）")
		结束 如果
		刷新列表(假)
	结束 方法

	// ===== 手动替换（仅 .bank，同名覆盖，v1 不备份；目标目录取自设置页共享数据） =====
	方法 执行替换()
		如果 进行中 则
			置状态("正在替换中，请稍候")
			返回
		结束 如果
		如果 包名集合.长度 <= 0 则
			置状态("请先扫描语音包母目录")
			返回
		结束 如果
		如果 已选包索引 < 0 或 已选包索引 >= 包名集合.长度 则
			置状态("请先在列表选择要替换的语音包")
			返回
		结束 如果
		变量 目标目录 : 文本 = 取生效目标目录()
		变量 用默认目标 : 逻辑型 = 目标目录为默认()
		如果 用默认目标 则
			如果 文件操作.是否为目录(目标目录) == 假 则
				文件操作.创建目录(目标目录)
			结束 如果
			如果 文件操作.文件是否存在(目标目录) == 假 或 文件操作.是否为目录(目标目录) == 假 则
				置状态("目标目录创建失败，请检查存储权限")
				返回
			结束 如果
		否则
			如果 文件操作.文件是否存在(目标目录) == 假 或 文件操作.是否为目录(目标目录) == 假 则
				置状态("目标目录不存在或不是文件夹")
				返回
			结束 如果
		结束 如果

		执行复制到目标(目标目录, 已选包索引)
	结束 方法

	// ===== 启动自动替换：按开关扫描并替换；不关窗、不限次数 =====
	方法 启动自动替换()
		如果 进行中 则
			置状态("正在替换中，请稍候")
			返回
		结束 如果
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
			如果 文件操作.文件是否存在(源目录) == 假 或 文件操作.是否为目录(源目录) == 假 则
				置状态("自动替换中止：母目录不存在")
				返回
			结束 如果
		结束 如果
		如果 用默认目标 则
			如果 文件操作.是否为目录(目标目录) == 假 则
				文件操作.创建目录(目标目录)
			结束 如果
			如果 文件操作.文件是否存在(目标目录) == 假 或 文件操作.是否为目录(目标目录) == 假 则
				置状态("自动替换中止：目标目录创建失败")
				返回
			结束 如果
		否则
			如果 文件操作.文件是否存在(目标目录) == 假 或 文件操作.是否为目录(目标目录) == 假 则
				置状态("自动替换中止：目标目录不存在")
				返回
			结束 如果
		结束 如果

		流程处理.提交到新线程运行()
			容错处理()
			收集条目(源目录)
			如果 包名集合.长度 <= 0 则
				流程处理.提交到主线程运行2()
					置状态("未扫描到可替换的语音包")
				结束提交到主线程()
				返回
			结束 如果
			执行复制到目标(目标目录, -1)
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

	// ===== 取目标文件的父目录路径（无父级返回空文本） =====
	方法 取父目录(路径 : 文本) : 文本
		@code
		java.io.File f = new java.io.File(#路径 == null ? "" : #路径);
		java.io.File p = f.getParentFile();
		return p == null ? "" : p.getAbsolutePath();
		@end
	结束 方法

	// ===== 复制结果校验：目标存在非空，且大小不小于源（避免旧文件残留被误判为成功） =====
	方法 复制结果有效(源路径 : 文本, 目标路径 : 文本) : 逻辑型
		@code
		java.io.File s = new java.io.File(#源路径);
		java.io.File d = new java.io.File(#目标路径);
		return d.exists() && d.length() > 0 && (!s.exists() || d.length() >= s.length());
		@end
	结束 方法

	// ===== Shizuku 是否已授权（未连接 / 旧版本 / 异常均视为未授权） =====
	方法 Shizuku已授权() : 逻辑型
		@code
		try {
			if (rikka.shizuku.Shizuku.isPreV11()) return false;
			return rikka.shizuku.Shizuku.checkSelfPermission() == android.content.pm.PackageManager.PERMISSION_GRANTED;
		} catch (Throwable t) { return false; }
		@end
	结束 方法

	// ===== 弹出 Shizuku 授权请求（系统授权框） =====
	方法 请求Shizuku授权()
		@code
		try {
			if (!rikka.shizuku.Shizuku.isPreV11()) {
				rikka.shizuku.Shizuku.requestPermission(1001);
			}
		} catch (Throwable t) { }
		@end
	结束 方法

	// ===== 经 Shizuku shell 执行命令，返回输出与退出码 =====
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
			// 后台线程先排空 stderr，避免错误输出占满管道缓冲区反向阻塞主进程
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
					} catch (Throwable ignore) { }
				}
			});
			errThread.start();
			StringBuilder sb = new StringBuilder();
			android.os.ParcelFileDescriptor inPfd = p.getInputStream();
			if (inPfd != null) {
				java.io.FileInputStream fis = new java.io.FileInputStream(inPfd.getFileDescriptor());
				byte[] buf = new byte[4096];
				int n;
				while ((n = fis.read(buf)) > 0) sb.append(new String(buf, 0, n, "UTF-8"));
			}
			errThread.join(2000);
			int code = p.waitFor();
			try { p.destroy(); } catch (Throwable ignore) { }
			return sb.toString() + " [exit=" + code + "]";
		} catch (Throwable t) {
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

	// ===== 覆盖前备份目标目录里的同名 .bank 到 备份/包名_时间戳/ =====
	方法 备份目标文件(目标文件 : 文本, 语音包名 : 文本)
		变量 开关 : 文本 = 共享数据.取文本("覆盖备份开关", "真")
		如果 开关 != "真" 则
			返回
		结束 如果
		如果 文件操作.文件是否存在(目标文件) == 假 则
			返回
		结束 如果
		变量 安全包名 : 文本 = 语音包名.替换("/", "_").替换(":", "_").删首尾空()
		如果 安全包名.为空() 则
			安全包名 = "未命名包"
		结束 如果
		变量 备份目录 : 文本 = 备份根目录 + "/" + 安全包名 + "_" + 取时间戳()
		文件操作.创建目录(备份目录)
		变量 备份文件 : 文本 = 备份目录 + "/" + 文件操作.取文件名(目标文件)
		按通道复制(目标文件, 备份文件)
	结束 方法

	// ===== 多通道复制：Shizuku 已授权走 Shizuku shell → Root su → 普通 File API =====
	方法 按通道复制(源路径 : 文本, 目标路径 : 文本) : 逻辑型
		变量 父目录 : 文本 = 取父目录(目标路径)
		如果 Shizuku已授权() 则
			变量 命令 : 文本 = "cp -f " + 壳转义(源路径) + " " + 壳转义(目标路径)
			如果 父目录.为空() == 假 则
				命令 = "mkdir -p " + 壳转义(父目录) + " && " + 命令
			结束 如果
			变量 输出 : 文本 = Shizuku执行命令(命令)
			返回 输出.寻找文本("exit=0") >= 0
		结束 如果
		如果 ROOT操作.是否ROOT() 则
			如果 父目录.为空() == 假 则
				ROOT操作.执行ROOT命令("mkdir -p " + 壳转义(父目录))
			结束 如果
			ROOT操作.执行ROOT命令("cp -f " + 壳转义(源路径) + " " + 壳转义(目标路径))
			返回 复制结果有效(源路径, 目标路径)
		结束 如果
		返回 文件操作.复制文件(源路径, 目标路径)
	结束 方法

	// ===== 复制语音包内的 .bank 到目标目录；完成后弹窗汇总成功/失败与失败清单 =====
	// 指定索引 >= 0：只替换该索引对应的单个包（手动替换）；-1：按勾选集合批量替换（自动替换）
	方法 执行复制到目标(目标目录 : 文本, 指定索引 : 整数)
		进行中 = 真
		失败清单.清空()
		本次成功 = 0
		本次失败 = 0
		流程处理.提交到新线程运行()
			容错处理()
			循环(包索引, 0, 包名集合.长度)
				如果 指定索引 >= 0 则
					如果 包索引 == 指定索引 则
						处理单个包(包索引, 目标目录)
					结束 如果
				否则
					如果 包已勾选(包名集合[包索引]) 则
						处理单个包(包索引, 目标目录)
					结束 如果
				结束 如果
			结束 循环

			变量 成功 : 整数 = 本次成功
			变量 失败 : 整数 = 本次失败
			流程处理.提交到主线程运行2()
				进行中 = 假
				置状态("替换完成：成功 " + 成功 + "，失败 " + 失败)
				弹出替换汇总(成功, 失败)
			结束提交到主线程()
			结束容错()
			进行中 = 假
		结束提交到新线程()
	结束 方法

	// ===== 替换单个语音包内的全部 .bank（备份原文件后按通道复制），累加成功/失败计数 =====
	方法 处理单个包(包索引 : 整数, 目标目录 : 文本)
		变量 包目录 : 文本 = 包目录集合[包索引]
		变量 当前包名 : 文本 = 包名集合[包索引]
		变量 包内文件 : 文本集合 = 文件操作.取子文件集合2(包目录, 文件操作.文件排序_名称排序, 真)
		循环(包内文件 -> 文件路径)
			如果 文件操作.是否为目录(文件路径) == 假 则
				变量 后缀 : 文本 = 文件操作.取文件后缀名(文件路径).到小写()
				如果 后缀 == "bank" 则
					变量 文件名 : 文本 = 文件操作.取文件名(文件路径)
					变量 目标路径 : 文本 = 目标目录 + "/" + 文件名
					备份目标文件(目标路径, 当前包名)
					变量 结果 : 逻辑型 = 按通道复制(文件路径, 目标路径)
					如果 结果 则
						本次成功 = 本次成功 + 1
					否则
						本次失败 = 本次失败 + 1
						失败清单.添加成员(当前包名 + " / " + 文件名)
					结束 如果
				结束 如果
			结束 如果
		结束 循环
	结束 方法

	// ===== 替换结果汇总弹窗：成功/失败数 + 失败文件清单 =====
	方法 弹出替换汇总(成功 : 整数, 失败 : 整数)
		@code
		final android.app.Activity act = this;
		final int ok = #成功;
		final int bad = #失败;
		StringBuilder msg = new StringBuilder();
		msg.append("成功 ").append(ok).append(" 个");
		if (bad > 0) {
			msg.append("，失败 ").append(bad).append(" 个\n\n失败文件：\n");
			for (int i = 0; i < #失败清单.size(); i++) {
				msg.append("· ").append(#失败清单.get(i)).append("\n");
			}
			msg.append("\n失败多为通道未授权、存储权限不足或目标目录不可写，请在设置页检查 Shizuku / Root / 所有文件访问。");
		} else {
			msg.append("，全部替换完成。");
		}
		android.app.AlertDialog.Builder b = new android.app.AlertDialog.Builder(act);
		b.setTitle(bad == 0 ? "替换完成" : "替换完成（有失败项）");
		b.setMessage(msg.toString());
		b.setPositiveButton("知道了", null);
		b.show();
		@end
	结束 方法

	// ===== 删除选中语音包（递归删除包文件夹，二次确认） =====
	方法 删除选中包()
		如果 已选包索引 < 0 或 已选包索引 >= 包名集合.长度 则
			置状态("请先在列表选择要删除的语音包")
			返回
		结束 如果
		@code
		final android.app.Activity act = this;
		final String dir = #包目录集合.get(#已选包索引);
		final String name = #包名集合.get(#已选包索引);
		new android.app.AlertDialog.Builder(act)
			.setTitle("删除语音包")
			.setMessage("确定删除「" + name + "」及其全部文件吗？\n目录：" + dir + "\n此操作不可恢复。")
			.setPositiveButton("删除", new android.content.DialogInterface.OnClickListener() {
				public void onClick(android.content.DialogInterface d, int w) {
					boolean ok = #<文件操作.删除文件>(dir);
					android.app.AlertDialog.Builder b2 = new android.app.AlertDialog.Builder(act);
					b2.setTitle(ok ? "已删除" : "删除失败");
					b2.setMessage(ok ? "已删除「" + name + "」，请点「扫描查看」刷新列表。" : "删除失败，请检查目录权限后重试。");
					b2.setPositiveButton("知道了", null);
					b2.show();
				}
			})
			.setNegativeButton("取消", null)
			.show();
		@end
	结束 方法

	// ===== 编辑选中包信息：改名称（同步文件夹名与 info 标题）+ 说明回写 info.txt =====
	方法 编辑选中包信息()
		如果 已选包索引 < 0 或 已选包索引 >= 包名集合.长度 则
			置状态("请先在列表选择要编辑的语音包")
			返回
		结束 如果
		@code
		final android.app.Activity act = this;
		final String oldDir = #包目录集合.get(#已选包索引);
		final String oldName = #包名集合.get(#已选包索引);
		final String oldDesc = PackHelper.readDesc(oldDir);
		android.widget.LinearLayout box = new android.widget.LinearLayout(act);
		box.setOrientation(android.widget.LinearLayout.VERTICAL);
		int pad = #<像素操作.DP到PX>(16);
		box.setPadding(pad, pad, pad, pad);
		final android.widget.EditText etName = new android.widget.EditText(act);
		etName.setHint("名称（文件夹名）");
		etName.setText(oldName);
		final android.widget.EditText etDesc = new android.widget.EditText(act);
		etDesc.setHint("说明（可留空，留空沿用原说明或默认文案）");
		etDesc.setText(oldDesc);
		etDesc.setMinLines(3);
		box.addView(etName);
		box.addView(etDesc);
		new android.app.AlertDialog.Builder(act)
			.setTitle("编辑包信息")
			.setView(box)
			.setPositiveButton("保存", new android.content.DialogInterface.OnClickListener() {
				public void onClick(android.content.DialogInterface d, int w) {
					String name = etName.getText().toString().trim();
					String desc = etDesc.getText().toString().trim();
					if (name.isEmpty() || name.matches(".*[/\\\\:*?\"<>|].*")) {
						new android.app.AlertDialog.Builder(act).setTitle("名称不合法")
							.setMessage("名称不能为空，且不能含 / : * ? \" < > | 等字符。")
							.setPositiveButton("知道了", null).show();
						return;
					}
					java.io.File target = new java.io.File(oldDir);
					if (!name.equals(oldName)) {
						java.io.File parent = target.getParentFile();
						java.io.File newF = new java.io.File(parent, name);
						if (newF.exists()) {
							new android.app.AlertDialog.Builder(act).setTitle("已存在同名包")
								.setMessage("母目录下已存在同名文件夹：" + name).setPositiveButton("知道了", null).show();
							return;
						}
						if (!target.renameTo(newF)) {
							new android.app.AlertDialog.Builder(act).setTitle("重命名失败")
								.setMessage("改名失败，请检查目录权限后重试。").setPositiveButton("知道了", null).show();
							return;
						}
						target = newF;
					}
					if (desc.isEmpty()) desc = oldDesc.isEmpty() ? "这个语音包很神秘，创建他的人什么都没说……" : oldDesc;
					boolean ok = PackHelper.writeInfo(target.getAbsolutePath(), name, desc);
					android.app.AlertDialog.Builder b2 = new android.app.AlertDialog.Builder(act);
					b2.setTitle(ok ? "已保存" : "保存失败");
					b2.setMessage(ok ? "包信息已保存，请点「扫描查看」刷新列表。" : "保存失败，请检查目录权限后重试。");
					b2.setPositiveButton("知道了", null);
					b2.show();
				}
			})
			.setNegativeButton("取消", null)
			.show();
		@end
	结束 方法

	// ===== 后台拉取版本信息，远端版本更高则主线程弹窗 =====
	方法 检查更新()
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
			try { rv = i < ra.length ? Integer.parseInt(ra[i].trim()) : 0; } catch (Exception e) { rv = 0; }
			try { lv = i < la.length ? Integer.parseInt(la[i].trim()) : 0; } catch (Exception e) { lv = 0; }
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
		b.setTitle("发现新版本 v" + ver);
		b.setMessage(note == null || note.isEmpty() ? "有新版本可用，请更新到最新版本。" : note);
		b.setPositiveButton("去更新", new android.content.DialogInterface.OnClickListener() {
			public void onClick(android.content.DialogInterface d, int w) {
				if (url != null && !url.isEmpty()) {
					android.content.Intent it = new android.content.Intent(android.content.Intent.ACTION_VIEW);
					it.setData(android.net.Uri.parse(url));
					act.startActivity(it);
				}
			}
		});
		b.setNegativeButton("以后再说", null);
		b.show();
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

	方法 被销毁()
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
				java.io.File info = new java.io.File(d, "info.txt");
				String content = "标题: " + name + "\n说明: " + desc;
				java.io.FileOutputStream o = new java.io.FileOutputStream(info);
				o.write(content.getBytes("UTF-8"));
				o.close();
				return true;
			} catch (Throwable t) { return false; }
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
				while ((line = r.readLine()) != null) {
					String low = line.trim().toLowerCase();
					int sep = low.indexOf(':');
					if (sep < 0) sep = low.indexOf('=');
					if (sep > 0) {
						String key = low.substring(0, sep).trim();
						String val = line.substring(sep + 1).trim();
						if (key.equals("说明") || key.equals("desc") || key.equals("description")) { desc = val; break; }
					}
				}
				r.close();
				return desc;
			} catch (Throwable t) { return ""; }
		}
	}
	@end
结束 类
