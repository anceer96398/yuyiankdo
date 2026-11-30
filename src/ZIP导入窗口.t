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

	变量 默认母目录 : 文本 = "/storage/emulated/0/语音包替换器/语音包"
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

	@布局配置([[父布局=线性布局1,宽度=-1,圆角=14,卡片阴影=2,@外边距="12dp"]])
	变量 卡片A : 卡片布局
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

	事件 ZIP导入窗口 : 创建完毕()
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
		文本框1.下内边距 = "10dp"
		文本框1.内容 = "导入语音包 ZIP"

		卡片A.卡片背景颜色 = -14802906
		卡片A.圆角 = 14
		文本框2.字体颜色 = -4603700
		文本框2.内容 = "导入列表"
		文本列表框1.高度 = "200dp"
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
		按钮1.内边距 = "11dp"
		按钮1.内容 = "本地选取语音包 zip"

		按钮2.背景颜色 = -14013132
		按钮2.字体颜色 = -1644050
		按钮2.对齐方式 = 对齐方式.居中
		按钮2.内边距 = "11dp"
		按钮2.内容 = "移除选中的文件"

		按钮3.背景颜色 = -13058568
		按钮3.字体颜色 = -16051688
		按钮3.粗体 = 真
		按钮3.对齐方式 = 对齐方式.居中
		按钮3.内边距 = "11dp"
		按钮3.内容 = "开始导入"

		按钮4.背景颜色 = -14013132
		按钮4.字体颜色 = -1644050
		按钮4.对齐方式 = 对齐方式.居中
		按钮4.内边距 = "11dp"
		按钮4.内容 = "返回主页面"

		文本框3.字体颜色 = -4603700
		文本框3.对齐方式 = 对齐方式.居中
		文本框3.内容 = "就绪"

		订阅事件()
		刷新列表()

		// 入场动画：淡入
		变量 淡入 : 透明动画 = 透明动画.新建(0.0, 1.0)
		淡入.播放时间 = 300
		淡入.保持最终状态 = 真
		线性布局1.播放动画(淡入)
	结束 事件

	事件 按钮1:被单击()
		选择ZIP()
	结束 事件

	事件 按钮2:被单击()
		移除选中()
	结束 事件

	事件 按钮3:被单击()
		开始导入()
	结束 事件

	事件 按钮4:被单击()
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
		} catch (Throwable t) { return false; }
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

	// ===== 打开系统多选文件选择器 =====
	方法 选择ZIP()
		如果 进行中 则
			返回
		结束 如果
		变量 根目录 : 文本 = 取生效母目录()
		如果 目录可写(根目录) == 假 则
			置状态("存放目录不可写：" + 根目录)
			弹出结果("无法导入", "存放目录不存在或不可写，请检查路径与存储权限：\n" + 根目录)
			返回
		结束 如果
		进行中 = 真
		开始进度(100, "正在读取文件…")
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
			} catch (Throwable t) { } finally { if (c != null) c.close(); }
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
			} catch (Throwable t) { skip++; }
			finally {
				try { if (o != null) o.close(); } catch (Throwable t2) { }
				try { if (in != null) in.close(); } catch (Throwable t2) { }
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
		刷新列表()
		结束进度()
		变量 提示 : 文本
		如果 加入数 > 0 则
			提示 = "已加入 " + 加入数 + " 个 zip 到导入列表"
		否则
			提示 = "没有可加入的 zip 文件"
		结束 如果
		如果 跳过数 > 0 则
			提示 = 提示 + "（跳过 " + 跳过数 + " 个）"
		结束 如果
		置状态(提示)
	结束 方法

	// ===== 刷新导入列表 =====
	方法 刷新列表()
		文本列表框1.清空()
		循环(i, 0, 名集合.长度)
			变量 原名 : 文本 = 名集合[i]
			变量 大小 : 文本 = 文件操作.转换文件大小(临时路径集合[i])
			变量 展示名 : 文本 = (i + 1).到文本() + ". " + 文件类型角标(原名) + " " + 原名 + "　" + 大小
			如果 i == 已选索引 则
				展示名 = "▶ " + 展示名
			否则
				展示名 = "　　" + 展示名
			结束 如果
			文本列表框1.添加项目(展示名)
		结束 循环
		如果 名集合.长度 <= 0 则
			文本列表框1.添加项目("（列表为空，请先选取语音包 zip）")
		结束 如果
		文本框2.内容 = "导入列表（" + 名集合.长度.到文本() + "）"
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
			置状态("请先在列表选择要移除的文件")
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
		置状态("已移除选中的文件")
	结束 方法

	// ===== 批量导入：逐个校验、避让、解压，最后清理临时文件 =====
	方法 开始导入()
		如果 进行中 则
			返回
		结束 如果
		如果 名集合.长度 <= 0 则
			置状态("导入列表为空，请先选取语音包 zip")
			弹出结果("导入失败", "导入列表为空，请先选取语音包 zip")
			返回
		结束 如果
		变量 根目录 : 文本 = 取生效母目录()
		如果 目录可写(根目录) == 假 则
			置状态("存放目录不可写：" + 根目录)
			弹出结果("导入失败", "存放目录不存在或不可写，请检查路径与存储权限：\n" + 根目录)
			返回
		结束 如果
		进行中 = 真
		变量 成功数 : 整数 = 0
		变量 失败数 : 整数 = 0
		失败明细.清空()
		开始进度(名集合.长度, "正在导入…")
		循环(i, 0, 名集合.长度)
			变量 临时路径 : 文本 = 临时路径集合[i]
			变量 显示名 : 文本 = 名集合[i]
			如果 校验ZIP(临时路径) == 假 则
				失败数 = 失败数 + 1
				失败明细.添加成员(显示名 + "：非法文件，请确认 zip 的合法性")
			否则
				变量 顶层名 : 文本 = 取ZIP顶层名(临时路径)
				如果 顶层名.为空() == 假 则
					变量 冲突目录 : 文本 = 根目录 + "/" + 顶层名
					如果 文件操作.是否为目录(冲突目录) 则
						文件操作.重命名文件(冲突目录, 根目录 + "/" + 顶层名 + "_旧版_" + 取时间戳())
					结束 如果
				结束 如果
				变量 解压成功 : 逻辑型 = 压缩操作.ZIP解压(临时路径, 根目录)
				如果 解压成功 则
					成功数 = 成功数 + 1
				否则
					失败数 = 失败数 + 1
					失败明细.添加成员(显示名 + "：压缩包无法解压，可能已损坏")
				结束 如果
			结束 如果
			更新进度(i + 1, "正在导入 " + (i + 1).到文本() + "/" + 名集合.长度.到文本())
		结束 循环
		// 清理缓存临时 zip
		循环(j, 0, 临时路径集合.长度)
			文件操作.删除文件(临时路径集合[j])
		结束 循环
		临时路径集合.清空()
		名集合.清空()
		已选索引 = -1
		刷新列表()
		进行中 = 假
		结束进度()
		变量 汇总 : 文本 = "成功 " + 成功数 + " 个，失败 " + 失败数 + " 个"
		如果 失败数 > 0 则
			变量 明细文本 : 文本 = ""
			循环(k, 0, 失败明细.长度)
				明细文本 = 明细文本 + "\n· " + 失败明细[k]
			结束 循环
			汇总 = 汇总 + "\n" + 明细文本
		结束 如果
		如果 成功数 > 0 则
			置状态("导入完成，成功 " + 成功数 + " 个")
			弹出结果("导入完成", 汇总 + "\n可回主页面扫描查看")
		否则
			置状态("导入失败")
			弹出结果("导入失败", 汇总)
		结束 如果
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
