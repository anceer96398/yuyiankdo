/*
	语音包替换器 v4.0 —— ZIP 批量导入窗口 · 深色暗夜 UI
	功能：
	- 多选已打包好的语音包 zip，累积到「导入列表」，可移除选中项，批量导入母目录。
	- 纯批量导入，不填包名/说明；各包以压缩包内原文件夹名解压，同名旧包改名留档避让。
	语音包格式（与主页面扫描规则一致）：
	- 母目录下一个叶子文件夹（内部不再含子文件夹）= 一个语音包，文件夹名即包名。
	- 包内：.bank 参与同名覆盖替换；.mp3 仅试听；.txt 为信息说明（info.txt）。
*/
@附加权限(安卓权限.文件权限_读取)
@附加权限(安卓权限.文件权限_写入)
@附加权限(安卓权限.管理外部文件权限)
类 ZIP导入窗口 : 窗口
	变量 默认母目录 : 文本 = "/storage/emulated/0/VoicePackReplacer/packs"
	变量 zip请求码 : 整数 = 1011
	变量 进行中 : 逻辑型 = 假
	// ===== 导入列表数据 =====
	变量 临时路径集合 : 文本集合
	变量 名集合 : 文本集合
	变量 失败明细 : 文本集合
	变量 已选索引 : 整数 = -1
	变量 加入数 : 整数 = 0
	变量 跳过数 : 整数 = 0
	// ===== @code 内暂存本次选中文件记录（每行：名称|||路径），回结绳层再回填集合 =====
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
			#<日志工具.记录>("ZIP导入窗口 异常：" + t.toString());
		}
		@end
	结束 方法

	事件 ZIP导入窗口 : 创建完毕()
		日志工具.记录("进入 ZIP 导入页")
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
		文本框1.内容 = 语言工具.长文("导入语音包 ZIP", "匯入語音包 ZIP", "Import voice pack ZIP")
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
		按钮1.内容 = 语言工具.长文("本地选取语音包 zip", "本機選取語音包 zip", "Pick voice pack zip locally")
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
		日志工具.记录("点击选择 ZIP")
		选择ZIP()
	结束 事件
	事件 按钮2:被单击()
		日志工具.记录("点击移除所选 ZIP")
		移除选中()
	结束 事件
	事件 按钮3:被单击()
		开始导入()
	结束 事件
	事件 按钮4:被单击()
		日志工具.记录("离开 ZIP 导入页")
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
			#<日志工具.记录>("ZIP导入窗口.t 异常：" + t.toString()); return false; }
		@end
	结束 方法
	// ===== 是否已授予「所有文件访问」权限（Android 11+；低版本视为已满足） =====
	方法 是否已授权所有文件() : 逻辑型
		@code
		try {
			if (android.os.Build.VERSION.SDK_INT < 30 || this.getApplicationInfo().targetSdkVersion < 30) return true;
			return android.os.Environment.isExternalStorageManager();
		} catch (Throwable t) {
			#<日志工具.记录>("ZIP导入窗口.t 异常：" + t.toString()); return false;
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
					#<日志工具.记录>("ZIP导入窗口.t 异常：" + t1.toString());
					try {
						act.startActivity(new android.content.Intent("android.settings.MANAGE_ALL_FILES_ACCESS_PERMISSION"));
					} catch (Throwable t2) {
						#<日志工具.记录>("ZIP导入窗口.t 异常：" + t2.toString()); }
				}
			}
		});
		b.setNegativeButton(#<语言工具.长文>("以后再说", "以後再說", "Later"), null);
		#<弹窗辅助.暗色化>(b.show());
		@end
	结束 方法
	// ===== 校验 ZIP 是否符合语音包格式（内存读条目，不解压） =====
	方法 校验ZIP(zip路径 : 文本) : 逻辑型
		@code
		try {
			java.util.zip.ZipFile zf = new java.util.zip.ZipFile(#zip路径);
			java.util.Enumeration e = zf.entries();
			int media = 0;
			boolean deepDir = false;
			while (e.hasMoreElements()) {
				java.util.zip.ZipEntry ze = (java.util.zip.ZipEntry) e.nextElement();
				String n = ze.getName();
				if (n == null) continue;
				// zip-slip 防护：拒绝含上级目录穿越段（..）的条目，防止解压写到母目录之外
				String[] segs = n.replaceAll("^/", "").split("/");
				for (String s : segs) { if (s.equals("..")) { zf.close(); return false; } }
				String low = n.toLowerCase();
				if (low.endsWith(".bank") || low.endsWith(".mp3")) media++;
				if (ze.isDirectory()) {
					String p = n.replaceAll("^/|/$", "");
					int depth = p.isEmpty() ? 0 : p.split("/").length;
					if (depth >= 2) deepDir = true;
				}
			}
			zf.close();
			return media >= 1 && !deepDir;
		} catch (Throwable t) {
			#<日志工具.记录>("ZIP导入窗口.t 异常：" + t.toString()); return false; }
		@end
	结束 方法
	// ===== 取 zip 顶层包文件夹名（第一段目录；条目直接散落文件时返回空） =====
	方法 取ZIP顶层名(zip路径 : 文本) : 文本
		@code
		try {
			java.util.zip.ZipFile zf = new java.util.zip.ZipFile(#zip路径);
			java.util.Enumeration e = zf.entries();
			while (e.hasMoreElements()) {
				java.util.zip.ZipEntry ze = (java.util.zip.ZipEntry) e.nextElement();
				String n = ze.getName();
				if (n == null) continue;
				n = n.replaceAll("^/", "");
				int slash = n.indexOf('/');
				if (slash > 0) {
					zf.close();
					return n.substring(0, slash);
				}
			}
			zf.close();
			return "";
		} catch (Throwable t) {
			#<日志工具.记录>("ZIP导入窗口.t 异常：" + t.toString()); return ""; }
		@end
	结束 方法
	// ===== 取当前时间戳（毫秒，用于重名避让留档目录名） =====
	方法 取时间戳() : 文本
		@code
		return String.valueOf(System.currentTimeMillis());
		@end
	结束 方法
	// ===== 回读目录：确认解压后包目录内至少落盘一个文件（防止解压成功但目录为空） =====
	方法 目录含文件(目录路径 : 文本) : 逻辑型
		@code
		try {
			java.io.File d = new java.io.File(#目录路径);
			if (!d.isDirectory()) return false;
			java.io.File[] fs = d.listFiles();
			return fs != null && fs.length > 0;
		} catch (Throwable t) {
			#<日志工具.记录>("ZIP导入窗口.t 异常：" + t.toString()); return false;
		}
		@end
	结束 方法
	// ===== 打开系统多选文件选择器 =====
	方法 选择ZIP()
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
		this.startActivityForResult(intent, #zip请求码);
		@end
	结束 方法
	// ===== 文件选择返回：复制到缓存临时文件，收集进导入列表（虚拟事件用 事件 语法落地） =====
	事件 ZIP导入窗口 : 获得返回数据(请求码 : 整数, 结果码 : 整数, 数据 : 启动信息)
		如果 请求码 == zip请求码 则
			如果 结果码 == -1 则
				加入所选ZIP(数据)
			否则
				进行中 = 假
				结束进度()
			结束 如果
		结束 如果
	结束 事件
	// ===== @code 流式复制所选 zip 到缓存目录；记录先拼到标量成员，回结绳层回填集合 =====
	方法 加入所选ZIP(数据 : 启动信息)
		流程处理.提交到新线程运行()
			容错处理()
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
			} catch (Throwable t) { android.util.Log.e("VoicePackZip", t.toString()); #<日志工具.记录>("VoicePackZip：" + t.toString()); } finally { if (c != null) c.close(); }
			if (name == null || name.isEmpty()) { skip++; continue; }
			if (!name.toLowerCase().endsWith(".zip")) { skip++; continue; }
			java.io.File tmp = new java.io.File(cache, "导入临时_" + System.currentTimeMillis() + "_" + added + ".zip");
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
				#<日志工具.记录>("ZIP导入窗口.t 异常：" + t.toString()); skip++; }
			finally {
				try { if (o != null) o.close(); } catch (Throwable t2) {
					#<日志工具.记录>("ZIP导入窗口.t 异常：" + t2.toString()); }
				try { if (in != null) in.close(); } catch (Throwable t2) {
					#<日志工具.记录>("ZIP导入窗口.t 异常：" + t2.toString()); }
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
							临时路径集合.添加成员(pt)
						结束 如果
					结束 如果
				结束 如果
			结束 循环
		结束 如果
		待加记录 = ""
		变量 提示 : 文本
		如果 加入数 > 0 则
			提示 = 语言工具.长文("已加入 ", "已加入 ", "Added ") + 加入数 + " 个 zip 到导入列表"
		否则
			提示 = 语言工具.长文("没有可加入的 zip 文件", "沒有可加入的 zip 檔案", "No zip files to add")
		结束 如果
		如果 跳过数 > 0 则
			提示 = 提示 + 语言工具.长文("（跳过 ", "（略過 ", "(skipped ") + 跳过数 + " 个）"
		结束 如果
		变量 提示副本 : 文本 = 提示
		流程处理.提交到主线程运行2()
			刷新列表()
			结束进度()
			置状态(提示副本)
			进行中 = 假
		结束提交到主线程()
			结束容错()
		结束提交到新线程()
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
	// ===== 刷新导入列表 =====
	方法 刷新列表()
		文本列表框1.清空()
		循环(i, 0, 名集合.长度)
			变量 原名 : 文本 = 名集合[i]
			变量 大小 : 文本 = 大小文本(临时路径集合[i])
			变量 展示名 : 文本 = (i + 1).到文本() + ". " + 文件类型角标(原名) + " " + 原名 + "　" + 大小
			如果 i == 已选索引 则
				展示名 = "▶ " + 展示名
			否则
				展示名 = "　　" + 展示名
			结束 如果
			文本列表框1.添加项目(展示名)
		结束 循环
		如果 名集合.长度 <= 0 则
			变量 _V105 : 文本 = 语言工具.长文("（列表为空，请先选取语音包 zip）", "（列表為空，請先選取語音包 zip）", "(List is empty; pick a voice pack zip first)")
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
		变量 移除路径 : 文本 = 临时路径集合[已选索引]
		文件操作.删除文件(移除路径)
		临时路径集合.删除成员(已选索引)
		名集合.删除成员(已选索引)
		如果 已选索引 >= 名集合.长度 则
			已选索引 = 名集合.长度 - 1
		结束 如果
		刷新列表()
		变量 _V107 : 文本 = 语言工具.长文("已移除选中的文件", "已移除選取的檔案", "Selected files removed")
		置状态(_V107)
	结束 方法
	// ===== 批量导入：逐个校验、避让、解压，最后清理临时文件 =====
	方法 开始导入()
		日志工具.记录("开始导入 ZIP，共 " + 名集合.长度 + " 个")
		如果 进行中 则
			返回
		结束 如果
		如果 名集合.长度 <= 0 则
			变量 _V108 : 文本 = 语言工具.长文("导入列表为空，请先选取语音包 zip", "匯入列表為空，請先選取語音包 zip", "Import list is empty; pick a voice pack zip first")
			置状态(_V108)
			变量 _V110 : 文本 = 语言工具.长文("导入列表为空，请先选取语音包 zip", "匯入列表為空，請先選取語音包 zip", "Import list is empty; pick a voice pack zip first")
			变量 _M2 : 文本 = 语言工具.长文("导入列表为空，请先选取语音包 zip", "匯入列表為空，請先選取語音包 zip", "Import list is empty; pick a voice pack zip first")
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
		进行中 = 真
		失败明细.清空()
		变量 _V114 : 文本 = 语言工具.长文("正在导入…", "正在匯入…", "Importing…")
		开始进度(名集合.长度, _V114)
		流程处理.提交到新线程运行()
			容错处理()
			变量 成功数 : 整数 = 0
			变量 失败数 : 整数 = 0
			循环(i, 0, 名集合.长度)
				变量 临时路径 : 文本 = 临时路径集合[i]
				变量 显示名 : 文本 = 名集合[i]
				如果 校验ZIP(临时路径) == 假 则
					失败数 = 失败数 + 1
					变量 _V115 : 文本 = 显示名 + 语言工具.长文("：非法文件，请确认 zip 的合法性", "：非法檔案，請確認 zip 的合法性", ": invalid file; check that the zip is valid")
					失败明细.添加成员(_V115)
				否则
					变量 顶层清单 : 文本 = 下载辅助.列顶层目录名(临时路径)
					变量 顶层目录表 : 文本集合
					循环(顶层清单.分割文本("\n") -> 队目录名)
						如果 队目录名.为空() == 假 则
							顶层目录表.添加成员(队目录名)
						结束 如果
					结束 循环
					如果 顶层目录表.长度 <= 0 则
						失败数 = 失败数 + 1
						变量 _V115B : 文本 = 显示名 + 语言工具.长文("：压缩包根层需带一个包文件夹，不要把文件直接散在根层", "：壓縮檔根層需帶一個包資料夾，不要把檔案直接散在根層", ": archive must keep files inside one top-level pack folder")
						失败明细.添加成员(_V115B)
					否则
						循环(顶层目录表 -> 队目录名)
							如果 队目录名.为空() == 假 则
								变量 旧路径 : 文本 = 根目录 + "/" + 队目录名
								如果 文件操作.是否为目录(旧路径) 则
									文件操作.重命名文件(旧路径, 根目录 + "/" + 队目录名 + "_旧版_" + 取时间戳())
								结束 如果
							结束 如果
						结束 循环
						变量 解压成功 : 逻辑型 = 下载辅助.解压ZIP(临时路径, 根目录)
						变量 落盘数 : 整数 = 0
						循环(顶层目录表 -> 队目录名)
							如果 队目录名.为空() == 假 则
								如果 下载辅助.目录为叶子(根目录 + "/" + 队目录名) 则
									落盘数 = 落盘数 + 1
								结束 如果
							结束 如果
						结束 循环
						如果 解压成功 且 落盘数 > 0 则
							成功数 = 成功数 + 1
						否则
							失败数 = 失败数 + 1
							变量 _V116B : 文本 = ""
							如果 解压成功 则
								_V116B = 显示名 + 语言工具.长文("：解压后包目录为空，请检查压缩包内容", "：解壓後包資料夾為空，請檢查壓縮包內容", ": pack folder is empty after extraction; check archive contents")
							否则
								_V116B = 显示名 + 语言工具.长文("：压缩包无法解压，可能已损坏", "：壓縮檔無法解壓，可能已損壞", ": archive cannot be unzipped; it may be corrupted")
							结束 如果
							失败明细.添加成员(_V116B)
						结束 如果
					结束 如果
				结束 如果
				变量 _V117 : 文本 = 语言工具.长文("正在导入 ", "正在匯入 ", "Importing ") + (i + 1).到文本() + "/" + 名集合.长度.到文本()
				变量 进度副本 : 整数 = i + 1
				变量 文案副本 : 文本 = _V117
				流程处理.提交到主线程运行2()
					更新进度(进度副本, 文案副本)
				结束提交到主线程()
			结束 循环
			循环(j, 0, 临时路径集合.长度)
				文件操作.删除文件(临时路径集合[j])
			结束 循环
			临时路径集合.清空()
			名集合.清空()
			已选索引 = -1
			进行中 = 假
			变量 汇总 : 文本 = 语言工具.长文("成功 ", "成功 ", "Success: ") + 成功数 + " 个，失败 " + 失败数 + " 个"
			如果 失败数 > 0 则
				变量 明细文本 : 文本 = ""
				循环(k, 0, 失败明细.长度)
					明细文本 = 明细文本 + "\n· " + 失败明细[k]
				结束 循环
				汇总 = 汇总 + "\n" + 明细文本
			结束 如果
			变量 状态文 : 文本 = ""
			如果 成功数 > 0 则
				状态文 = 语言工具.长文("导入完成，成功 ", "匯入完成，成功 ", "Import finished, succeeded: ") + 成功数 + " 个"
			否则
				状态文 = 语言工具.长文("导入失败", "匯入失敗", "Import failed")
			结束 如果
			变量 结果标题 : 文本 = ""
			如果 成功数 > 0 则
				结果标题 = 语言工具.长文("导入完成", "匯入完成", "Import finished")
			否则
				结果标题 = 语言工具.长文("导入失败", "匯入失敗", "Import failed")
			结束 如果
			变量 结果正文 : 文本 = 汇总
			如果 成功数 > 0 则
				结果正文 = 汇总 + 语言工具.长文("\n可回主页面扫描查看", "\n可回主頁面掃描檢視", "\nGo back to main and scan to view")
			结束 如果
			变量 状态文副本 : 文本 = 状态文
			变量 结果标题副本 : 文本 = 结果标题
			变量 结果正文副本 : 文本 = 结果正文
			流程处理.提交到主线程运行2()
				刷新列表()
				结束进度()
				置状态(状态文副本)
				弹出结果(结果标题副本, 结果正文副本)
			结束提交到主线程()
			结束容错()
		结束提交到新线程()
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