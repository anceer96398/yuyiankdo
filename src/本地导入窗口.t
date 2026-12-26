/*
	语音包替换器 v4.0 —— 本地导入入口窗口 · 深色暗夜 UI
	功能：
	- 两张选项卡片：导入语音包 ZIP 文件 / 选择语音 BANK 文件导入。
	- 点卡片进入对应的批量导入子窗口；返回主页面。

	语音包格式（与主页面扫描规则一致）：
	- 母目录下一个叶子文件夹（内部不再含子文件夹）= 一个语音包，文件夹名即包名。
	- 包内：.bank 参与同名覆盖替换；.mp3 仅试听；.txt 为信息说明（info.txt）。
*/

@附加权限(安卓权限.文件权限_读取)
@附加权限(安卓权限.文件权限_写入)
@附加权限(安卓权限.管理外部文件权限)
类 本地导入窗口 : 窗口

	@布局配置([[根布局=真,宽度=-1,高度=-1]])
	变量 滚动布局1 : 滚动布局
	@布局配置([[父布局=滚动布局1,宽度=-1,高度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局1 : 线性布局
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 文本框1 : 文本框

	// ===== 选项卡片 A：导入 ZIP =====
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="12dp"]])
	变量 卡片A : 线性布局
	@布局配置([[父布局=卡片A,宽度=-1,纵向布局=真,内边距="16dp"]])
	变量 线性布局A : 线性布局
	@布局配置([[父布局=线性布局A,宽度=-1,@外边距="6dp"]])
	变量 文本框A : 文本框
	@布局配置([[父布局=线性布局A,宽度=-1,@外边距="6dp"]])
	变量 文本框A2 : 文本框

	// ===== 选项卡片 B：导入 BANK =====
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="12dp"]])
	变量 卡片B : 线性布局
	@布局配置([[父布局=卡片B,宽度=-1,纵向布局=真,内边距="16dp"]])
	变量 线性布局B : 线性布局
	@布局配置([[父布局=线性布局B,宽度=-1,@外边距="6dp"]])
	变量 文本框B : 文本框
	@布局配置([[父布局=线性布局B,宽度=-1,@外边距="6dp"]])
	变量 文本框B2 : 文本框

	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 按钮4 : 按钮
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 文本框3 : 文本框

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
			#<日志工具.记录>("本地导入窗口 异常：" + t.toString());
		}
		@end
	结束 方法

	事件 本地导入窗口 : 创建完毕()
		日志工具.记录("进入本地导入页")
		申请所需权限()
		共享数据.初始化(本对象, "语音包替换器")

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
		文本框1.下内边距DP = 10
		文本框1.内容 = 语言工具.长文("本地导入", "本機匯入", "Local import")

		卡片A.支持单击 = 真
		文本框A.粗体 = 真
		文本框A.字体大小 = 16
		文本框A.字体颜色 = -854793
		文本框A.内容 = 语言工具.长文("① 导入语音包 ZIP 文件", "① 匯入語音包 ZIP 檔案", "① Import voice pack ZIP")
		文本框A2.字体颜色 = -4603700
		文本框A2.字体大小 = 13
		文本框A2.内容 = 语言工具.长文("选择已打包好的语音包 zip 文件导入母目录", "選擇已打包好的語音包 zip 檔案匯入母目錄", "Pick a packaged voice pack zip and import it into the source folder")

		卡片B.支持单击 = 真
		文本框B.粗体 = 真
		文本框B.字体大小 = 16
		文本框B.字体颜色 = -854793
		文本框B.内容 = 语言工具.长文("② 选择语音 BANK 文件导入", "② 選擇語音 BANK 檔案匯入", "② Import voice BANK files")
		文本框B2.字体颜色 = -4603700
		文本框B2.字体大小 = 13
		文本框B2.内容 = 语言工具.长文("选择 bank 语音文件编辑成本应用可预览的形式导入", "選擇 bank 語音檔案，編輯成本應用可預覽的形式匯入", "Pick bank voice files and import them in a form this app can preview")

		按钮4.背景颜色 = -14013132
		按钮4.字体颜色 = -1644050
		按钮4.对齐方式 = 对齐方式.居中
		按钮4.内边距DP = 11
		按钮4.内容 = 语言工具.长文("返回主页面", "返回主頁面", "Back to main")

		文本框3.字体颜色 = -4603700
		文本框3.对齐方式 = 对齐方式.居中
		文本框3.内容 = 语言工具.长文("请选择导入方式", "請選擇匯入方式", "Choose an import method")

		订阅事件()
		挂圆角按钮()
		// 入场动画：淡入
		变量 淡入 : 透明动画 = 透明动画.新建(0.0, 1.0)
		淡入.播放时间 = 300
		淡入.保持最终状态 = 真
		线性布局1.播放动画(淡入)
	结束 事件

	事件 卡片A:被单击()
		日志工具.记录("进入 ZIP 导入页")
		切换窗口(ZIP导入窗口)
	结束 事件

	事件 卡片B:被单击()
		日志工具.记录("进入 BANK 导入页")
		切换窗口(BANK导入窗口)
	结束 事件

	事件 按钮4:被单击()
		日志工具.记录("离开本地导入页")
		关闭窗口()
	结束 事件

	// ===== 按钮圆角背景：次灰，圆角 12dp =====
	方法 挂圆角按钮()
		@code
		float r = #<像素操作.DP到PX>(12);
		android.view.View[] btns = { #按钮4.getView() };
		for (int i = 0; i < btns.length; i++) {
			if (btns[i] == null) continue;
			android.graphics.drawable.GradientDrawable gd = new android.graphics.drawable.GradientDrawable();
			gd.setShape(android.graphics.drawable.GradientDrawable.RECTANGLE);
			gd.setCornerRadius(r);
			gd.setColor(-14013132);
			btns[i].setBackground(gd);
		}
		@end
	结束 方法
结束 类
