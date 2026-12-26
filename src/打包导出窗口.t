/*
	语音包替换器 v4.0 —— 打包语音包窗口 · 深色暗夜 UI
	功能（零散 bank/mp3 归包打包）：
	- 顶部列表显示已添加进包的 bank/mp3 试听文件，可多选累积、去重、删除选中。
	- 弹窗填包名称与说明；info.txt 只写两行内容，不带「标题:/说明:」前缀。
	- 「开始打包」把列表内全部文件归到同一个新包打成 ZIP；同名 ZIP 自动加时间戳避让。
	语音包格式（与主页面扫描规则一致）：
	- 包内：.bank 参与同名覆盖替换；.mp3 仅试听；.txt 为信息说明（info.txt）。
*/
@附加权限(安卓权限.文件权限_读取)
@附加权限(安卓权限.文件权限_写入)
@附加权限(安卓权限.管理外部文件权限)
类 打包导出窗口 : 窗口
	变量 零散请求码 : 整数 = 1003
	变量 进行中 : 逻辑型 = 假
	// ===== 待打包文件列表数据（两集合索引对齐） =====
	变量 路径集合 : 文本集合
	变量 名集合 : 文本集合
	变量 已选索引 : 整数 = -1
	变量 加入数 : 整数 = 0
	变量 跳过数 : 整数 = 0
	变量 成功数 : 整数 = 0
	变量 失败数 : 整数 = 0
	变量 失败明细 : 文本集合
	变量 临时目录 : 文本 = ""
	// ===== @code 内暂存本次选中文件记录（每行：名称|||路径），回结绳层再回填集合 =====
	变量 待加记录 : 文本 = ""
	// ===== 弹窗填写的包名 / 说明（留空由打包流程兜底） =====
	变量 填写包名 : 文本 = ""
	变量 填写说明 : 文本 = ""
	@布局配置([[根布局=真,宽度=-1,高度=-1]])
	变量 滚动布局1 : 滚动布局
	@布局配置([[父布局=滚动布局1,宽度=-1,高度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局1 : 线性布局
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 文本框1 : 文本框
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="12dp"]])
	变量 卡片B : 线性布局
	@布局配置([[父布局=卡片B,宽度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局B : 线性布局
	@布局配置([[父布局=线性布局B,宽度=-1,@外边距="8dp"]])
	变量 文本框2 : 文本框
	@布局配置([[父布局=线性布局B,宽度=-1,@外边距="8dp"]])
	变量 文本列表框1 : 文本列表框
	@布局配置([[父布局=线性布局B,宽度=-1,高度="10dp",@外边距="8dp"]])
	变量 进度条1 : 进度条
	@布局配置([[父布局=线性布局B,宽度=-1,@外边距="10dp"]])
	变量 按钮1 : 按钮
	@布局配置([[父布局=线性布局B,宽度=-1,@外边距="10dp"]])
	变量 按钮2 : 按钮
	@布局配置([[父布局=线性布局B,宽度=-1,@外边距="10dp"]])
	变量 按钮3 : 按钮
	@布局配置([[父布局=线性布局B,宽度=-1,@外边距="10dp"]])
	变量 按钮4 : 按钮
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 按钮5 : 按钮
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
			#<日志工具.记录>("打包导出窗口 异常：" + t.toString());
		}
		@end
	结束 方法

	事件 打包导出窗口 : 创建完毕()
		日志工具.记录("进入打包页")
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
		文本框1.内容 = 语言工具.长文("打包语音包", "打包語音包", "Build voice pack")
		文本框2.字体颜色 = -4603700
		文本框2.内容 = 语言工具.长文("已添加的文件", "已加入的檔案", "Added files")
		文本列表框1.高度DP = 220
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
		按钮1.内容 = 语言工具.长文("导入 bank/MP3 试听文件", "匯入 bank／MP3 試聽檔案", "Import bank/MP3 preview files")
		按钮2.背景颜色 = -14013132
		按钮2.字体颜色 = -1644050
		按钮2.对齐方式 = 对齐方式.居中
		按钮2.内边距DP = 11
		按钮2.内容 = 语言工具.长文("编写语音包名称", "編寫語音包名稱", "Edit pack name")
		按钮3.背景颜色 = -14013132
		按钮3.字体颜色 = -1644050
		按钮3.对齐方式 = 对齐方式.居中
		按钮3.内边距DP = 11
		按钮3.内容 = 语言工具.长文("删除选中的文件", "刪除選取的檔案", "Delete selected files")
		按钮4.背景颜色 = -13058568
		按钮4.字体颜色 = -16051688
		按钮4.粗体 = 真
		按钮4.对齐方式 = 对齐方式.居中
		按钮4.内边距DP = 11
		按钮4.内容 = 语言工具.长文("开始打包", "開始打包", "Start build")
		按钮5.背景颜色 = -14013132
		按钮5.字体颜色 = -1644050
		按钮5.对齐方式 = 对齐方式.居中
		按钮5.内边距DP = 11
		按钮5.内容 = 语言工具.长文("返回主页面", "返回主頁面", "Back to main")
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
		日志工具.记录("点击选择零散文件")
		选择零散文件()
	结束 事件
	事件 按钮2:被单击()
		日志工具.记录("点击编写包名")
		编写信息()
	结束 事件
	事件 按钮3:被单击()
		日志工具.记录("点击移除所选文件")
		移除选中()
	结束 事件
	事件 按钮4:被单击()
		开始打包()
	结束 事件
	事件 按钮5:被单击()
		日志工具.记录("离开打包页")
		关闭窗口()
	结束 事件
	事件 文本列表框1:项目被单击(被单击组件 : 可视化组件, 索引 : 整数)
		如果 索引 >= 0 且 索引 < 名集合.长度 则
			已选索引 = 索引
			刷新列表()
		结束 如果
	结束 事件
	// ===== 导出目录：母目录同级的 export 文件夹 =====
	方法 取导出目录() : 文本
		@code
		String mother = #<共享数据.取文本>("源目录", "").trim();
		if (mother.isEmpty()) mother = "/storage/emulated/0/VoicePackReplacer/packs";
		java.io.File m = new java.io.File(mother);
		java.io.File parent = m.getParentFile();
		String base = parent != null ? parent.getAbsolutePath() : "/storage/emulated/0/VoicePackReplacer";
		return base + "/export";
		@end
	结束 方法
	// ===== 目录是否存在且可写（建目录并写探针文件验证） =====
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
			#<日志工具.记录>("打包导出窗口.t 异常：" + t.toString()); return false; }
		@end
	结束 方法
	// ===== 字节转可读大小（整段 @code，规避长整数在结绳层不能直接比较的限制） =====
	方法 大小文本(路径 : 文本) : 文本
		@code
		long sz = new java.io.File(#路径).length();
		if (sz <= 0) return "-";
		if (sz < 1024) return sz + "B";
		if (sz < 1024L * 1024L) return String.format("%.1fKB", sz / 1024.0);
		if (sz < 1024L * 1024L * 1024L) return String.format("%.1fMB", sz / (1024.0 * 1024.0));
		return String.format("%.1fGB", sz / (1024.0 * 1024.0 * 1024.0));
		@end
	结束 方法
	// ===== 刷新待打包列表 =====
	方法 刷新列表()
		文本列表框1.清空()
		循环(i, 0, 名集合.长度)
			变量 原名 : 文本 = 名集合[i]
			变量 大小 : 文本 = 大小文本(路径集合[i])
			变量 展示名 : 文本 = (i + 1).到文本() + ". " + 文件类型角标(原名) + " " + 原名 + "　" + 大小
			如果 i == 已选索引 则
				展示名 = "▶ " + 展示名
			否则
				展示名 = "　　" + 展示名
			结束 如果
			文本列表框1.添加项目(展示名)
		结束 循环
		如果 名集合.长度 <= 0 则
			变量 _V101 : 文本 = 语言工具.长文("（列表为空，请先导入 bank/MP3 试听文件）", "（列表為空，請先匯入 bank／MP3 試聽檔案）", "(List is empty; import bank/MP3 files first)")
			文本列表框1.添加项目(_V101)
		结束 如果
		文本框2.内容 = 语言工具.长文("已添加的文件（", "已加入的檔案（", "Added files (") + 名集合.长度.到文本() + "）"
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
	// ===== 选择零散 bank/mp3 文件（多选） =====
	方法 选择零散文件()
		如果 进行中 则
			返回
		结束 如果
		变量 导出目录 : 文本 = 取导出目录()
		如果 目录可写(导出目录) == 假 则
			变量 _V102 : 文本 = 语言工具.长文("输出目录不可写：", "輸出目錄不可寫：", "Output folder not writable: ") + 导出目录
			置状态(_V102)
			变量 _T1 : 文本 = 语言工具.长文("打包失败", "打包失敗", "Build failed")
			变量 _M1 : 文本 = 语言工具.长文("输出目录不存在或不可写，请检查路径与存储权限：\n", "輸出目錄不存在或不可寫，請檢查路徑與儲存權限：\n", "Output folder missing or not writable; check the path and storage permission:\n") + 导出目录
			弹出结果(_T1, _M1)
			返回
		结束 如果
		变量 说明 : 文本 = 填写说明.删首尾空()
		如果 说明.为空() 则
			说明 = "这个语音包很神秘，创建他的人什么都没说……"
		结束 如果
		进行中 = 真
		变量 _V105 : 文本 = 语言工具.长文("正在读取文件…", "正在讀取檔案…", "Reading files…")
		开始进度(100, _V105)
		@code
		android.content.Intent intent = new android.content.Intent(android.content.Intent.ACTION_GET_CONTENT);
		intent.setType("*/*");
		intent.addCategory(android.content.Intent.CATEGORY_OPENABLE);
		intent.putExtra(android.content.Intent.EXTRA_ALLOW_MULTIPLE, true);
		this.startActivityForResult(intent, #零散请求码);
		@end
	结束 方法
	// ===== 文件选择返回（虚拟事件必须用 事件 语法落地，槽位才会注册） =====
	事件 打包导出窗口 : 获得返回数据(请求码 : 整数, 结果码 : 整数, 数据 : 启动信息)
		如果 请求码 == 零散请求码 则
			如果 结果码 == -1 则
				加入所选文件(数据)
			否则
				进行中 = 假
				结束进度()
			结束 如果
		结束 如果
	结束 事件
	// ===== @code 流式复制所选 bank/mp3 到缓存临时文件；记录先拼到标量成员，回结绳层回填集合 =====
	方法 加入所选文件(数据 : 启动信息)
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
		java.io.File cache = getCacheDir();
		for (android.net.Uri uri : uris) {
			String name = null;
			android.database.Cursor c = null;
			try {
				c = cr.query(uri, new String[]{android.provider.OpenableColumns.DISPLAY_NAME}, null, null, null);
				if (c != null && c.moveToFirst()) {
					int idx = c.getColumnIndex(android.provider.OpenableColumns.DISPLAY_NAME);
					if (idx >= 0) name = c.getString(idx);
				}
			} catch (Throwable t) { android.util.Log.e("VoicePackPack", t.toString()); #<日志工具.记录>("VoicePackPack：" + t.toString()); } finally { if (c != null) c.close(); }
			if (name == null || name.isEmpty()) { skip++; continue; }
			String low = name.toLowerCase();
			if (!low.endsWith(".bank") && !low.endsWith(".mp3")) { skip++; continue; }
			java.io.File tmp = new java.io.File(cache, "打包临时_" + System.currentTimeMillis() + "_" + added + ".bin");
			java.io.InputStream in = null;
			java.io.FileOutputStream o = null;
			try {
				in = cr.openInputStream(uri);
				o = new java.io.FileOutputStream(tmp);
				byte[] buf = new byte[4096];
				int n;
				while ((n = in.read(buf)) > 0) o.write(buf, 0, n);
				#待加记录 = (#待加记录 == null ? "" : #待加记录) + name + "|||" + tmp.getAbsolutePath() + "\n";
				added++;
			} catch (Throwable t) {
				#<日志工具.记录>("打包导出窗口.t 异常：" + t.toString()); skip++; }
			finally {
				try { if (o != null) o.close(); } catch (Throwable t2) {
					#<日志工具.记录>("打包导出窗口.t 异常：" + t2.toString()); }
				try { if (in != null) in.close(); } catch (Throwable t2) {
					#<日志工具.记录>("打包导出窗口.t 异常：" + t2.toString()); }
			}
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
					变量 分隔 : 整数 = 项.寻找文本("|||", 0)
					如果 分隔 > 0 则
						变量 nm : 文本 = 项.取文本左边(分隔).删首尾空()
						变量 pt : 文本 = 项.取文本右边(分隔 + 3).删首尾空()
						如果 名集合.是否存在(nm) == 假 则
							名集合.添加成员(nm)
							路径集合.添加成员(pt)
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
			提示 = 语言工具.长文("已加入 ", "已加入 ", "Added ") + 加入数 + " 个文件到待打包列表"
		否则
			提示 = 语言工具.长文("没有可加入的 bank/mp3 文件", "沒有可加入的 bank／mp3 檔案", "No bank/mp3 files to add")
		结束 如果
		如果 跳过数 > 0 则
			提示 = 提示 + 语言工具.长文("（跳过 ", "（略過 ", "(skipped ") + 跳过数 + " 个）"
		结束 如果
		置状态(提示)
	结束 方法
	// ===== 删除列表中选中的文件（同时清掉缓存临时文件） =====
	方法 移除选中()
		如果 进行中 则
			返回
		结束 如果
		如果 已选索引 < 0 或 已选索引 >= 名集合.长度 则
			变量 _V106 : 文本 = 语言工具.长文("请先在列表选择要删除的文件", "請先在列表選擇要刪除的檔案", "Select files in the list before deleting")
			置状态(_V106)
			返回
		结束 如果
		文件操作.删除文件(路径集合[已选索引])
		路径集合.删除成员(已选索引)
		名集合.删除成员(已选索引)
		如果 已选索引 >= 名集合.长度 则
			已选索引 = 名集合.长度 - 1
		结束 如果
		刷新列表()
		变量 _V107 : 文本 = 语言工具.长文("已删除选中的文件", "已刪除選取的檔案", "Selected files deleted")
		置状态(_V107)
	结束 方法
	// ===== 弹窗填写包名称与说明（info.txt 内不再加键前缀） =====
	方法 编写信息()
		如果 进行中 则
		返回
		结束 如果
		@code
		final android.app.Activity act = this;
		float density = act.getResources().getDisplayMetrics().density;
		int pad = (int)(16 * density);
		android.widget.LinearLayout layout = new android.widget.LinearLayout(act);
		layout.setOrientation(android.widget.LinearLayout.VERTICAL);
		layout.setPadding(pad, pad, pad, pad);
		final android.widget.EditText etName = new android.widget.EditText(act);
		etName.setHint(#<语言工具.长文>("包名称（留空取首个文件名）", "包名稱（留空取首個檔案名）", "Pack name (empty = first file name)"));
		etName.setText(#填写包名 == null ? "" : #填写包名);
		etName.setSingleLine(true);
		final android.widget.EditText etDesc = new android.widget.EditText(act);
		etDesc.setHint(#<语言工具.长文>("说明（留空用默认文案）", "說明（留空用預設文案）", "Notes (empty = default text)"));
		etDesc.setText(#填写说明 == null ? "" : #填写说明);
		etDesc.setMinLines(2);
		layout.addView(etName);
		layout.addView(etDesc);
		android.app.AlertDialog.Builder b = new android.app.AlertDialog.Builder(act);
		b.setTitle(#<语言工具.长文>("编写语音包名称", "編寫語音包名稱", "Edit pack name"));
		b.setView(layout);
		b.setPositiveButton(#<语言工具.长文>("保存", "儲存", "Save"), new android.content.DialogInterface.OnClickListener() {
			public void onClick(android.content.DialogInterface d, int w) {
				#填写包名 = etName.getText().toString().trim();
				#填写说明 = etDesc.getText().toString().trim();
			}
		});
		b.setNegativeButton(#<语言工具.长文>("取消", "取消", "Cancel"), null);
		#<弹窗辅助.暗色化>(b.show());
		@end
		变量 _V108 : 文本 = 语言工具.长文("语音包信息已保存", "語音包資訊已儲存", "Pack info saved")
		置状态(_V108)
	结束 方法

	// ===== 开始打包：列表文件归到同一个新包打成 ZIP =====
	方法 开始打包()
		日志工具.记录("开始打包")
		如果 进行中 则
			返回
		结束 如果
		如果 名集合.长度 <= 0 则
			变量 _V109 : 文本 = 语言工具.长文("待打包列表为空，请先导入 bank/MP3 试听文件", "待打包列表為空，請先匯入 bank／MP3 試聽檔案", "Build list is empty; import bank/MP3 files first")
			置状态(_V109)
			变量 _V111 : 文本 = 语言工具.长文("待打包列表为空，请先导入 bank/MP3 试听文件", "待打包列表為空，請先匯入 bank／MP3 試聽檔案", "Build list is empty; import bank/MP3 files first")
			变量 _M2 : 文本 = 语言工具.长文("待打包列表为空，请先导入 bank/MP3 试听文件", "待打包列表為空，請先匯入 bank／MP3 試聽檔案", "Build list is empty; import bank/MP3 files first")
			弹出结果(_V111, _M2)
			返回
		结束 如果
		变量 导出目录 : 文本 = 取导出目录()
		如果 目录可写(导出目录) == 假 则
			变量 _V112 : 文本 = 语言工具.长文("输出目录不可写：", "輸出目錄不可寫：", "Output folder not writable: ") + 导出目录
			置状态(_V112)
			变量 _T3 : 文本 = 语言工具.长文("打包失败", "打包失敗", "Build failed")
			变量 _M3 : 文本 = 语言工具.长文("输出目录不存在或不可写，请检查路径与存储权限：\n", "輸出目錄不存在或不可寫，請檢查路徑與儲存權限：\n", "Output folder missing or not writable; check the path and storage permission:\n") + 导出目录
			弹出结果(_T3, _M3)
			返回
		结束 如果
		// 定包名：弹窗填写优先，留空取首个文件名主名
		变量 最终包名 : 文本 = 填写包名.删首尾空()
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
			最终包名 = 语言工具.长文("语音包", "語音包", "VoicePack")
		结束 如果
		变量 说明 : 文本 = 填写说明.删首尾空()
		如果 说明.为空() 则
			说明 = "这个语音包很神秘，创建他的人什么都没说……"
		结束 如果
		进行中 = 真
		成功数 = 0
		失败数 = 0
		失败明细.清空()
		变量 _V115 : 文本 = 语言工具.长文("正在打包…", "正在打包…", "Building…")
		开始进度(名集合.长度, _V115)
		变量 成功数局部 : 整数 = 归包复制到临时(导出目录)
		如果 成功数局部 <= 0 则
			如果 临时目录.为空() == 假 则
				文件操作.删除文件(临时目录)
			结束 如果
			进行中 = 假
			结束进度()
			失败数 = 失败数 + 1
			失败明细.添加成员(语言工具.长文("未取到可用的 bank/mp3 文件", "未取到可用的 bank／mp3 檔案", "No usable bank/mp3 files"))
			变量 _V116 : 文本 = 语言工具.长文("打包失败", "打包失敗", "Build failed")
			置状态(_V116)
			变量 _M4 : 文本 = 语言工具.长文("未取到可用的 bank/mp3 文件，请重试", "未取到可用的 bank／mp3 檔案，請重試", "No usable bank/mp3 files; please retry")
			弹出结果(_V116, _M4)
			返回
		结束 如果
		写信息文件(临时目录, 最终包名, 说明)
		变量 zip路径 : 文本 = 取不冲突zip路径(导出目录, 最终包名)
		变量 _Q9 : 文本 = 语言工具.长文("正在压缩打包…", "正在壓縮打包…", "Compressing…")
		更新进度(名集合.长度, _Q9)
		变量 成功 : 逻辑型 = 打包目录(临时目录, 最终包名, zip路径)
		文件操作.删除文件(临时目录)
		// 清理缓存临时文件
		循环(i, 0, 路径集合.长度)
			文件操作.删除文件(路径集合[i])
		结束 循环
		如果 成功 则
			成功数 = 成功数 + 成功数局部
		否则
			失败数 = 失败数 + 1
			失败明细.添加成员(语言工具.长文("打包 ZIP 失败", "打包 ZIP 失敗", "Packing the ZIP failed"))
		结束 如果
		路径集合.清空()
		名集合.清空()
		填写包名 = ""
		填写说明 = ""
		已选索引 = -1
		刷新列表()
		进行中 = 假
		结束进度()
		变量 汇总 : 文本 = 语言工具.长文("成功 ", "成功 ", "Success: ") + 成功数 + " 个文件"
		如果 失败数 > 0 则
			变量 明细文本 : 文本 = ""
			循环(m, 0, 失败明细.长度)
				明细文本 = 明细文本 + "\n· " + 失败明细[m]
			结束 循环
			汇总 = 汇总 + "\n" + 明细文本
		结束 如果
		如果 成功 则
			变量 _V119 : 文本 = 语言工具.长文("打包完成：", "打包完成：", "Build finished: ") + 最终包名
			置状态(_V119)
			变量 _V121 : 文本 = 语言工具.长文("已打包 ", "已打包 ", "Packed ") + 成功数局部 + " 个文件：\n" + zip路径
			变量 _T5 : 文本 = 语言工具.长文("打包成功", "打包成功", "Build succeeded")
			弹出结果(_T5, _V121)
		否则
			变量 _V122 : 文本 = 语言工具.长文("打包失败", "打包失敗", "Build failed")
			置状态(_V122)
			变量 _T6 : 文本 = 语言工具.长文("打包失败", "打包失敗", "Build failed")
			弹出结果(_T6, 汇总)
		结束 如果
	结束 方法
	// ===== 在导出目录下创建归包临时目录，返回其绝对路径 =====
	方法 准备临时目录(导出目录 : 文本) : 文本
		@code
		java.io.File outDir = new java.io.File(#导出目录, ".临时_" + System.currentTimeMillis());
		outDir.mkdirs();
		return outDir.getAbsolutePath();
		@end
	结束 方法
	// ===== 结绳层逐件把缓存文件复制到归包临时目录，边复制边刷新进度；返成功个数 =====
	方法 归包复制到临时(导出目录 : 文本) : 整数
		临时目录 = 准备临时目录(导出目录)
		变量 ok : 整数 = 0
		循环(i, 0, 路径集合.长度)
			变量 目标 : 文本 = 临时目录 + "/" + 名集合[i]
			如果 文件操作.复制文件(路径集合[i], 目标) 则
				ok = ok + 1
			结束 如果
			变量 _V123 : 文本 = 语言工具.长文("正在复制 ", "正在複製 ", "Copying ") + (i + 1).到文本() + "/" + 路径集合.长度.到文本()
			更新进度(i + 1, _V123)
		结束 循环
		返回 ok
	结束 方法
	// ===== 写入包内 info.txt：只写内容本身，不加「标题:/说明:」前缀 =====
	方法 写信息文件(目录路径 : 文本, 当前包名 : 文本, 说明 : 文本)
		变量 内容 : 文本 = 当前包名 + "\n" + 说明
		文件操作.写出文本文件(目录路径 + "/info.txt", 内容)
	结束 方法
	// ===== 取不冲突的 ZIP 输出路径：同名已存在则加时间戳，避免静默覆盖旧包 =====
	方法 取不冲突zip路径(目录 : 文本, 名称 : 文本) : 文本
		@code
		java.io.File dir = new java.io.File(#目录);
		java.io.File f = new java.io.File(dir, #名称 + ".zip");
		if (f.exists()) f = new java.io.File(dir, #名称 + "_" + System.currentTimeMillis() + ".zip");
		return f.getAbsolutePath();
		@end
	结束 方法
	// ===== 递归打包目录，zip 条目名带顶层包文件夹前缀 =====
	方法 打包目录(源目录 : 文本, 顶层名 : 文本, 输出zip : 文本) : 逻辑型
		@code
		try {
			java.io.File src = new java.io.File(#源目录);
			java.io.File out = new java.io.File(#输出zip);
			out.getParentFile().mkdirs();
			java.util.zip.ZipOutputStream zos = new java.util.zip.ZipOutputStream(new java.io.FileOutputStream(out));
			Packer.packDir(zos, src, #顶层名 + "/");
			zos.close();
			return true;
		} catch (Throwable t) {
			#<日志工具.记录>("打包导出窗口.t 异常：" + t.toString()); return false; }
		@end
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
	// ===== 状态提示（内容判重，避免高频重复归零闪烁） =====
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
	static class Packer {
		static void packDir(java.util.zip.ZipOutputStream zos, java.io.File dir, String prefix) throws java.io.IOException {
			java.io.File[] fs = dir.listFiles();
			if (fs == null) return;
			for (java.io.File f : fs) {
				if (f.isDirectory()) {
					zos.putNextEntry(new java.util.zip.ZipEntry(prefix + f.getName() + "/"));
					zos.closeEntry();
					packDir(zos, f, prefix + f.getName() + "/");
				} else {
					zos.putNextEntry(new java.util.zip.ZipEntry(prefix + f.getName()));
					java.io.FileInputStream in = new java.io.FileInputStream(f);
					byte[] buf = new byte[4096];
					int n;
					while ((n = in.read(buf)) > 0) zos.write(buf, 0, n);
					in.close();
					zos.closeEntry();
				}
			}
		}
	}
	@end
	// ===== 按钮圆角背景：主青蓝 / 次灰，圆角 12dp =====
	方法 挂圆角按钮()
		@code
		float r = #<像素操作.DP到PX>(12);
		android.view.View[] btns = { #按钮1.getView(), #按钮2.getView(), #按钮3.getView(), #按钮4.getView(), #按钮5.getView() };
		int[] colors = { -14013132, -14013132, -14013132, -13058568, -14013132 };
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