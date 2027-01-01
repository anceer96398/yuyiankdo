/*
	语音包替换器 v4.0 —— BANK 归包导入窗口 · 深色暗夜 UI
	功能：
	- 多选 bank/mp3 文件累积到「导入列表」，可移除选中项；归入同一个新的可预览语音包。
	- 包名称可填，留空取首个文件主名；说明可留空（留空用默认文案）。
	- 重名旧包改名留档避让，不覆盖；复制完成写入 info.txt。
	语音包格式（与主页面扫描规则一致）：
	- 母目录下一个叶子文件夹（内部不再含子文件夹）= 一个语音包，文件夹名即包名。
	- 包内：.bank 参与同名覆盖替换；.mp3 仅试听；.txt 为信息说明（info.txt）。
*/
@附加权限(安卓权限.文件权限_读取)
@附加权限(安卓权限.文件权限_写入)
@附加权限(安卓权限.管理外部文件权限)
类 BANK导入窗口 : 窗口
	变量 默认母目录 : 文本 = "/storage/emulated/0/VoicePackReplacer/packs"
	变量 bank请求码 : 整数 = 1012
	变量 进行中 : 逻辑型 = 假
	// ===== 导入列表数据 =====
	变量 uri集合 : 文本集合
	变量 名集合 : 文本集合
	变量 大小集合 : 文本集合
	变量 已选索引 : 整数 = -1
	变量 成功数 : 整数 = 0
	变量 失败数 : 整数 = 0
	变量 是否避让 : 逻辑型 = 假
	变量 加入数 : 整数 = 0
	变量 跳过数 : 整数 = 0
	// ===== @code 内暂存本次选中文件记录（每行：名称|||uri|||大小），回结绳层再回填集合 =====
	变量 待加记录 : 文本 = ""
	@布局配置([[根布局=真,宽度=-1,高度=-1]])
	变量 滚动布局1 : 滚动布局
	@布局配置([[父布局=滚动布局1,宽度=-1,高度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局1 : 线性布局
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 文本框1 : 文本框
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="12dp"]])
	变量 卡片A : 线性布局
	@布局配置([[父布局=卡片A,宽度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局A : 线性布局
	@布局配置([[父布局=线性布局A,宽度=-1,@外边距="8dp"]])
	变量 编辑框名 : 编辑框
	@布局配置([[父布局=线性布局A,宽度=-1,@外边距="8dp"]])
	变量 编辑框说明 : 编辑框
	@布局配置([[父布局=线性布局A,宽度=-1,@外边距="8dp"]])
	变量 文本框2 : 文本框
	@布局配置([[父布局=线性布局A,宽度=-1,@外边距="8dp"]])
	变量 文本列表框1 : 文本列表框
	@布局配置([[父布局=线性布局A,宽度=-1,高度="10dp",@外边距="8dp"]])
	变量 进度条1 : 进度条
	@布局配置([[父布局=线性布局A,宽度=-1,@外边距="10dp"]])
	变量 按钮1 : 按钮
	@布局配置([[父布局=线性布局A,宽度=-1,@外边距="10dp"]])
	变量 按钮2 : 按钮
	@布局配置([[父布局=线性布局A,宽度=-1,@外边距="10dp"]])
	变量 按钮3 : 按钮
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 按钮4 : 按钮
	@布局配置([[父布局=线性布局1,宽度=-1]])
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
			#<日志工具.记录>("BANK导入窗口 异常：" + t.toString());
		}
		@end
	结束 方法

	事件 BANK导入窗口 : 创建完毕()
		日志工具.记录("进入 BANK 导入页")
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
		文本框1.内容 = 语言工具.长文("选择语音 BANK 文件导入", "選擇語音 BANK 檔案匯入", "Import voice BANK files")
		编辑框名.背景颜色 = -15263457
		编辑框名.字体颜色 = -854793
		编辑框名.提示文本颜色 = -9735552
		编辑框名.内边距DP = 11
		编辑框名.单行输入 = 真
		编辑框名.提示文本 = 语言工具.长文("包名称（留空取首个文件名）", "包名稱（留空取首個檔案名）", "Pack name (empty = first file name)")
		编辑框说明.背景颜色 = -15263457
		编辑框说明.字体颜色 = -854793
		编辑框说明.提示文本颜色 = -9735552
		编辑框说明.内边距DP = 11
		编辑框说明.提示文本 = 语言工具.长文("TXT 信息说明（可留空）", "TXT 資訊說明（可留空）", "TXT notes (optional)")
		文本框2.字体颜色 = -4603700
		文本框2.内容 = 语言工具.长文("导入列表", "匯入列表", "Import list")
		文本列表框1.高度DP = 200
		文本列表框1.分割线颜色 = -4603700
		文本列表框1.分割线高度 = 像素操作.DP到PX(1)
		文本列表框1.显示滑块条 = 真
		进度条1.可视 = 假
		进度条1.最大进度 = 100
		进度条1.进度 = 0
		进度条1.模糊进度 = 假
		按钮1.背景颜色 = -14013132
		按钮1.字体颜色 = -1644050
		按钮1.对齐方式 = 对齐方式.居中
		按钮1.内边距DP = 11
		按钮1.内容 = 语言工具.长文("本地选取 bank / mp3", "本機選取 bank／mp3", "Pick bank / mp3 locally")
		按钮2.背景颜色 = -14013132
		按钮2.字体颜色 = -1644050
		按钮2.对齐方式 = 对齐方式.居中
		按钮2.内边距DP = 11
		按钮2.内容 = 语言工具.长文("移除选中的文件", "移除選取的檔案", "Remove selected files")
		按钮3.背景颜色 = -13058568
		按钮3.字体颜色 = -16051688
		按钮3.粗体 = 真
		按钮3.对齐方式 = 对齐方式.居中
		按钮3.内边距DP = 11
		按钮3.内容 = 语言工具.长文("开始导入", "開始匯入", "Start import")
		按钮4.背景颜色 = -14013132
		按钮4.字体颜色 = -1644050
		按钮4.对齐方式 = 对齐方式.居中
		按钮4.内边距DP = 11
		按钮4.内容 = 语言工具.长文("返回主页面", "返回主頁面", "Back to main")
		文本框3.字体颜色 = -4603700
		文本框3.对齐方式 = 对齐方式.居中
		文本框3.内容 = 语言工具.长文("就绪", "就緒", "Ready")
		订阅事件()
		挂圆角按钮()
		刷新列表()
		// 入场动画：淡入
		变量 淡入 : 透明动画 = 透明动画.新建(0.0, 1.0)
		淡入.播放时间 = 300
		淡入.保持最终状态 = 真
		线性布局1.播放动画(淡入)
	结束 事件
	事件 按钮1:被单击()
		日志工具.记录("点击选择 BANK")
		选择BANK()
	结束 事件
	事件 按钮2:被单击()
		日志工具.记录("点击移除所选 BANK")
		移除选中()
	结束 事件
	事件 按钮3:被单击()
		开始导入()
	结束 事件
	事件 按钮4:被单击()
		日志工具.记录("离开 BANK 导入页")
		关闭窗口()
	结束 事件
	事件 文本列表框1:项目被单击(被单击组件 : 可视化组件, 索引 : 整数)
		如果 索引 >= 0 且 索引 < 名集合.长度 则
			已选索引 = 索引
			刷新列表()
		结束 如果
	结束 事件
	// ===== 解析生效母目录：设置页留空时回退默认母目录 =====
	方法 取生效母目录() : 文本
		变量 已填 : 文本 = 共享数据.取文本("源目录", "").删首尾空()
		如果 已填.为空() 则
			返回 默认母目录
		结束 如果
		返回 已填
	结束 方法
	// ===== 目录是否存在且可写 =====
	方法 目录可写(路径 : 文本) : 逻辑型
		@code
		try {
			java.io.File f = new java.io.File(#路径);
			f.mkdirs();
			if (!f.exists() || !f.isDirectory()) return false;
			java.io.File probe = new java.io.File(f, ".write_test");
			java.io.FileOutputStream o = new java.io.FileOutputStream(probe);
			o.write(1);
			o.close();
			probe.delete();
			return f.canWrite();
		} catch (Throwable t) {
			#<日志工具.记录>("BANK导入窗口.t 异常：" + t.toString()); return false; }
		@end
	结束 方法
	// ===== 是否已授予「所有文件访问」权限（Android 11+；低版本视为已满足） =====
	方法 是否已授权所有文件() : 逻辑型
		@code
		try {
			if (android.os.Build.VERSION.SDK_INT < 30 || this.getApplicationInfo().targetSdkVersion < 30) return true;
			return android.os.Environment.isExternalStorageManager();
		} catch (Throwable t) {
			#<日志工具.记录>("BANK导入窗口.t 异常：" + t.toString()); return false;
		}
		@end
	结束 方法
	// ===== 引导去系统设置开启「所有文件访问」 =====
	方法 提示所有文件权限()
		@code
		final android.app.Activity act = this;
		android.app.AlertDialog.Builder b = new android.app.AlertDialog.Builder(act);
		b.setTitle(#<语言工具.长文>("需要存储权限", "需要儲存權限", "Storage permission needed"));
		b.setMessage(#<语言工具.长文>("读写语音包母目录需要「所有文件访问」权限，是否现在去开启？", "讀寫語音包母目錄需要「所有檔案存取」權限，是否現在去開啟？", "All-files access is required to write to the pack folder. Open settings now?"));
		b.setPositiveButton(#<语言工具.长文>("去开启", "去開啟", "Open settings"), new android.content.DialogInterface.OnClickListener() {
			public void onClick(android.content.DialogInterface d, int w) {
				try {
					android.content.Intent it = new android.content.Intent("android.settings.MANAGE_APP_ALL_FILES_ACCESS_PERMISSION");
					it.setData(android.net.Uri.parse("package:" + act.getPackageName()));
					it.addFlags(android.content.Intent.FLAG_ACTIVITY_NEW_TASK);
					act.startActivity(it);
				} catch (Throwable t1) {
					#<日志工具.记录>("BANK导入窗口.t 异常：" + t1.toString());
					try {
						act.startActivity(new android.content.Intent("android.settings.MANAGE_ALL_FILES_ACCESS_PERMISSION"));
					} catch (Throwable t2) {
						#<日志工具.记录>("BANK导入窗口.t 异常：" + t2.toString()); }
				}
			}
		});
		b.setNegativeButton(#<语言工具.长文>("以后再说", "以後再說", "Later"), null);
		#<弹窗辅助.暗色化>(b.show());
		@end
	结束 方法
	// ===== 取当前时间戳 =====
	方法 取时间戳() : 文本
		@code
		return String.valueOf(System.currentTimeMillis());
		@end
	结束 方法
	// ===== 打开系统多选文件选择器 =====
	方法 选择BANK()
		如果 进行中 则
			返回
		结束 如果
		变量 根目录 : 文本 = 取生效母目录()
		如果 是否已授权所有文件() == 假 则
			提示所有文件权限()
			返回
		结束 如果
		如果 目录可写(根目录) == 假 则
			变量 _V101 : 文本 = 语言工具.长文("存放目录不可写：", "存放目錄不可寫：", "Storage folder not writable: ") + 根目录
			置状态(_V101)
			变量 _T1 : 文本 = 语言工具.长文("无法导入", "無法匯入", "Cannot import")
			变量 _M1 : 文本 = 语言工具.长文("存放目录不存在或不可写，请检查路径与存储权限：\n", "存放目錄不存在或不可寫，請檢查路徑與儲存權限：\n", "Storage folder missing or not writable; check the path and storage permission:\n") + 根目录
			弹出结果(_T1, _M1)
			返回
		结束 如果
		进行中 = 真
		变量 _V104 : 文本 = 语言工具.长文("正在读取文件…", "正在讀取檔案…", "Reading files…")
		开始进度(100, _V104)
		@code
		android.content.Intent intent = new android.content.Intent(android.content.Intent.ACTION_GET_CONTENT);
		intent.setType("*/*");
		intent.addCategory(android.content.Intent.CATEGORY_OPENABLE);
		intent.putExtra(android.content.Intent.EXTRA_ALLOW_MULTIPLE, true);
		this.startActivityForResult(intent, #bank请求码);
		@end
	结束 方法
	// ===== 文件选择返回（虚拟事件用 事件 语法落地，槽位才会注册） =====
	事件 BANK导入窗口 : 获得返回数据(请求码 : 整数, 结果码 : 整数, 数据 : 启动信息)
		如果 请求码 == bank请求码 则
			如果 结果码 == -1 则
				加入所选BANK(数据)
			否则
				进行中 = 假
				结束进度()
			结束 如果
		结束 如果
	结束 事件
	// ===== @code 收集所选 bank/mp3 的 uri 与文件名；记录先拼到标量成员，回结绳层回填集合 =====
	方法 加入所选BANK(数据 : 启动信息)
		@code
		android.content.Intent data = #数据;
		#待加记录 = "";
		if (data == null) { #进行中 = false; return; }
		android.content.ContentResolver cr = getContentResolver();
		java.util.List<android.net.Uri> uris = new java.util.ArrayList<>();
		android.content.ClipData clip = data.getClipData();
		if (clip != null) {
			for (int i = 0; i < clip.getItemCount(); i++) uris.add(clip.getItemAt(i).getUri());
		} else if (data.getData() != null) {
			uris.add(data.getData());
		}
		int added = 0, skip = 0;
		for (android.net.Uri uri : uris) {
			String name = null;
			String sizeStr = "-";
			android.database.Cursor c = null;
			try {
				c = cr.query(uri, new String[]{android.provider.OpenableColumns.DISPLAY_NAME, android.provider.OpenableColumns.SIZE}, null, null, null);
				if (c != null && c.moveToFirst()) {
					int idx = c.getColumnIndex(android.provider.OpenableColumns.DISPLAY_NAME);
					if (idx >= 0) name = c.getString(idx);
					int sizeIdx = c.getColumnIndex(android.provider.OpenableColumns.SIZE);
					if (sizeIdx >= 0 && !c.isNull(sizeIdx)) {
						long sz = c.getLong(sizeIdx);
						if (sz > 0) {
							if (sz < 1024) sizeStr = sz + "B";
							else if (sz < 1024 * 1024) sizeStr = String.format("%.1fKB", sz / 1024.0);
							else sizeStr = String.format("%.1fMB", sz / (1024.0 * 1024));
						}
					}
				}
			} catch (Throwable t) { android.util.Log.e("VoicePackBank", t.toString()); #<日志工具.记录>("VoicePackBank：" + t.toString()); } finally { if (c != null) c.close(); }
			if (name == null || name.isEmpty()) { skip++; continue; }
			String low = name.toLowerCase();
			if (!low.endsWith(".bank") && !low.endsWith(".mp3")) { skip++; continue; }
			#待加记录 = (#待加记录 == null ? "" : #待加记录) + name + "|||" + uri.toString() + "|||" + sizeStr + "\n";
			added++;
		}
		#进行中 = false;
		#加入数 = added;
		#跳过数 = skip;
		@end
		// 回结绳层拆分记录、去重后回填集合（集合成员必须由结绳层添加成员）
		如果 待加记录.为空() == 假 则
			变量 记录行 : 文本[] = 待加记录.分割文本("\n")
			循环(记录行 -> 行)
				变量 项 : 文本 = 行.删首尾空()
				如果 项.为空() == 假 则
					变量 分隔1 : 整数 = 项.寻找文本("|||", 0)
					如果 分隔1 > 0 则
						变量 nm : 文本 = 项.取文本左边(分隔1).删首尾空()
						变量 余 : 文本 = 项.取文本右边(分隔1 + 3).删首尾空()
						变量 分隔2 : 整数 = 余.寻找文本("|||", 0)
						如果 分隔2 > 0 则
							变量 uv : 文本 = 余.取文本左边(分隔2).删首尾空()
							变量 sz : 文本 = 余.取文本右边(分隔2 + 3).删首尾空()
							如果 名集合.是否存在(nm) == 假 则
								名集合.添加成员(nm)
								uri集合.添加成员(uv)
								大小集合.添加成员(sz)
							结束 如果
						结束 如果
					结束 如果
				结束 如果
			结束 循环
		结束 如果
		待加记录 = ""
		刷新列表()
		结束进度()
		变量 提示 : 文本
		如果 加入数 > 0 则
			提示 = 语言工具.长文("已加入 ", "已加入 ", "Added ") + 加入数 + " 个文件到导入列表"
		否则
			提示 = 语言工具.长文("没有可加入的 bank/mp3 文件", "沒有可加入的 bank／mp3 檔案", "No bank/mp3 files to add")
		结束 如果
		如果 跳过数 > 0 则
			提示 = 提示 + 语言工具.长文("（跳过 ", "（略過 ", "(skipped ") + 跳过数 + " 个）"
		结束 如果
		置状态(提示)
	结束 方法
	// ===== 刷新导入列表 =====
	方法 刷新列表()
		文本列表框1.清空()
		循环(i, 0, 名集合.长度)
			变量 原名 : 文本 = 名集合[i]
			变量 大小 : 文本 = 大小集合[i]
			变量 展示名 : 文本 = (i + 1).到文本() + ". " + 文件类型角标(原名) + " " + 原名 + "　" + 大小
			如果 i == 已选索引 则
				展示名 = "▶ " + 展示名
			否则
				展示名 = "　　" + 展示名
			结束 如果
			文本列表框1.添加项目(展示名)
		结束 循环
		如果 名集合.长度 <= 0 则
			变量 _V105 : 文本 = 语言工具.长文("（列表为空，请先选取 bank/mp3 文件）", "（列表為空，請先選取 bank／mp3 檔案）", "(List is empty; pick bank/mp3 files first)")
			文本列表框1.添加项目(_V105)
		结束 如果
		文本框2.内容 = 语言工具.长文("导入列表（", "匯入列表（", "Import list (") + 名集合.长度.到文本() + "）"
		文本列表框1.更新项目()
		提亮列表项()
	结束 方法
	// ===== 文件名类型角标 =====
	方法 文件类型角标(名 : 文本) : 文本
		变量 低 : 文本 = 名.到小写()
		如果 低.结尾为(".bank") 则
			返回 "[bank]"
		结束 如果
		如果 低.结尾为(".mp3") 则
			返回 "[mp3]"
		结束 如果
		如果 低.结尾为(".zip") 则
			返回 "[zip]"
		结束 如果
		返回 "[文件]"
	结束 方法
	// ===== 遍历列表条目：未选提亮字色；选中项青蓝底深字加粗高亮；条目上下留白加大 =====
	方法 提亮列表项()
		@code
		android.widget.ListView lv = (android.widget.ListView) #文本列表框1.getView();
		if (lv == null) { return; }
		final Runnable paint = new Runnable() {
			public void run() {
				int sel = #已选索引;
				int padH = #<像素操作.DP到PX>(12);
				int padV = #<像素操作.DP到PX>(14);
				for (int i = 0; i < lv.getChildCount(); i++) {
					android.view.View v = lv.getChildAt(i);
					if (v instanceof android.widget.TextView) {
						android.widget.TextView tv = (android.widget.TextView) v;
						int pos = lv.getFirstVisiblePosition() + i;
						tv.setPadding(padH, padV, padH, padV);
						if (pos == sel) {
							tv.setBackgroundColor(-13058568);
							tv.setTextColor(-16051688);
							tv.setTypeface(tv.getTypeface(), android.graphics.Typeface.BOLD);
						} else {
							tv.setBackgroundColor(0);
							tv.setTextColor(-1643792);
							tv.setTypeface(android.graphics.Typeface.DEFAULT);
						}
					}
				}
			}
		};
		lv.post(paint);
		lv.postDelayed(paint, 120);
		lv.postDelayed(paint, 300);
		@end
	结束 方法
	// ===== 进度条：开始阶段提示 =====
	方法 开始进度(总数 : 整数, 文案 : 文本)
		进度条1.可视 = 真
		进度条1.最大进度 = 总数
		进度条1.进度 = 0
		进度条1.模糊进度 = 总数 <= 0
		置状态(文案)
	结束 方法
	// ===== 进度条：更新到第 已完成 个 =====
	方法 更新进度(已完成 : 整数, 文案 : 文本)
		进度条1.进度 = 已完成
		如果 文案.为空() == 假 则
			置状态(文案)
		结束 如果
	结束 方法
	// ===== 进度条：结束隐藏 =====
	方法 结束进度()
		进度条1.可视 = 假
		进度条1.进度 = 0
	结束 方法
	// ===== 移除列表中选中的文件 =====
	方法 移除选中()
		如果 进行中 则
			返回
		结束 如果
		如果 已选索引 < 0 或 已选索引 >= 名集合.长度 则
			变量 _V106 : 文本 = 语言工具.长文("请先在列表选择要移除的文件", "請先在列表選擇要移除的檔案", "Select files in the list before removing")
			置状态(_V106)
			返回
		结束 如果
		uri集合.删除成员(已选索引)
		名集合.删除成员(已选索引)
		大小集合.删除成员(已选索引)
		如果 已选索引 >= 名集合.长度 则
			已选索引 = 名集合.长度 - 1
		结束 如果
		刷新列表()
		变量 _V107 : 文本 = 语言工具.长文("已移除选中的文件", "已移除選取的檔案", "Selected files removed")
		置状态(_V107)
	结束 方法
	// ===== 开始导入：归入同一个新包 =====
	方法 开始导入()
		日志工具.记录("开始导入 BANK，共 " + 名集合.长度 + " 个")
		如果 进行中 则
			返回
		结束 如果
		如果 名集合.长度 <= 0 则
			变量 _V108 : 文本 = 语言工具.长文("导入列表为空，请先选取 bank/mp3 文件", "匯入列表為空，請先選取 bank／mp3 檔案", "Import list is empty; pick bank/mp3 files first")
			置状态(_V108)
			变量 _V110 : 文本 = 语言工具.长文("导入列表为空，请先选取 bank/mp3 文件", "匯入列表為空，請先選取 bank／mp3 檔案", "Import list is empty; pick bank/mp3 files first")
			变量 _M2 : 文本 = 语言工具.长文("导入列表为空，请先选取 bank/mp3 文件", "匯入列表為空，請先選取 bank／mp3 檔案", "Import list is empty; pick bank/mp3 files first")
			弹出结果(_V110, _M2)
			返回
		结束 如果
		变量 根目录 : 文本 = 取生效母目录()
		如果 是否已授权所有文件() == 假 则
			提示所有文件权限()
			返回
		结束 如果
		如果 目录可写(根目录) == 假 则
			变量 _V111 : 文本 = 语言工具.长文("存放目录不可写：", "存放目錄不可寫：", "Storage folder not writable: ") + 根目录
			置状态(_V111)
			变量 _T3 : 文本 = 语言工具.长文("无法导入", "無法匯入", "Cannot import")
			变量 _M3 : 文本 = 语言工具.长文("存放目录不存在或不可写，请检查路径与存储权限：\n", "存放目錄不存在或不可寫，請檢查路徑與儲存權限：\n", "Storage folder missing or not writable; check the path and storage permission:\n") + 根目录
			弹出结果(_T3, _M3)
			返回
		结束 如果
		变量 最终包名 : 文本 = 编辑框名.内容.删首尾空()
		如果 最终包名.为空() 则
			变量 首名 : 文本 = 名集合[0]
			变量 点位置 : 整数 = 首名.寻找文本(".", 0)
			如果 点位置 > 0 则
				最终包名 = 首名.取文本左边(点位置)
			否则
				最终包名 = 首名
			结束 如果
		结束 如果
		最终包名 = 最终包名.替换("/", "_").替换("\\", "_").替换(":", "_").替换("*", "_").替换("?", "_").替换("\"", "_").替换("<", "_").替换(">", "_").替换("|", "_").删首尾空()
		如果 最终包名.为空() 则
			最终包名 = 语言工具.长文("语音包_", "語音包_", "VoicePack_") + 取时间戳()
		结束 如果
		变量 说明 : 文本 = 编辑框说明.内容.删首尾空()
		如果 说明.为空() 则
			说明 = "这个语音包很神秘，创建他的人什么都没说……"
		结束 如果
		进行中 = 真
		变量 _V114 : 文本 = 语言工具.长文("正在归包…", "正在歸包…", "Grouping into a pack…")
		开始进度(名集合.长度, _V114)
		变量 根目录副本 : 文本 = 根目录
		变量 包名副本 : 文本 = 最终包名
		变量 说明副本 : 文本 = 说明
		流程处理.提交到新线程运行()
			容错处理()
			归包复制(根目录副本, 包名副本, 说明副本)
			进行中 = 假
			变量 汇总 : 文本 = 语言工具.长文("成功 ", "成功 ", "Success: ") + 成功数 + " 个，失败 " + 失败数 + " 个"
			如果 是否避让 则
				汇总 = 汇总 + 语言工具.长文("\n原同名包已改名留档，未被覆盖", "\n原同名包已改名留存，未被覆蓋", "\nThe old same-name pack was renamed and kept, not overwritten")
			结束 如果
			汇总 = 汇总 + 语言工具.长文("\n包：", "\n包：", "\nPack: ") + 包名副本
			变量 状态文 : 文本 = ""
			变量 结果标题 : 文本 = ""
			变量 结果正文 : 文本 = 汇总
			如果 成功数 > 0 则
				状态文 = 语言工具.长文("导入完成，成功 ", "匯入完成，成功 ", "Import finished, succeeded: ") + 成功数 + " 个"
				结果标题 = 语言工具.长文("导入完成", "匯入完成", "Import finished")
				结果正文 = 汇总 + 语言工具.长文("\n可回主页面扫描查看", "\n可回主頁面掃描檢視", "\nGo back to main and scan to view")
			否则
				状态文 = 语言工具.长文("导入失败", "匯入失敗", "Import failed")
				结果标题 = 语言工具.长文("导入失败", "匯入失敗", "Import failed")
			结束 如果
			变量 状态文副本 : 文本 = 状态文
			变量 结果标题副本 : 文本 = 结果标题
			变量 结果正文副本 : 文本 = 结果正文
			流程处理.提交到主线程运行2()
				结束进度()
				如果 成功数 > 0 则
					uri集合.清空()
					名集合.清空()
					大小集合.清空()
					已选索引 = -1
					编辑框名.内容 = ""
					编辑框说明.内容 = ""
				结束 如果
				刷新列表()
				置状态(状态文副本)
				弹出结果(结果标题副本, 结果正文副本)
			结束提交到主线程()
			结束容错()
		结束提交到新线程()
	结束 方法

	// ===== 避让旧同名包并创建新包目录，返回包目录绝对路径 =====
	方法 准备包目录(根目录 : 文本, 最终包名 : 文本) : 文本
		@code
		java.io.File root = new java.io.File(#根目录);
		java.io.File packDir = new java.io.File(root, #最终包名);
		#是否避让 = false;
		if (packDir.exists()) {
			java.io.File archive = new java.io.File(root, #最终包名 + "_旧版_" + System.currentTimeMillis());
			#是否避让 = packDir.renameTo(archive);
		}
		packDir.mkdirs();
		return packDir.getAbsolutePath();
		@end
	结束 方法
	// ===== 单条 uri 流式复制到目标文件，回读目标非空才视为成功 =====
	方法 复制Uri到文件(uri串 : 文本, 目标路径 : 文本) : 逻辑型
		@code
		try {
			android.content.ContentResolver cr = getContentResolver();
			android.net.Uri uri = android.net.Uri.parse(#uri串);
			java.io.File out = new java.io.File(#目标路径);
			java.io.InputStream in = null;
			java.io.FileOutputStream o = null;
			try {
				in = cr.openInputStream(uri);
				o = new java.io.FileOutputStream(out);
				byte[] buf = new byte[4096];
				int n;
				while ((n = in.read(buf)) > 0) o.write(buf, 0, n);
				// 回读目标文件：流未截断且落盘非空才算复制成功
				return out.exists() && out.length() > 0;
			} catch (Throwable t) {
				#<日志工具.记录>("BANK导入窗口.t 异常：" + t.toString()); return false; }
			finally {
				try { if (o != null) o.close(); } catch (Throwable t2) {
					#<日志工具.记录>("BANK导入窗口.t 异常：" + t2.toString()); }
				try { if (in != null) in.close(); } catch (Throwable t2) {
					#<日志工具.记录>("BANK导入窗口.t 异常：" + t2.toString()); }
			}
		} catch (Throwable t) {
			#<日志工具.记录>("BANK导入窗口.t 异常：" + t.toString()); return false; }
		@end
	结束 方法
	// ===== 结绳层逐件把 uri 文件归入新包目录，边复制边刷新进度；写 info.txt =====
	方法 归包复制(根目录 : 文本, 最终包名 : 文本, 说明 : 文本)
		变量 包目录 : 文本 = 准备包目录(根目录, 最终包名)
		成功数 = 0
		失败数 = 0
		循环(i, 0, uri集合.长度)
			变量 目标 : 文本 = 包目录 + "/" + 名集合[i]
			如果 复制Uri到文件(uri集合[i], 目标) 则
				成功数 = 成功数 + 1
			否则
				失败数 = 失败数 + 1
			结束 如果
			变量 _V117 : 文本 = 语言工具.长文("正在归包 ", "正在歸包 ", "Grouping ") + (i + 1).到文本() + "/" + uri集合.长度.到文本()
			变量 进度副本 : 整数 = i + 1
			变量 文案副本 : 文本 = _V117
			流程处理.提交到主线程运行2()
				更新进度(进度副本, 文案副本)
			结束提交到主线程()
		结束 循环
		如果 成功数 > 0 则
			变量 信息内容 : 文本 = 最终包名 + "\n" + 说明
			文件操作.写出文本文件(包目录 + "/info.txt", 信息内容)
			// 回读 info.txt 是否落盘，缺失仅记日志不回滚（不影响包收录）
			如果 文件操作.文件是否存在(包目录 + "/info.txt") == 假 则
				日志工具.记录("BANK导入窗口：info.txt 未写入：" + 包目录)
			结束 如果
		否则
			文件操作.删除文件(包目录)
		结束 如果
	结束 方法
	// ===== 结果弹窗 =====
	方法 弹出结果(标题 : 文本, 消息 : 文本)
		日志工具.记录("结果：" + 标题)
		@code
		final android.app.Activity act = this;
		android.app.AlertDialog.Builder b = new android.app.AlertDialog.Builder(act);
		b.setTitle(#标题);
		b.setMessage(#消息);
		b.setPositiveButton(#<语言工具.长文>("知道了", "知道了", "OK"), null);
		#<弹窗辅助.暗色化>(b.show());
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
	// ===== 按钮圆角背景：主青蓝 / 次灰，圆角 12dp =====
	方法 挂圆角按钮()
		@code
		float r = #<像素操作.DP到PX>(12);
		android.view.View[] btns = { #按钮1.getView(), #按钮2.getView(), #按钮3.getView(), #按钮4.getView() };
		int[] colors = { -14013132, -14013132, -13058568, -14013132 };
		for (int i = 0; i < btns.length; i++) {
			if (btns[i] == null) continue;
			android.graphics.drawable.GradientDrawable gd = new android.graphics.drawable.GradientDrawable();
			gd.setShape(android.graphics.drawable.GradientDrawable.RECTANGLE);
			gd.setCornerRadius(r);
			gd.setColor(colors[i]);
			btns[i].setBackground(gd);
		}
		@end
	结束 方法
结束 类