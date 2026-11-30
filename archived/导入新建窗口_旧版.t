/*
	语音包替换器 v4.0 —— 导入语音包窗口 · 深色暗夜 UI
	功能：
	- 多选 bank/mp3 文件导入母目录：归入同一新包（名称可填，留空取首个文件名），
	  同名旧包自动改名留档；自动写入 info.txt。
	- 导入本地 ZIP：系统文件选择器选取 zip，校验格式后解压到存放目录，同名旧包留档。
	- 各操作完成后弹窗显示成功 / 失败与路径。

	语音包格式（与主页面扫描规则一致）：
	- 母目录下一个叶子文件夹（内部不再含子文件夹）= 一个语音包，文件夹名即包名。
	- 包内：.bank 参与同名覆盖替换；.mp3 仅试听；.txt 为信息说明（info.txt）。
*/

@附加权限(安卓权限.文件权限_读取)
@附加权限(安卓权限.文件权限_写入)
@附加权限(安卓权限.管理外部文件权限)
类 导入新建窗口 : 窗口

	变量 默认母目录 : 文本 = "/storage/emulated/0/语音包替换器/语音包"
	变量 导入请求码 : 整数 = 1001
	变量 文件请求码 : 整数 = 1002
	变量 进行中 : 逻辑型 = 假

	@布局配置([[根布局=真,宽度=-1,高度=-1]])
	变量 滚动布局1 : 滚动布局
	@布局配置([[父布局=滚动布局1,宽度=-1,高度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局1 : 线性布局
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 文本框1 : 文本框

	// ===== 新建 / 导入卡片 =====
	@布局配置([[父布局=线性布局1,宽度=-1,圆角=14,卡片阴影=2,@外边距="12dp"]])
	变量 卡片A : 卡片布局
	@布局配置([[父布局=卡片A,宽度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局A : 线性布局
	@布局配置([[父布局=线性布局A,宽度=-1,@外边距="8dp"]])
	变量 文本框A : 文本框
	@布局配置([[父布局=线性布局A,宽度=-1,@外边距="8dp"]])
	变量 编辑框0 : 编辑框
	@布局配置([[父布局=线性布局A,宽度=-1,@外边距="8dp"]])
	变量 编辑框1 : 编辑框
	@布局配置([[父布局=线性布局A,宽度=-1,@外边距="8dp"]])
	变量 编辑框2 : 编辑框
	@布局配置([[父布局=线性布局A,宽度=-1,@外边距="10dp"]])
	变量 按钮2 : 按钮
	@布局配置([[父布局=线性布局A,宽度=-1,@外边距="10dp"]])
	变量 按钮3 : 按钮

	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 按钮4 : 按钮
	@布局配置([[父布局=线性布局1,宽度=-1]])
	变量 文本框3 : 文本框

	事件 导入新建窗口 : 创建完毕()
		申请所有权限()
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
		文本框1.内容 = "新建 / 导入语音包"

		卡片A.卡片背景颜色 = -14802906
		卡片A.圆角 = 14
		文本框A.粗体 = 真
		文本框A.字体大小 = 16
		文本框A.字体颜色 = -854793
		文本框A.下内边距 = "8dp"
		文本框A.内容 = "① 导入 bank / mp3 文件 / 本地 ZIP"
		编辑框0.背景颜色 = -15263457
		编辑框0.字体颜色 = -854793
		编辑框0.提示文本颜色 = -9735552
		编辑框0.内边距 = "11dp"
		编辑框0.单行输入 = 真
		编辑框0.内容 = 取生效母目录()
		编辑框0.提示文本 = "存放目录（可自定义，留空用默认母目录）"
		编辑框1.背景颜色 = -15263457
		编辑框1.字体颜色 = -854793
		编辑框1.提示文本颜色 = -9735552
		编辑框1.内边距 = "11dp"
		编辑框1.单行输入 = 真
		编辑框1.提示文本 = "包名称（仅 bank/mp3 归包导入填写；ZIP 导入用包内原名，留空取首个文件名）"
		编辑框2.背景颜色 = -15263457
		编辑框2.字体颜色 = -854793
		编辑框2.提示文本颜色 = -9735552
		编辑框2.内边距 = "11dp"
		编辑框2.提示文本 = "TXT 信息说明（仅 bank/mp3 归包导入使用，可留空）"
		按钮2.背景颜色 = -14013132
		按钮2.字体颜色 = -1644050
		按钮2.对齐方式 = 对齐方式.居中
		按钮2.内边距 = "11dp"
		按钮2.内容 = "选择本地 ZIP 导入"
		按钮3.背景颜色 = -14013132
		按钮3.字体颜色 = -1644050
		按钮3.对齐方式 = 对齐方式.居中
		按钮3.内边距 = "11dp"
		按钮3.内容 = "选择 bank / mp3 文件导入母目录"

		按钮4.背景颜色 = -14013132
		按钮4.字体颜色 = -1644050
		按钮4.对齐方式 = 对齐方式.居中
		按钮4.内边距 = "11dp"
		按钮4.内容 = "返回主页面"

		文本框3.字体颜色 = -4603700
		文本框3.对齐方式 = 对齐方式.居中
		文本框3.内容 = "就绪"

		订阅事件()

		// 入场动画：淡入
		变量 淡入 : 透明动画 = 透明动画.新建(0.0, 1.0)
		淡入.播放时间 = 300
		淡入.保持最终状态 = 真
		线性布局1.播放动画(淡入)
	结束 事件

	事件 按钮2:被单击()
		选择导入ZIP()
	结束 事件

	事件 按钮3:被单击()
		选择导入文件()
	结束 事件

	事件 按钮4:被单击()
		关闭窗口()
	结束 事件

	// ===== 解析生效母目录：设置页留空时回退默认母目录 =====
	方法 取生效母目录() : 文本
		变量 已填 : 文本 = 共享数据.取文本("源目录", "").删首尾空()
		如果 已填.为空() 则
			返回 默认母目录
		结束 如果
		返回 已填
	结束 方法

	// ===== 自定义存放目录：编辑框留空回退默认母目录 =====
	方法 取自定义目录() : 文本
		变量 已填 : 文本 = 编辑框0.内容.删首尾空()
		如果 已填.为空() 则
			返回 取生效母目录()
		结束 如果
		返回 已填
	结束 方法

	// ===== 目录是否存在且可写（建目录并写一个探针文件验证） =====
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
		} catch (Throwable t) { return false; }
		@end
	结束 方法

	// ===== 名称合法性：非空且不含路径非法字符 =====
	方法 名称合法(名称 : 文本) : 逻辑型
		@code
		String s = #名称;
		if (s == null || s.trim().isEmpty()) return false;
		if (s.matches(".*[/\\\\:*?\"<>|].*")) return false;
		return true;
		@end
	结束 方法

	// ===== 写入包内 info.txt =====
	方法 写信息文件(目录路径 : 文本, 当前包名 : 文本, 说明 : 文本)
		变量 内容 : 文本 = "标题: " + 当前包名 + "\n说明: " + 说明
		文件操作.写出文本文件(目录路径 + "/info.txt", 内容)
	结束 方法

	// ===== 选择本地 ZIP =====
	方法 选择导入ZIP()
		变量 根目录 : 文本 = 取自定义目录()
		如果 目录可写(根目录) == 假 则
			置状态("存放目录不可写：" + 根目录)
			弹出结果("无法导入", "存放目录不存在或不可写，请检查路径与存储权限：\n" + 根目录)
			返回
		结束 如果
		选择文件(导入请求码)
	结束 方法

	// ===== 选择 bank / mp3 文件导入母目录（多选，归入同一新包） =====
	方法 选择导入文件()
		如果 进行中 则
			返回
		结束 如果
		变量 根目录 : 文本 = 取自定义目录()
		如果 目录可写(根目录) == 假 则
			置状态("存放目录不可写：" + 根目录)
			弹出结果("无法导入", "存放目录不存在或不可写，请检查路径与存储权限：\n" + 根目录)
			返回
		结束 如果
		进行中 = 真
		@code
		android.content.Intent intent = new android.content.Intent(android.content.Intent.ACTION_GET_CONTENT);
		intent.setType("*/*");
		intent.addCategory(android.content.Intent.CATEGORY_OPENABLE);
		intent.putExtra(android.content.Intent.EXTRA_ALLOW_MULTIPLE, true);
		this.startActivityForResult(intent, #文件请求码);
		@end
	结束 方法

	// ===== 文件选择返回结果 =====
	方法 获得返回数据(请求码 : 整数, 结果码 : 整数, 数据 : 启动信息)
		如果 请求码 == 导入请求码 则
			如果 结果码 == -1 则
				变量 路径 : 文本 = 解析文件地址(数据)
				如果 路径.为空() 则
					置状态("未取到所选文件")
					弹出结果("导入失败", "未取到所选文件，请重试")
				否则
					导入ZIP(路径)
				结束 如果
			结束 如果
		结束 如果
		如果 请求码 == 文件请求码 则
			如果 结果码 == -1 则
				变量 根目录 : 文本 = 取自定义目录()
				变量 预设名 : 文本 = 编辑框1.内容.删首尾空()
				变量 说明 : 文本 = 编辑框2.内容.删首尾空()
				复制所选文件(数据, 根目录, 预设名, 说明)
			否则
				进行中 = 假
			结束 如果
		结束 如果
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
		} catch (Throwable t) { return false; }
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
		} catch (Throwable t) { return ""; }
		@end
	结束 方法

	// ===== 取当前时间戳（毫秒，用于重名避让留档目录名） =====
	方法 取时间戳() : 文本
		@code
		return String.valueOf(System.currentTimeMillis());
		@end
	结束 方法

	// ===== 导入本地 ZIP：校验通过后解压到存放目录 =====
	方法 导入ZIP(zip路径 : 文本)
		如果 进行中 则
			返回
		结束 如果
		变量 后缀 : 文本 = 文件操作.取文件后缀名(zip路径).到小写()
		变量 根目录 : 文本 = 取自定义目录()
		如果 后缀 != "zip" 则
			置状态("非法文件，请确认 zip 的合法性")
			弹出结果("导入失败", "非法文件，请确认 zip 的合法性")
			返回
		结束 如果
		如果 校验ZIP(zip路径) == 假 则
			置状态("非法文件，请确认 zip 的合法性")
			弹出结果("导入失败", "非法文件，请确认 zip 的合法性")
			返回
		结束 如果
		如果 目录可写(根目录) == 假 则
			置状态("存放目录不可写：" + 根目录)
			弹出结果("导入失败", "存放目录不存在或不可写，请检查路径与存储权限：\n" + 根目录)
			返回
		结束 如果
		// 重名避让：已有同名包时旧包改名留档，避免被新包解压合并覆盖
		变量 顶层名 : 文本 = 取ZIP顶层名(zip路径)
		如果 顶层名.为空() == 假 则
			变量 冲突目录 : 文本 = 根目录 + "/" + 顶层名
			如果 文件操作.是否为目录(冲突目录) 则
				文件操作.重命名文件(冲突目录, 根目录 + "/" + 顶层名 + "_旧版_" + 取时间戳())
			结束 如果
		结束 如果
		进行中 = 真
		变量 解压成功 : 逻辑型 = 压缩操作.ZIP解压(zip路径, 根目录)
		进行中 = 假
		如果 解压成功 则
			置状态("导入成功，已解压到存放目录")
			弹出结果("导入成功", "压缩包已解压到：\n" + 根目录 + "\n可回主页面扫描查看")
		否则
			置状态("压缩包无法解压，可能已损坏或格式不符")
			弹出结果("导入失败", "压缩包无法解压，可能已损坏或格式不符")
		结束 如果
	结束 方法

	// ===== 多选 bank/mp3 归入同一新包（@code 流式复制、写 info 后弹窗汇总） =====
	方法 复制所选文件(数据 : 启动信息, 根目录 : 文本, 预设包名 : 文本, 说明 : 文本)
		@code
		android.content.Intent data = #数据;
		if (data == null) { #进行中 = false; return; }
		String root = #根目录 == null ? "" : #根目录.trim();
		if (root.isEmpty()) root = #默认母目录;
		android.content.ContentResolver cr = getContentResolver();
		java.util.List<android.net.Uri> uris = new java.util.ArrayList<>();
		android.content.ClipData clip = data.getClipData();
		if (clip != null) {
			for (int i = 0; i < clip.getItemCount(); i++) uris.add(clip.getItemAt(i).getUri());
		} else if (data.getData() != null) {
			uris.add(data.getData());
		}
		java.util.List<android.net.Uri> validUris = new java.util.ArrayList<>();
		java.util.List<String> validNames = new java.util.ArrayList<>();
		int fail = 0, skip = 0;
		boolean archived = false;
		for (android.net.Uri uri : uris) {
			String name = null;
			android.database.Cursor c = null;
			try {
				c = cr.query(uri, new String[]{android.provider.OpenableColumns.DISPLAY_NAME}, null, null, null);
				if (c != null && c.moveToFirst()) {
					int idx = c.getColumnIndex(android.provider.OpenableColumns.DISPLAY_NAME);
					if (idx >= 0) name = c.getString(idx);
				}
			} catch (Throwable t) { } finally { if (c != null) c.close(); }
			if (name == null || name.isEmpty()) { fail++; continue; }
			String low = name.toLowerCase();
			if (!low.endsWith(".bank") && !low.endsWith(".mp3")) { skip++; continue; }
			validUris.add(uri);
			validNames.add(name);
		}
		if (validNames.isEmpty()) {
			#进行中 = false;
			android.app.AlertDialog.Builder e = new android.app.AlertDialog.Builder(this);
			e.setTitle("未取到可用文件");
			e.setMessage("所选文件中没有 .bank 或 .mp3，请重新选择。");
			e.setPositiveButton("知道了", null);
			e.show();
			return;
		}
		String packName = #预设包名 == null ? "" : #预设包名.trim();
		if (packName.isEmpty()) {
			String first = validNames.get(0);
			int dot = first.lastIndexOf('.');
			packName = dot > 0 ? first.substring(0, dot) : first;
		}
		packName = packName.replaceAll("[/\\\\:*?\"<>|]", "_").trim();
		if (packName.isEmpty()) packName = "语音包_" + System.currentTimeMillis();
		java.io.File packDir = new java.io.File(root, packName);
		if (packDir.exists()) {
			java.io.File archive = new java.io.File(root, packName + "_旧版_" + System.currentTimeMillis());
			archived = packDir.renameTo(archive);
		}
		packDir.mkdirs();
		int ok = 0;
		for (int i = 0; i < validUris.size(); i++) {
			java.io.File out = new java.io.File(packDir, validNames.get(i));
			java.io.InputStream in = null;
			java.io.FileOutputStream o = null;
			try {
				in = cr.openInputStream(validUris.get(i));
				o = new java.io.FileOutputStream(out);
				byte[] buf = new byte[4096];
				int n;
				while ((n = in.read(buf)) > 0) o.write(buf, 0, n);
				ok++;
			} catch (Throwable t) { fail++; }
			finally {
				try { if (o != null) o.close(); } catch (Throwable t2) { }
				try { if (in != null) in.close(); } catch (Throwable t2) { }
			}
		}
		if (ok > 0) {
			String desc = #说明 == null ? "" : #说明.trim();
			if (desc.isEmpty()) desc = "这个语音包很神秘，创建他的人什么都没说……";
			try {
				java.io.File info = new java.io.File(packDir, "info.txt");
				java.io.FileOutputStream io = new java.io.FileOutputStream(info);
				io.write(("标题: " + packName + "\n说明: " + desc).getBytes("UTF-8"));
				io.close();
			} catch (Throwable t) { }
		}
		#进行中 = false;
		if (ok == 0 && packDir.exists()) {
			java.io.File[] left = packDir.listFiles();
			if (left == null || left.length == 0) packDir.delete();
		}
		android.app.AlertDialog.Builder b = new android.app.AlertDialog.Builder(this);
		b.setTitle(ok > 0 ? "导入成功" : "导入失败");
		String msg = "成功 " + ok + " 个，失败 " + fail + " 个";
		if (skip > 0) msg += "，跳过非 bank/mp3 " + skip + " 个";
		if (archived) msg += "\n原同名包已改名留档，未被覆盖";
		msg += "\n包：" + packName + "\n目录：" + packDir.getAbsolutePath();
		b.setMessage(msg);
		b.setPositiveButton("知道了", null);
		b.show();
		@end
	编辑框1.内容 = ""
	编辑框2.内容 = ""
	结束 方法

	// ===== 结果弹窗 =====
	方法 弹出结果(标题 : 文本, 消息 : 文本)
		@code
		final android.app.Activity act = this;
		android.app.AlertDialog.Builder b = new android.app.AlertDialog.Builder(act);
		b.setTitle(#标题);
		b.setMessage(#消息);
		b.setPositiveButton("知道了", null);
		b.show();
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

结束 类
