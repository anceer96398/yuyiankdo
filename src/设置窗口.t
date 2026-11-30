/*
	语音包替换器 v4 —— 设置窗口 · 深色暗夜 UI
	- 母目录：语音包根目录（下含多个叶子语音包子文件夹）。
	- 目标目录：游戏语音目录，.bank 同名覆盖到这里。
	- 启动时自动替换：开关为真时，每次进入主页面都会按已保存路径自动扫描并替换。
	路径与开关均写入共享数据，主页面读取。
*/

@外部依赖库("dev.rikka.shizuku:api:13.1.5")
@外部依赖库("dev.rikka.shizuku:provider:13.1.5")
@外部依赖库("dev.rikka.shizuku:aidl:13.1.5")
@外部依赖库("dev.rikka.shizuku:shared:13.1.5")
@外部依赖库("androidx.annotation:annotation:1.3.0")
类 设置窗口 : 窗口

	@布局配置([[根布局=真,宽度=-1,高度=-1]])
	变量 滚动布局1 : 滚动布局
	@布局配置([[父布局=滚动布局1,宽度=-1,高度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局1 : 线性布局
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="12dp"]])
	变量 文本框1 : 文本框
	@布局配置([[父布局=线性布局1,宽度=-1,圆角=14,卡片阴影=2,@外边距="12dp"]])
	变量 卡片1 : 卡片布局
	@布局配置([[父布局=卡片1,宽度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局2 : 线性布局
	@布局配置([[父布局=线性布局2,宽度=-1]])
	变量 文本框2 : 文本框
	@布局配置([[父布局=线性布局2,宽度=-1]])
	变量 编辑框1 : 编辑框
	@布局配置([[父布局=线性布局1,宽度=-1,圆角=14,卡片阴影=2,@外边距="12dp"]])
	变量 卡片2 : 卡片布局
	@布局配置([[父布局=卡片2,宽度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局3 : 线性布局
	@布局配置([[父布局=线性布局3,宽度=-1]])
	变量 文本框3 : 文本框
	@布局配置([[父布局=线性布局3,宽度=-1]])
	变量 编辑框2 : 编辑框
	@布局配置([[父布局=线性布局1,宽度=-1,圆角=14,卡片阴影=2,@外边距="12dp"]])
	变量 卡片3 : 卡片布局
	@布局配置([[父布局=卡片3,宽度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局4 : 线性布局
	@布局配置([[父布局=线性布局4,宽度=-1]])
	变量 文本框5 : 文本框
	@布局配置([[父布局=线性布局4,宽度=-1]])
	变量 编辑框3 : 编辑框
	@布局配置([[父布局=线性布局1,宽度=-1,圆角=14,卡片阴影=2,@外边距="12dp"]])
	变量 卡片4 : 卡片布局
	@布局配置([[父布局=卡片4,宽度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局5 : 线性布局
	@布局配置([[父布局=线性布局5,宽度=-1]])
	变量 文本框7 : 文本框
	@布局配置([[父布局=线性布局5,宽度=-1,@外边距="8dp"]])
	变量 文本框8 : 文本框
	@布局配置([[父布局=线性布局5,宽度=-1,@外边距="8dp"]])
	变量 按钮3 : 按钮
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="12dp"]])
	变量 多选框1 : 多选框
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 多选框2 : 多选框
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 按钮_选择包 : 按钮
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 按钮1 : 按钮
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 按钮2 : 按钮
	@布局配置([[父布局=线性布局1,宽度=-1]])
	变量 文本框4 : 文本框

	变量 包名集合 : 文本集合
	变量 默认母目录 : 文本 = "/storage/emulated/0/语音包替换器/语音包"

	事件 设置窗口 : 创建完毕()
		共享数据.初始化(取全局环境(), "语音包替换器")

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
		文本框1.内容 = "设置"

		卡片1.卡片背景颜色 = -14802906
		卡片1.圆角 = 14
		文本框2.粗体 = 真
		文本框2.字体颜色 = -854793
		文本框2.下内边距 = "8dp"
		文本框2.内容 = "语音包母目录（下含多个语音包子文件夹）"
		编辑框1.背景颜色 = -15263457
		编辑框1.字体颜色 = -854793
		编辑框1.提示文本颜色 = -9735552
		编辑框1.内边距 = "11dp"
		编辑框1.提示文本 = "留空使用默认目录：/storage/emulated/0/语音包替换器/语音包"

		卡片2.卡片背景颜色 = -14802906
		卡片2.圆角 = 14
		文本框3.粗体 = 真
		文本框3.字体颜色 = -854793
		文本框3.下内边距 = "8dp"
		文本框3.内容 = "游戏语音目标目录"
		编辑框2.背景颜色 = -15263457
		编辑框2.字体颜色 = -854793
		编辑框2.提示文本颜色 = -9735552
		编辑框2.内边距 = "11dp"
		编辑框2.提示文本 = "留空使用默认：…/com.gaijingames.wtm/files/sound"

		卡片3.卡片背景颜色 = -14802906
		卡片3.圆角 = 14
		文本框5.粗体 = 真
		文本框5.字体颜色 = -854793
		文本框5.下内边距 = "8dp"
		文本框5.内容 = "在线语音包清单地址（留空使用默认地址）"
		编辑框3.背景颜色 = -15263457
		编辑框3.字体颜色 = -854793
		编辑框3.提示文本颜色 = -9735552
		编辑框3.内边距 = "11dp"
		编辑框3.提示文本 = "https://…/manifest.txt，留空回退默认"

		卡片4.卡片背景颜色 = -14802906
		卡片4.圆角 = 14
		文本框7.粗体 = 真
		文本框7.字体颜色 = -854793
		文本框7.下内边距 = "8dp"
		文本框7.内容 = "权限与授权（Shizuku / Root / 文件访问）"
		文本框8.字体颜色 = -1643792
		文本框8.行距 = 1
		文本框8.最大显示行数 = 6
		按钮3.背景颜色 = -14013132
		按钮3.字体颜色 = -1644050
		按钮3.对齐方式 = 对齐方式.居中
		按钮3.内边距 = "11dp"
		按钮3.内容 = "打开 Shizuku 管理器"

		多选框1.字体颜色 = -1644050
		多选框1.内容 = "启动时自动替换"

		多选框2.字体颜色 = -1644050
		多选框2.内容 = "覆盖替换前自动备份原 .bank"

		按钮_选择包.背景颜色 = -14013132
		按钮_选择包.字体颜色 = -1644050
		按钮_选择包.对齐方式 = 对齐方式.居中
		按钮_选择包.内边距 = "11dp"

		按钮1.背景颜色 = -13058568
		按钮1.字体颜色 = -16051688
		按钮1.粗体 = 真
		按钮1.对齐方式 = 对齐方式.居中
		按钮1.内边距 = "11dp"
		按钮1.内容 = "保存设置"

		按钮2.背景颜色 = -14013132
		按钮2.字体颜色 = -1644050
		按钮2.对齐方式 = 对齐方式.居中
		按钮2.内边距 = "11dp"
		按钮2.内容 = "返回主页面"

		文本框4.字体颜色 = -4603700
		文本框4.对齐方式 = 对齐方式.居中
		文本框4.内容 = "保存后返回主页面即可生效"

		订阅事件()

		// 入场动画：淡入
		变量 淡入 : 透明动画 = 透明动画.新建(0.0, 1.0)
		淡入.播放时间 = 300
		淡入.保持最终状态 = 真
		线性布局1.播放动画(淡入)

		编辑框1.内容 = 共享数据.取文本("源目录", "")
		编辑框2.内容 = 共享数据.取文本("目标目录", "")
		编辑框3.内容 = 共享数据.取文本("清单地址", "")
		变量 开关意愿 : 文本 = 共享数据.取文本("自动替换开关", "假")
		多选框1.选中 = 开关意愿 == "真"
		变量 备份意愿 : 文本 = 共享数据.取文本("覆盖备份开关", "真")
		多选框2.选中 = 备份意愿 == "真"

		扫描包名集合()
		刷新选择按钮文字()
		刷新权限状态()
	结束 事件

	事件 多选框1:选中状态改变(选中 : 逻辑型)
		如果 选中 则
			共享数据.置文本("自动替换开关", "真")
		否则
			共享数据.置文本("自动替换开关", "假")
		结束 如果
	结束 事件

	事件 多选框2:选中状态改变(选中 : 逻辑型)
		如果 选中 则
			共享数据.置文本("覆盖备份开关", "真")
		否则
			共享数据.置文本("覆盖备份开关", "假")
		结束 如果
	结束 事件

	// ===== 生效母目录：留空回退默认母目录 =====
	方法 取生效母目录本地() : 文本
		变量 已填 : 文本 = 编辑框1.内容.删首尾空()
		如果 已填.为空() 则
			返回 默认母目录
		结束 如果
		返回 已填
	结束 方法

	方法 目录含子目录(目录路径 : 文本) : 逻辑型
		变量 子项 : 文本集合 = 文件操作.取子文件集合2(目录路径, 文件操作.文件排序_名称排序, 真)
		循环(子项 -> 项)
			如果 文件操作.是否为目录(项) 则
				返回 真
			结束 如果
		结束 循环
		返回 假
	结束 方法

	// 扫描母目录下叶子语音包名（内部不再含子目录的子文件夹）
	方法 扫描包名集合()
		包名集合.清空()
		变量 母目录 : 文本 = 取生效母目录本地()
		如果 文件操作.是否为目录(母目录) == 假 则
			返回
		结束 如果
		变量 子项 : 文本集合 = 文件操作.取子文件集合2(母目录, 文件操作.文件排序_名称排序, 真)
		循环(子项 -> 项)
			如果 文件操作.是否为目录(项) 且 目录含子目录(项) == 假 则
				包名集合.添加成员(文件操作.取文件名(项))
			结束 如果
		结束 循环
	结束 方法

	// 统计当前勾选的包数量（未保存过选择视为全选）
	方法 统计已选数量() : 整数
		@code
		String saved = #<共享数据.取文本>("已选语音包", "");
		if (saved == null) saved = "";
		saved = saved.trim();
		int n = #包名集合.size();
		if (saved.isEmpty()) return n;
		java.util.Set<String> sel = new java.util.HashSet<>();
		for (String s : saved.split(",")) sel.add(s.trim());
		int c = 0;
		for (int i = 0; i < n; i++) {
			if (sel.contains(#包名集合.get(i).trim())) c++;
		}
		return c;
		@end
	结束 方法

	方法 刷新选择按钮文字()
		如果 包名集合.长度 <= 0 则
			按钮_选择包.内容 = "选择替换的语音包（暂无语音包）"
			返回
		结束 如果
		按钮_选择包.内容 = "选择替换的语音包（已选 " + 统计已选数量() + " / " + 包名集合.长度 + " 个）"
	结束 方法

	// ===== Shizuku 管理器是否已安装 =====
	方法 Shizuku是否安装() : 逻辑型
		@code
		try {
			this.getPackageManager().getPackageInfo("moe.shizuku.privileged.api", 0);
			return true;
		} catch (android.content.pm.PackageManager.NameNotFoundException e) {
			return false;
		}
		@end
	结束 方法

	// ===== Shizuku 服务是否已连接（binder 是否注入；未注册 Provider / 未激活时为 false） =====
	方法 Shizuku服务已连接() : 逻辑型
		@code
		try {
			return rikka.shizuku.Shizuku.getBinder() != null;
		} catch (Throwable t) { return false; }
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

	// ===== 是否走新存储模型管控（API30+ 且 targetSdk≥30 才受「所有文件访问」开关管控） =====
	方法 走新存储模型() : 逻辑型
		@code
		try {
			return android.os.Build.VERSION.SDK_INT >= 30 && this.getApplicationInfo().targetSdkVersion >= 30;
		} catch (Throwable t) { return false; }
		@end
	结束 方法

	// ===== 文件访问是否就绪：新模型查 All Files 开关；旧模型 / 低版本视为就绪（不套新开关口径） =====
	方法 所有文件已授权() : 逻辑型
		@code
		try {
			if (android.os.Build.VERSION.SDK_INT < 30 || this.getApplicationInfo().targetSdkVersion < 30) {
				return true;
			}
			return android.os.Environment.isExternalStorageManager();
		} catch (Throwable t) { return true; }
		@end
	结束 方法

	// ===== 刷新权限状态摘要：Shizuku / Root / 所有文件访问 =====
	方法 刷新权限状态()
		变量 行1 : 文本 = ""
		如果 Shizuku是否安装() 则
			如果 Shizuku服务已连接() == 假 则
				行1 = "Shizuku：已安装，服务未连接（请在 Shizuku 管理器激活服务后重进本页）"
				按钮3.内容 = "打开 Shizuku 管理器"
			否则
				如果 Shizuku已授权() 则
					行1 = "Shizuku：已授权"
					按钮3.内容 = "打开 Shizuku 管理器"
				否则
					行1 = "Shizuku：已安装，未授权（点下方按钮授权）"
					按钮3.内容 = "请求 Shizuku 授权"
				结束 如果
			结束 如果
		否则
			行1 = "Shizuku：未安装（需先安装并在 Shizuku 中激活服务）"
			按钮3.内容 = "打开 Shizuku 管理器"
		结束 如果
		变量 行2 : 文本 = ""
		如果 ROOT操作.是否ROOT() 则
			行2 = "Root：可用"
		否则
			行2 = "Root：不可用"
		结束 如果
		变量 行3 : 文本 = ""
		如果 走新存储模型() 则
			如果 所有文件已授权() 则
				行3 = "所有文件访问：已授权"
			否则
				行3 = "所有文件访问：未授权（在系统设置-应用-权限中开启）"
			结束 如果
		否则
			行3 = "存储：旧模型模式（旧版存储权限即可，无需所有文件访问）"
		结束 如果
		文本框8.内容 = 行1 + "\n" + 行2 + "\n" + 行3
	结束 方法

	// ===== 跳转 Shizuku 管理器（未安装则在状态行提示） =====
	方法 打开Shizuku管理器()
		如果 Shizuku是否安装() == 假 则
			文本框4.内容 = "未检测到 Shizuku，请先安装 Shizuku 管理器"
			返回
		结束 如果
		@code
		android.content.Intent it = this.getPackageManager().getLaunchIntentForPackage("moe.shizuku.privileged.api");
		if (it != null) {
			it.addFlags(android.content.Intent.FLAG_ACTIVITY_NEW_TASK);
			this.startActivity(it);
		}
		@end
	结束 方法

	事件 按钮3:被单击()
		如果 Shizuku是否安装() == 假 则
			文本框4.内容 = "未检测到 Shizuku，请先安装 Shizuku 管理器"
			返回
		结束 如果
		如果 Shizuku已授权() == 假 则
			请求Shizuku授权()
			文本框4.内容 = "已弹出授权请求，请在 Shizuku 弹窗中允许后重进本页"
			返回
		结束 如果
		打开Shizuku管理器()
	结束 事件

	// 弹出系统多选对话框，勾选要参与替换的语音包
	方法 打开包选择对话框()
		@code
		final android.app.Activity act = this;
		final int n = #包名集合.size();
		final String[] names = new String[n];
		for (int i = 0; i < n; i++) names[i] = #包名集合.get(i);
		final boolean[] checked = new boolean[n];
		String saved = #<共享数据.取文本>("已选语音包", "");
		if (saved == null) saved = "";
		saved = saved.trim();
		java.util.Set<String> sel = new java.util.HashSet<>();
		if (saved.isEmpty()) {
			for (int i = 0; i < n; i++) checked[i] = true;
		} else {
			for (String s : saved.split(",")) sel.add(s.trim());
			for (int i = 0; i < n; i++) checked[i] = sel.contains(names[i].trim());
		}
		android.app.AlertDialog.Builder b = new android.app.AlertDialog.Builder(act);
		b.setTitle("选择要替换的语音包");
		if (n == 0) {
			b.setMessage("母目录下暂未扫描到语音包");
			b.setPositiveButton("确定", null);
		} else {
			b.setMultiChoiceItems(names, checked, new android.content.DialogInterface.OnMultiChoiceClickListener() {
				public void onClick(android.content.DialogInterface d, int idx, boolean state) {
					checked[idx] = state;
				}
			});
			b.setPositiveButton("确定", new android.content.DialogInterface.OnClickListener() {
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
					#<共享数据.置文本>("已选语音包", sb.toString());
					String text;
					if (n == 0) {
						text = "选择替换的语音包（暂无语音包）";
					} else {
						text = "选择替换的语音包（已选 " + cnt + " / " + n + " 个）";
					}
					((android.widget.Button) #按钮_选择包.getView()).setText(text);
				}
			});
			b.setNegativeButton("取消", null);
		}
		b.show();
		@end
	结束 方法

	事件 按钮_选择包:被单击()
		扫描包名集合()
		打开包选择对话框()
	结束 事件

	事件 按钮1:被单击()
		变量 源目录 : 文本 = 编辑框1.内容.删首尾空()
		变量 目标目录 : 文本 = 编辑框2.内容.删首尾空()
		共享数据.置文本("源目录", 源目录)
		共享数据.置文本("目标目录", 目标目录)
		共享数据.置文本("清单地址", 编辑框3.内容.删首尾空())
		如果 多选框1.选中 则
			共享数据.置文本("自动替换开关", "真")
		否则
			共享数据.置文本("自动替换开关", "假")
		结束 如果
		如果 多选框2.选中 则
			共享数据.置文本("覆盖备份开关", "真")
		否则
			共享数据.置文本("覆盖备份开关", "假")
		结束 如果
		文本框4.内容 = "设置已保存"
		弹出提示("设置已保存", 真)
	结束 事件

	事件 按钮2:被单击()
		关闭窗口()
	结束 事件
结束 类
