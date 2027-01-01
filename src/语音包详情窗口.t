/*
	语音包详情窗口 · 在线语音包简介页
	- 由在线窗口单击条目进入；包信息经共享数据写入，本窗口创建完毕读取。
	- 展示大图、名称、简介、版本、大小、下载地址；下载在本窗口内发起并阻塞完成。
*/

@附加权限(安卓权限.网络权限)
@附加权限(安卓权限.文件权限_读取)
@附加权限(安卓权限.文件权限_写入)
@附加权限(安卓权限.管理外部文件权限)
类 语音包详情窗口 : 窗口

	@code
	// 6.0 下载阻塞遮罩：Dialog / 控件引用与动画句柄（仅在 @code 内访问；下载态/取消标志见下方结绳成员）
	public static android.app.Dialog dlMask = null;
	public static android.widget.TextView dlProgress = null;
	public static android.widget.ImageView dlPlane = null;
	public static android.widget.ImageView dlTank = null;
	public static android.widget.FrameLayout dlWrap = null;
	public static android.animation.Animator dlAnimator = null;
	public static android.animation.ValueAnimator dlJitter = null;
	// 完成态：按钮 / 绿勾 / 尾迹层引用、是否已切完成态、成功后留给返回按钮弹出的正文
	public static android.widget.Button dlBtn = null;
	public static android.widget.TextView dlCheck = null;
	public static android.widget.FrameLayout dlTrail = null;
	public static boolean dlDone = false;
	// 详情大图加载中飞机晃动动画句柄
	public static android.animation.ValueAnimator imgAnim = null;
	@end

	// ===== 成员：在线窗口经共享数据写入，本窗口创建完毕读取 =====
	变量 详情包名 : 文本 = ""
	变量 详情简介 : 文本 = ""
	变量 详情版本 : 文本 = ""
	变量 详情大小 : 文本 = ""
	变量 详情图片 : 文本 = ""
	变量 详情地址 : 文本 = ""
	变量 详情公告 : 文本 = ""
	变量 公告展开 : 逻辑型 = 假
	// 6.0 是否有下载正在进行（用于返回键拦截，禁止下载中退出/切换）
	变量 下载中 : 逻辑型 = 假
	// 6.0 下载运行中 / 用户是否已点击取消（结绳成员，@code 内以 #成员名 引用）
	变量 运行中 : 逻辑型 = 假
	变量 已取消 : 逻辑型 = 假
	变量 默认母目录 : 文本 = "/storage/emulated/0/VoicePackReplacer/packs"

	@布局配置([[根布局=真,宽度=-1,高度=-1]])
	变量 滚动布局1 : 滚动布局
	@布局配置([[父布局=滚动布局1,宽度=-1,高度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局1 : 线性布局

	@布局配置([[父布局=线性布局1,宽度=-1,高度="180dp",@外边距="10dp"]])
	变量 图片框_大图 : 图片框

	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="12dp"]])
	变量 文本框_名称 : 文本框
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="12dp"]])
	变量 文本框_简介 : 文本框
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="12dp"]])
	变量 文本框_版本大小 : 文本框
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="12dp"]])
	变量 文本框_地址 : 文本框

	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 卡片_公告 : 线性布局
	@布局配置([[父布局=卡片_公告,宽度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局_公告 : 线性布局
	@布局配置([[父布局=线性布局_公告,宽度=-1,纵向布局=真]])
	变量 线性布局_公告标题行 : 线性布局
	@布局配置([[父布局=线性布局_公告标题行,宽度=-1]])
	变量 文本框_公告标题 : 文本框
	@布局配置([[父布局=线性布局_公告,宽度=-1,@上外边距="6dp"]])
	变量 文本框_公告正文 : 文本框

	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 卡片1 : 线性布局
	@布局配置([[父布局=卡片1,宽度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局2 : 线性布局
	@布局配置([[父布局=线性布局2,宽度=-1]])
	变量 文本框_提示 : 文本框

	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 按钮_下载 : 按钮
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 按钮_返回 : 按钮
	@布局配置([[父布局=线性布局1,宽度=-1]])
	变量 文本框_状态 : 文本框

	// ===== 所有文件访问权限：检查 + 提示（Android 11+ 在线下载必需） =====
	方法 是否已授权所有文件() : 逻辑型
		@code
		if (android.os.Build.VERSION.SDK_INT < 30 || this.getApplicationInfo().targetSdkVersion < 30) {
			return true;
		}
		return android.os.Environment.isExternalStorageManager();
		@end
	结束 方法

	方法 提示开启所有文件权限()
		@code
		final android.app.Activity act = this;
		android.app.AlertDialog.Builder b = new android.app.AlertDialog.Builder(act);
		b.setTitle(#<语言工具.长文>("需要「所有文件访问」权限", "需要「所有檔案存取」權限", "All-files access permission needed"));
		b.setMessage(#<语言工具.长文>("在线下载需要把语音包写进游戏目录。\n请开启「所有文件访问权限」：\n设置 → 应用 → 语音包替换器 → 权限 → 所有文件访问权限 → 允许", "線上下載需要把語音包寫進遊戲目錄。\n請開啟「所有檔案存取權限」：\n設定 → 應用程式 → 語音包替換器 → 權限 → 所有檔案存取權限 → 允許", "Downloading packs writes into the game folder.\nPlease enable 「All files access」:\nSettings → Apps → Voice Pack Replacer → Permissions → All files access → Allow"));
		b.setPositiveButton(#<语言工具.长文>("去开启", "去開啟", "Open settings"), new android.content.DialogInterface.OnClickListener() {
			public void onClick(android.content.DialogInterface d, int which) {
				try {
					android.content.Intent it = new android.content.Intent("android.settings.MANAGE_APP_ALL_FILES_ACCESS_PERMISSION");
					it.setData(android.net.Uri.parse("package:" + act.getPackageName()));
					it.addFlags(android.content.Intent.FLAG_ACTIVITY_NEW_TASK);
					act.startActivity(it);
				} catch (Throwable t) {
					#<日志工具.记录>("语音包详情窗口.t 异常：" + t.toString()); }
			}
		});
		b.setNegativeButton(#<语言工具.长文>("取消", "取消", "Cancel"), null);
		#<弹窗辅助.暗色化>(b.show());
		@end
	结束 方法

	事件 语音包详情窗口 : 创建完毕()
		共享数据.初始化(本对象, "语音包替换器")
		详情包名 = 共享数据.取文本("详情_包名", "")
		详情简介 = 共享数据.取文本("详情_简介", "")
		详情版本 = 共享数据.取文本("详情_版本", "")
		详情大小 = 共享数据.取文本("详情_大小", "")
		详情图片 = 共享数据.取文本("详情_图片", "")
		详情地址 = 共享数据.取文本("详情_地址", "")
		详情公告 = 共享数据.取文本("详情_公告", "")
		日志工具.记录("打开语音包详情：" + 详情包名)

		本对象.状态栏颜色 = -15592682
		本对象.导航栏颜色 = -15592682
		本对象.状态栏字体黑色 = 假
		本对象.显示标题栏 = 假

		滚动布局1.完全显示 = 真
		滚动布局1.背景颜色 = -15592682
		线性布局1.背景颜色 = -15592682

		// 卡片面板圆角卡片底
		挂卡片背景()

		// 名称
		文本框_名称.粗体 = 真
		文本框_名称.字体大小 = 20
		文本框_名称.字体颜色 = -854793
		文本框_名称.内容 = 详情包名

		// 简介
		文本框_简介.字体颜色 = -1643792
		文本框_简介.行距 = 1
		文本框_简介.最大显示行数 = 8
		变量 简介文本 : 文本 = 详情简介
		如果 简介文本.为空() 或 简介文本 == "-" 则
			文本框_简介.内容 = 语言工具.长文("（暂无简介）", "（暫無簡介）", "(No description)")
		否则
			文本框_简介.内容 = 简介文本
		结束 如果

		// 版本 / 大小
		变量 版本文本 : 文本 = 详情版本
		变量 大小文本 : 文本 = 详情大小
		如果 版本文本 == "-" 则
			版本文本 = ""
		结束 如果
		如果 大小文本 == "-" 则
			大小文本 = ""
		结束 如果
		变量 版本大小行 : 文本 = ""
		如果 版本文本.为空() == 假 则
			版本大小行 = "版本：" + 版本文本
		结束 如果
		如果 大小文本.为空() == 假 则
			如果 版本大小行.为空() 则
				版本大小行 = "大小：" + 大小文本
			否则
				版本大小行 = 版本大小行 + "　·　大小：" + 大小文本
			结束 如果
		结束 如果
		文本框_版本大小.字体颜色 = -4603700
		文本框_版本大小.内容 = 版本大小行

		// 下载地址
		文本框_地址.字体颜色 = -9735552
		文本框_地址.行距 = 1
		文本框_地址.最大显示行数 = 3
		文本框_地址.内容 = 详情地址

		// 公告区（清单下发公告；默认收起，点标题展开/收起；空公告隐藏整卡）
		变量 公告空 : 逻辑型 = 详情公告.为空() 或 详情公告 == "-"
		如果 公告空 则
			文本框_公告标题.内容 = ""
			文本框_公告正文.内容 = ""
		否则
			公告展开 = 假
			文本框_公告标题.粗体 = 真
			文本框_公告标题.字体大小 = 16
			文本框_公告标题.字体颜色 = -854793
			文本框_公告标题.内容 = "▸ " + 语言工具.长文("此包清单公告", "此包清單公告", "Pack Notice")
			文本框_公告正文.字体颜色 = -1643792
			文本框_公告正文.行距 = 1
			文本框_公告正文.内容 = 详情公告
			设置公告正文可见(假)
		结束 如果
		控制公告卡片(公告空 == 假)

		文本框_提示.字体颜色 = -1643792
		文本框_提示.行距 = 1
		文本框_提示.内容 = 语言工具.长文("语音包来源于网络，版权归原作者所有，仅供学习交流。下载前请确认来源可信。", "語音包來源於網絡，版權歸原作者所有，僅供學習交流。下載前請確認來源可信。", "Packs are sourced from the internet. Copyright belongs to the original author; for study and exchange only. Please verify the source before downloading.")

		按钮_下载.背景颜色 = -13058568
		按钮_下载.字体颜色 = -16051688
		按钮_下载.粗体 = 真
		按钮_下载.对齐方式 = 对齐方式.居中
		按钮_下载.内边距DP = 11
		按钮_下载.内容 = "下载到母目录"

		按钮_返回.背景颜色 = -14013132
		按钮_返回.字体颜色 = -1644050
		按钮_返回.对齐方式 = 对齐方式.居中
		按钮_返回.内边距DP = 11
		按钮_返回.内容 = "返回列表"

		文本框_状态.字体颜色 = -4603700
		文本框_状态.对齐方式 = 对齐方式.居中

		日志工具.记录("详情页：准备订阅事件")
		订阅事件()
		日志工具.记录("详情页：准备圆角按钮")
		挂圆角按钮()
		// 大图异步加载：后台下载字节 → Bitmap → 主线程刷新
		图片框_大图.高度DP = 180
		日志工具.记录("详情页：准备载入大图")
		载入大图()
		日志工具.记录("详情页：初始化完成")

		// 入场动画：淡入
		变量 淡入 : 透明动画 = 透明动画.新建(0.0, 1.0)
		淡入.播放时间 = 300
		淡入.保持最终状态 = 真
		线性布局1.播放动画(淡入)
		日志工具.记录("详情页：初始化完成 实例=" + 当前实例标识())
	结束 事件

	// ===== 生命周期埋点：用于排查「点下载后详情页闪白/重载」是否窗口被重建 =====
	事件 语音包详情窗口 : 被启动()
		日志工具.记录("详情页：被启动")
	结束 事件

	事件 语音包详情窗口 : 被重新启动()
		日志工具.记录("详情页：被重新启动")
	结束 事件

	事件 语音包详情窗口 : 被恢复()
		日志工具.记录("详情页：被恢复")
	结束 事件

	事件 语音包详情窗口 : 被暂停()
		日志工具.记录("详情页：被暂停")
	结束 事件

	事件 语音包详情窗口 : 被停止()
		日志工具.记录("详情页：被停止")
	结束 事件

	方法 被销毁()
		日志工具.记录("详情页：被销毁")
		@code
		if (imgAnim != null) { imgAnim.cancel(); imgAnim = null; }
		@end
	结束 方法

	方法 当前实例标识() : 整数
		@code
		return System.identityHashCode(this);
		@end
	结束 方法

	事件 按钮_返回:被单击()
		日志工具.记录("关闭详情页")
		关闭窗口()
	结束 事件

	// 下载中拦截返回键：不关闭窗口、不退出应用；其余情况正常返回列表
	方法 返回键被按下()
		如果 下载中 则
			日志工具.记录("下载中拦截返回键")
			返回
		结束 如果
		关闭窗口()
	结束 方法

	事件 按钮_下载:被单击()
		日志工具.记录("详情页点击下载：" + 详情包名 + " 地址=" + 详情地址)
		如果 下载中 则
			返回
		结束 如果
		如果 是否已授权所有文件() == 假 则
			日志工具.记录("下载被拦截：缺少所有文件访问权限，提示开启")
			提示开启所有文件权限()
			返回
		结束 如果
		开始本地下载()
	结束 事件

	事件 线性布局_公告标题行:被单击()
		变量 标题文案 : 文本 = 语言工具.长文("此包清单公告", "此包清單公告", "Pack Notice")
		如果 公告展开 则
			公告展开 = 假
			文本框_公告标题.内容 = "▸ " + 标题文案
			设置公告正文可见(假)
		否则
			公告展开 = 真
			文本框_公告标题.内容 = "▾ " + 标题文案
			设置公告正文可见(真)
		结束 如果
	结束 事件

	// ===== 按钮圆角背景：主青蓝 / 次灰，圆角 12dp =====
	方法 挂圆角按钮()
		@code
		try {
			float r = #<像素操作.DP到PX>(12);
			android.view.View[] btns = { #按钮_下载.getView(), #按钮_返回.getView() };
			int[] colors = { -13058568, -14013132 };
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
		} catch (Throwable t) { #<日志工具.记录>("详情圆角按钮：" + t.toString()); }
		@end
	结束 方法

	// ===== 卡片面板圆角卡片底：卡片色 -14802906，圆角 16dp =====
	方法 挂卡片背景()
		@code
		try {
			float r = #<像素操作.DP到PX>(16);
			android.view.View[] cards = { #卡片_公告.getView(), #卡片1.getView() };
			for (android.view.View c : cards) {
				if (c == null) continue;
				android.graphics.drawable.GradientDrawable gd = new android.graphics.drawable.GradientDrawable();
				gd.setShape(android.graphics.drawable.GradientDrawable.RECTANGLE);
				gd.setCornerRadius(r);
				gd.setColors(new int[]{0xFF23252C, 0xFF181A1F});
				gd.setStroke(#<像素操作.DP到PX>(1), 0x16FFFFFF);
				c.setBackground(gd);
				c.setElevation(#<像素操作.DP到PX>(6));
			}
		} catch (Throwable t) { #<日志工具.记录>("详情卡片背景：" + t.toString()); }
		@end
	结束 方法

	// ===== 公告卡片显隐：空公告隐藏整卡 =====
	方法 控制公告卡片(是否显示 : 逻辑型)
		@code
		try {
			android.view.View card = (android.view.View) #卡片_公告.getView();
			card.setVisibility(#是否显示 ? android.view.View.VISIBLE : android.view.View.GONE);
		} catch (Throwable t) { android.util.Log.e("VoicePackDetail", t.toString()); #<日志工具.记录>("VoicePackDetail：" + t.toString()); }
		@end
	结束 方法

	// ===== 公告正文显隐（手风琴高度过渡 + 淡入淡出，避免收起时界面瞬移） =====
	方法 设置公告正文可见(是否可见 : 逻辑型)
		@code
		try {
			final android.view.View body = (android.view.View) #文本框_公告正文.getView();
			if (body == null) return;
			if (#是否可见) {
				// 展开：先测量内容目标高度，从 0 撑开并淡入
				body.setVisibility(android.view.View.VISIBLE);
				int parentW = body.getParent() instanceof android.view.View ? ((android.view.View) body.getParent()).getWidth() : 0;
				int wSpec = android.view.View.MeasureSpec.makeMeasureSpec(parentW > 0 ? parentW : 1000, android.view.View.MeasureSpec.EXACTLY);
				body.measure(wSpec, android.view.View.MeasureSpec.UNSPECIFIED);
				final int targetH = body.getMeasuredHeight();
				android.view.ViewGroup.LayoutParams lp = body.getLayoutParams();
				lp.height = 0;
				body.setLayoutParams(lp);
				body.setAlpha(0f);
				body.animate().alpha(1f).setDuration(320).start();
				android.animation.ValueAnimator va = android.animation.ValueAnimator.ofInt(0, targetH);
				va.setDuration(320);
				va.addUpdateListener(new android.animation.ValueAnimator.AnimatorUpdateListener() {
					public void onAnimationUpdate(android.animation.ValueAnimator a) {
						body.getLayoutParams().height = (int) a.getAnimatedValue();
						body.requestLayout();
					}
				});
				va.addListener(new android.animation.AnimatorListenerAdapter() {
					public void onAnimationEnd(android.animation.Animator anim) {
						body.getLayoutParams().height = android.view.ViewGroup.LayoutParams.WRAP_CONTENT;
						body.requestLayout();
					}
				});
				va.start();
			} else {
				// 收起：高度收到 0 并淡出，结束后隐藏
				final int startH = body.getHeight();
				body.animate().alpha(0f).setDuration(260).start();
				android.animation.ValueAnimator va = android.animation.ValueAnimator.ofInt(startH, 0);
				va.setDuration(260);
				va.addUpdateListener(new android.animation.ValueAnimator.AnimatorUpdateListener() {
					public void onAnimationUpdate(android.animation.ValueAnimator a) {
						body.getLayoutParams().height = (int) a.getAnimatedValue();
						body.requestLayout();
					}
				});
				va.addListener(new android.animation.AnimatorListenerAdapter() {
					public void onAnimationEnd(android.animation.Animator anim) {
						body.setVisibility(android.view.View.GONE);
					}
				});
				va.start();
			}
		} catch (Throwable t) {
			#<日志工具.记录>("语音包详情窗口.t 异常：" + t.toString()); android.util.Log.e("VoicePackDetail", t.toString()); }
		@end
	结束 方法
	// ===== 详情大图：先采样再解码，避免大图 OOM =====
	方法 加载大图采样(图片地址 : 文本)
		流程处理.提交到新线程运行()
			容错处理()
			@code
			byte[] raw = null;
			try {
				java.net.URL u = new java.net.URL(#图片地址);
				java.net.HttpURLConnection c = (java.net.HttpURLConnection) u.openConnection();
				c.setConnectTimeout(15000);
				c.setReadTimeout(20000);
				c.setRequestProperty("User-Agent", "Mozilla/5.0 (Android) VoicePackReplacer");
				int code = c.getResponseCode();
				if (code == 200) {
					java.io.InputStream is = c.getInputStream();
					java.io.ByteArrayOutputStream bos = new java.io.ByteArrayOutputStream();
					byte[] buf = new byte[8192];
					int n;
					while ((n = is.read(buf)) > 0) bos.write(buf, 0, n);
					is.close();
					raw = bos.toByteArray();
				}
				c.disconnect();
			} catch (Throwable t) { raw = null; }
			android.graphics.Bitmap bm = null;
			if (raw != null) {
				try {
					android.graphics.BitmapFactory.Options bounds = new android.graphics.BitmapFactory.Options();
					bounds.inJustDecodeBounds = true;
					android.graphics.BitmapFactory.decodeByteArray(raw, 0, raw.length, bounds);
					int sample = 1;
					while (bounds.outWidth / sample > 900 || bounds.outHeight / sample > 900) { sample *= 2; }
					android.graphics.BitmapFactory.Options opts = new android.graphics.BitmapFactory.Options();
					opts.inSampleSize = sample;
					bm = android.graphics.BitmapFactory.decodeByteArray(raw, 0, raw.length, opts);
				} catch (Throwable t) { bm = null; }
			}
			final android.graphics.Bitmap fbm = bm;
			final android.widget.ImageView iv = (android.widget.ImageView) #图片框_大图.getView();
			if (iv != null) {
				iv.post(new Runnable() {
					public void run() {
						if (fbm != null) {
							if (imgAnim != null) { imgAnim.cancel(); imgAnim = null; }
							iv.setRotation(0f);
							iv.setTranslationX(0f);
							iv.setTranslationY(0f);
							iv.setAlpha(0f);
							iv.setImageBitmap(fbm);
							iv.setVisibility(android.view.View.VISIBLE);
							android.animation.ObjectAnimator fadeIn = android.animation.ObjectAnimator.ofFloat(iv, "alpha", 0f, 1f);
							fadeIn.setDuration(220);
							try { fadeIn.start(); } catch (Throwable fe) { iv.setAlpha(1f); }
						} else {
							if (imgAnim != null) { imgAnim.cancel(); imgAnim = null; }
							iv.setRotation(0f);
							iv.setTranslationX(0f);
							iv.setTranslationY(0f);
							iv.setAlpha(1f);
							try {
								byte[] dRaw = android.util.Base64.decode(#<无人机404嵌图.取数据>(), android.util.Base64.DEFAULT);
								android.graphics.Bitmap dBm = android.graphics.BitmapFactory.decodeByteArray(dRaw, 0, dRaw.length);
								if (dBm != null) { iv.setImageBitmap(dBm); iv.setVisibility(android.view.View.VISIBLE); }
							} catch (Exception de) { #<日志工具.记录>("详情大图404占位：" + de.toString()); }
						}
					}
				});
			}
			@end
			结束容错()
		结束提交到新线程()
	结束 方法

	方法 载入大图()
	变量 图片地址 : 文本 = 详情图片
		日志工具.记录("载入大图：" + 图片地址)
		如果 图片地址.为空() 或 图片地址 == "-" 则
			载入默认大图()
		否则
			图片框_大图.可视 = 真
			载入加载中占位()
			加载大图采样(图片地址)
		结束 如果
	结束 方法

	// 无封面或大图加载失败：内置报废无人机 + 404 占位
	方法 载入默认大图()
		@code
		android.widget.ImageView iv = (android.widget.ImageView) #图片框_大图.getView();
		if (iv == null) return;
		if (imgAnim != null) { imgAnim.cancel(); imgAnim = null; }
		iv.setRotation(0f);
		iv.setTranslationX(0f);
		iv.setTranslationY(0f);
		iv.setAlpha(1f);
		try {
			byte[] defRaw = android.util.Base64.decode(#<无人机404嵌图.取数据>(), android.util.Base64.DEFAULT);
			android.graphics.Bitmap defBm = android.graphics.BitmapFactory.decodeByteArray(defRaw, 0, defRaw.length);
			if (defBm != null) {
				iv.setImageBitmap(defBm);
				iv.setVisibility(android.view.View.VISIBLE);
			} else {
				iv.setVisibility(android.view.View.GONE);
			}
		} catch (Exception e) {
			#<日志工具.记录>("语音包详情窗口.t 异常：" + e.toString());
			iv.setVisibility(android.view.View.GONE);
		}
		@end
	结束 方法

	// 大图加载中：内置小飞机 + 轻微晃动
	方法 载入加载中占位()
		@code
		final android.widget.ImageView iv = (android.widget.ImageView) #图片框_大图.getView();
		if (iv == null) return;
		try {
			iv.setAlpha(1f);
			byte[] pRaw = android.util.Base64.decode(#<纸飞机嵌图.取数据>(), android.util.Base64.DEFAULT);
			android.graphics.Bitmap pBm = android.graphics.BitmapFactory.decodeByteArray(pRaw, 0, pRaw.length);
			if (pBm != null) {
				iv.setImageBitmap(pBm);
				iv.setVisibility(android.view.View.VISIBLE);
			}
			if (imgAnim != null) { imgAnim.cancel(); imgAnim = null; }
			iv.setRotation(0f);
			iv.setTranslationX(0f);
			iv.setTranslationY(0f);
			if (iv != null) {
				final float jitter = iv.getResources().getDisplayMetrics().density * 4f;
				imgAnim = android.animation.ValueAnimator.ofFloat(0f, 1f);
				imgAnim.setDuration(1200);
				imgAnim.setRepeatCount(android.animation.ValueAnimator.INFINITE);
				imgAnim.setRepeatMode(android.animation.ValueAnimator.REVERSE);
				imgAnim.addUpdateListener(new android.animation.ValueAnimator.AnimatorUpdateListener() {
					public void onAnimationUpdate(android.animation.ValueAnimator anim) {
						float v = anim.getAnimatedFraction();
						double ang = 2 * Math.PI * v;
						iv.setTranslationX((float) (Math.sin(ang) * jitter));
						iv.setRotation((float) (Math.sin(ang * 0.5) * 2f));
					}
				});
				try { imgAnim.start(); } catch (Throwable t) { #<日志工具.记录>("详情大图加载动画：" + t.toString()); }
			}
		} catch (Exception e) {
			#<日志工具.记录>("语音包详情窗口.t 异常：" + e.toString());
		}
		@end
	结束 方法

	// ===== 6.0 下载阻塞：配置取值 =====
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

	方法 取重试次数() : 整数
		变量 v : 文本 = 共享数据.取文本("重试下载次数", "3").删首尾空()
		如果 v.为空() 则
			返回 3
		结束 如果
		变量 n : 整数 = v.到整数()
		如果 n < 1 则
			n = 1
		结束 如果
		如果 n > 5 则
			n = 5
		结束 如果
		返回 n
	结束 方法

	方法 取下载超时毫秒() : 整数
		变量 v : 文本 = 共享数据.取文本("下载超时秒数", "60").删首尾空()
		如果 v.为空() 则
			返回 60000
		结束 如果
		变量 n : 整数 = v.到整数()
		如果 n < 10 则
			n = 10
		结束 如果
		如果 n > 300 则
			n = 300
		结束 如果
		返回 n * 1000
	结束 方法

	// 文件非空 / 穿越检测 / 分卷合并 / 目录树清理 / 编号补零 / 时间戳 均下沉全局类「下载辅助」，@code 与结绳层统一调用

	// ===== 6.0 阻塞遮罩：暗淡背景 + 中央动画位 + 下方取消按钮 =====
	方法 显示遮罩(语音包名 : 文本)
		@code
		final android.app.Activity act = this;
		float density = act.getResources().getDisplayMetrics().density;
		int pad = (int) (20 * density);
		android.widget.LinearLayout root = new android.widget.LinearLayout(act);
		root.setOrientation(android.widget.LinearLayout.VERTICAL);
		root.setGravity(android.view.Gravity.CENTER);
		root.setPadding(pad, pad, pad, pad);
		// 暗色圆角卡片底：与详情页卡片同一套渐变 #23252C -> #181A1F，圆角 16dp，避免透出系统浅色对话框背景
		android.graphics.drawable.GradientDrawable card = new android.graphics.drawable.GradientDrawable();
		card.setShape(android.graphics.drawable.GradientDrawable.RECTANGLE);
		card.setCornerRadius(16 * density);
		card.setColors(new int[]{0xFF23252C, 0xFF181A1F});
		card.setStroke((int) (1 * density), 0x16FFFFFF);
		root.setBackground(card);
		// 外层 wrap 跑基础飞行轨迹，内层飞机随机微晃，下层点线尾迹沿右上→左下划动
		int planeSize = (int) (80 * density);
		dlWrap = new android.widget.FrameLayout(act);
		android.widget.FrameLayout.LayoutParams lpWrap = new android.widget.FrameLayout.LayoutParams(planeSize, planeSize);
		// 拖尾层（位于飞机下层）
		android.widget.FrameLayout trailLayer = new android.widget.FrameLayout(act);
		android.widget.FrameLayout.LayoutParams lpTrail = new android.widget.FrameLayout.LayoutParams(planeSize, planeSize);
		dlTrail = trailLayer;
		dlWrap.addView(trailLayer, lpTrail);
		// 拖尾圆点：三颗沿右上→左下对角线排布，白色渐隐
		int[] dotDia = { 5, 4, 3 };
		int[] dotAlpha = { 128, 90, 55 };
		final java.util.List<android.view.View> trailDots = new java.util.ArrayList<android.view.View>();
		for (int i = 0; i < 3; i++) {
			android.view.View dot = new android.view.View(act);
			int d = (int) (dotDia[i] * density);
			android.graphics.drawable.GradientDrawable dg = new android.graphics.drawable.GradientDrawable();
			dg.setShape(android.graphics.drawable.GradientDrawable.OVAL);
			dg.setColor(android.graphics.Color.argb(dotAlpha[i], 255, 255, 255));
			dot.setBackground(dg);
			android.widget.FrameLayout.LayoutParams lpDot = new android.widget.FrameLayout.LayoutParams(d, d);
			lpDot.gravity = android.view.Gravity.CENTER;
			trailLayer.addView(dot, lpDot);
			trailDots.add(dot);
		}
		// 拖尾线段：沿右上→左下对角线的短白线
		android.view.View trailLine = new android.view.View(act);
		int lineW = (int) (20 * density);
		android.graphics.drawable.GradientDrawable lg = new android.graphics.drawable.GradientDrawable();
		lg.setShape(android.graphics.drawable.GradientDrawable.RECTANGLE);
		lg.setCornerRadius((int) (1 * density));
		lg.setColor(android.graphics.Color.argb(100, 255, 255, 255));
		trailLine.setBackground(lg);
		trailLine.setRotation(-45f);
		android.widget.FrameLayout.LayoutParams lpLine = new android.widget.FrameLayout.LayoutParams(lineW, (int) (1.5 * density));
		lpLine.gravity = android.view.Gravity.CENTER;
		trailLayer.addView(trailLine, lpLine);
		// 纸飞机本体（内嵌 PNG）
		dlPlane = new android.widget.ImageView(act);
		try {
			byte[] planeRaw = android.util.Base64.decode(#<纸飞机嵌图.取数据>(), android.util.Base64.DEFAULT);
			android.graphics.Bitmap planeBm = android.graphics.BitmapFactory.decodeByteArray(planeRaw, 0, planeRaw.length);
			if (planeBm != null) dlPlane.setImageBitmap(planeBm);
		} catch (Throwable t) { }
		android.widget.FrameLayout.LayoutParams lpPlane = new android.widget.FrameLayout.LayoutParams(android.view.ViewGroup.LayoutParams.MATCH_PARENT, android.view.ViewGroup.LayoutParams.MATCH_PARENT);
		dlWrap.addView(dlPlane, lpPlane);
		// 失败态报废坦克：初始隐藏，下载失败后由 遮罩进入失败态() 显示并替换纸飞机
		dlTank = new android.widget.ImageView(act);
		dlTank.setScaleType(android.widget.ImageView.ScaleType.FIT_CENTER);
		try {
			byte[] tankRaw = android.util.Base64.decode(#<报废坦克嵌图.取数据>(), android.util.Base64.DEFAULT);
			android.graphics.Bitmap tankBm = android.graphics.BitmapFactory.decodeByteArray(tankRaw, 0, tankRaw.length);
			if (tankBm != null) dlTank.setImageBitmap(tankBm);
		} catch (Throwable t) { }
		dlTank.setVisibility(android.view.View.GONE);
		android.widget.FrameLayout.LayoutParams lpTank = new android.widget.FrameLayout.LayoutParams(android.view.ViewGroup.LayoutParams.MATCH_PARENT, android.view.ViewGroup.LayoutParams.MATCH_PARENT);
		dlWrap.addView(dlTank, lpTank);
		// 完成态绿勾：初始隐藏，下载成功后由 遮罩进入完成态() 显示并替换纸飞机
		dlCheck = new android.widget.TextView(act);
		dlCheck.setText("✓");
		dlCheck.setTextColor(0xFF43A047);
		dlCheck.setTextSize(34);
		dlCheck.setTypeface(android.graphics.Typeface.DEFAULT_BOLD);
		dlCheck.setGravity(android.view.Gravity.CENTER);
		dlCheck.setVisibility(android.view.View.GONE);
		android.widget.FrameLayout.LayoutParams lpCheck = new android.widget.FrameLayout.LayoutParams(android.view.ViewGroup.LayoutParams.MATCH_PARENT, android.view.ViewGroup.LayoutParams.MATCH_PARENT);
		dlWrap.addView(dlCheck, lpCheck);
		root.addView(dlWrap, lpWrap);
		dlProgress = new android.widget.TextView(act);
		dlProgress.setText(#语音包名);
		dlProgress.setTextSize(14);
		dlProgress.setTextColor(-854793);
		dlProgress.setGravity(android.view.Gravity.CENTER);
		android.widget.LinearLayout.LayoutParams lpProg = new android.widget.LinearLayout.LayoutParams(android.view.ViewGroup.LayoutParams.MATCH_PARENT, android.view.ViewGroup.LayoutParams.WRAP_CONTENT);
		lpProg.topMargin = (int) (14 * density);
		root.addView(dlProgress, lpProg);
		dlBtn = new android.widget.Button(act);
		android.widget.Button btnCancel = dlBtn;
		dlDone = false;
		btnCancel.setText(#<语言工具.长文>("取消下载", "取消下載", "Cancel download"));
		btnCancel.setTextColor(-1644050);
		btnCancel.setAllCaps(false);
		// 次按钮灰底自绘圆角，覆盖系统 Button 浅色主题
		android.graphics.drawable.GradientDrawable bgBtn = new android.graphics.drawable.GradientDrawable();
		bgBtn.setShape(android.graphics.drawable.GradientDrawable.RECTANGLE);
		bgBtn.setCornerRadius(12 * density);
		bgBtn.setColor(-14013132);
		bgBtn.setStroke((int) (1 * density), 0x12FFFFFF);
		btnCancel.setBackground(bgBtn);
		btnCancel.setOnClickListener(new android.view.View.OnClickListener() {
			public void onClick(android.view.View v) {
				if (dlDone) {
					// 完成态：返回按钮——直接关闭遮罩，不再弹成功结果框（完成信息已在遮罩内显示）
					try { if (dlAnimator != null) dlAnimator.cancel(); } catch (Throwable t) { }
					dlAnimator = null;
					try { if (dlJitter != null) dlJitter.cancel(); } catch (Throwable t) { }
					dlJitter = null;
					try { if (dlMask != null && dlMask.isShowing()) dlMask.dismiss(); } catch (Throwable t) { }
					dlMask = null; dlProgress = null; dlPlane = null; dlWrap = null; dlCheck = null; dlTrail = null; dlBtn = null;
					dlDone = false;
				} else {
					#已取消 = true;
					#<日志工具.记录>("用户取消下载");
				}
			}
		});
		android.widget.LinearLayout.LayoutParams lpBtn = new android.widget.LinearLayout.LayoutParams(android.view.ViewGroup.LayoutParams.MATCH_PARENT, (int) (44 * density));
		lpBtn.topMargin = (int) (18 * density);
		root.addView(btnCancel, lpBtn);
		android.app.AlertDialog.Builder b = new android.app.AlertDialog.Builder(act);
		b.setView(root);
		b.setCancelable(false);
		dlMask = b.create();
		dlMask.setCanceledOnTouchOutside(false);
		// 拦截返回键：下载期间不响应 BACK；进入完成态后允许返回退出
		dlMask.setOnKeyListener(new android.content.DialogInterface.OnKeyListener() {
			public boolean onKey(android.content.DialogInterface d, int keyCode, android.view.KeyEvent e) {
				if (keyCode == android.view.KeyEvent.KEYCODE_BACK) {
					return dlDone ? false : true;
				}
				return false;
			}
		});
		dlMask.show();
		android.view.Window w = dlMask.getWindow();
		if (w != null) {
			// 窗口背景透明，去掉系统浅色对话框底板与边框；宽度按屏宽 0.85 约束
			w.setBackgroundDrawable(new android.graphics.drawable.ColorDrawable(0));
			w.setDimAmount(0.6f);
			w.setLayout((int) (act.getResources().getDisplayMetrics().widthPixels * 0.85), android.view.WindowManager.LayoutParams.WRAP_CONTENT);
		}
		// 纸飞机动画：外层 wrap 跑基础飞行轨迹，内层飞机随机微晃，下层点线尾迹沿右上→左下划动；关闭遮罩时在 关闭遮罩() 内 cancel
		if (dlAnimator != null) dlAnimator.cancel();
		if (dlJitter != null) dlJitter.cancel();
		final android.widget.FrameLayout wrap = dlWrap;
		final android.widget.ImageView iv = dlPlane;
		if (wrap != null && iv != null) {
			float densityA = wrap.getResources().getDisplayMetrics().density;
			// 入场：仅淡入外层
			wrap.setAlpha(0f);
			android.animation.ObjectAnimator introAlpha = android.animation.ObjectAnimator.ofFloat(wrap, "alpha", 0f, 1f);
			introAlpha.setDuration(260);
			introAlpha.setInterpolator(new android.view.animation.DecelerateInterpolator());
			introAlpha.start();
			// 飞机本体不做爬升/侧摆/俯仰/呼吸缩放，只由内层轻微晃动；循环集合只放尾迹点线
			java.util.List<android.animation.ObjectAnimator> loops = new java.util.ArrayList<android.animation.ObjectAnimator>();
			// 下层尾迹：点线从右上向左侧下方飘出并渐隐，三颗圆点错开相位，模拟飞行拖尾
			float trailDx = -14 * densityA;
			float trailDy = 10 * densityA;
			for (int i = 0; i < trailDots.size(); i++) {
				android.view.View dot = trailDots.get(i);
				android.animation.ObjectAnimator dX = android.animation.ObjectAnimator.ofFloat(dot, "translationX", 3 * densityA, trailDx);
				android.animation.ObjectAnimator dY = android.animation.ObjectAnimator.ofFloat(dot, "translationY", -3 * densityA, trailDy);
				android.animation.ObjectAnimator dA = android.animation.ObjectAnimator.ofFloat(dot, "alpha", 1f, 0f);
				long delay = (long) (i * 220);
				for (android.animation.ObjectAnimator ta : new android.animation.ObjectAnimator[]{ dX, dY, dA }) {
					ta.setDuration(1200);
					ta.setStartDelay(delay);
					ta.setRepeatCount(android.animation.ValueAnimator.INFINITE);
					ta.setRepeatMode(android.animation.ValueAnimator.RESTART);
					loops.add(ta);
				}
			}
			android.animation.ObjectAnimator lX = android.animation.ObjectAnimator.ofFloat(trailLine, "translationX", 4 * densityA, trailDx);
			android.animation.ObjectAnimator lY = android.animation.ObjectAnimator.ofFloat(trailLine, "translationY", -4 * densityA, trailDy);
			android.animation.ObjectAnimator lA = android.animation.ObjectAnimator.ofFloat(trailLine, "alpha", 0.9f, 0f);
			for (android.animation.ObjectAnimator la : new android.animation.ObjectAnimator[]{ lX, lY, lA }) {
				la.setDuration(1200);
				la.setRepeatCount(android.animation.ValueAnimator.INFINITE);
				la.setRepeatMode(android.animation.ValueAnimator.RESTART);
				loops.add(la);
			}
			android.animation.AnimatorSet set = new android.animation.AnimatorSet();
			set.playTogether(loops.toArray(new android.animation.ObjectAnimator[0]));
			dlAnimator = set;
			wrap.setLayerType(android.view.View.LAYER_TYPE_HARDWARE, null);
			try { set.start(); } catch (Throwable t) { #<日志工具.记录>("详情遮罩主动画：" + t.toString()); }
			// 内层飞机平滑微晃：沿正弦曲线缓慢小幅摆动，不能每帧用随机数跳变，否则位置/角度乱跳像抽搐
			final float jitter = 1.5f * densityA;
			// ValueAnimator 必须带值集（ofFloat），否则 initAnimation 取空数组长度 NPE
			dlJitter = android.animation.ValueAnimator.ofFloat(0f, 1f);
			dlJitter.setDuration(1200);
			dlJitter.setRepeatCount(android.animation.ValueAnimator.INFINITE);
			dlJitter.setRepeatMode(android.animation.ValueAnimator.REVERSE);
			dlJitter.addUpdateListener(new android.animation.ValueAnimator.AnimatorUpdateListener() {
				public void onAnimationUpdate(android.animation.ValueAnimator anim) {
					float v = anim.getAnimatedFraction();
					double ang = 2 * Math.PI * v;
					iv.setTranslationX((float) (Math.sin(ang) * jitter));
					iv.setTranslationY((float) (Math.cos(ang * 0.7) * jitter));
					iv.setRotation((float) (Math.sin(ang * 0.5) * 1.5));
				}
			});
			try { dlJitter.start(); } catch (Throwable t) { #<日志工具.记录>("详情遮罩晃动动画：" + t.toString()); }
		}
		@end
	结束 方法

	方法 更新遮罩进度(文案 : 文本)
		@code
		if (dlProgress != null) {
			final android.widget.TextView tv = dlProgress;
			tv.post(new Runnable() {
				public void run() { tv.setText(#文案); }
			});
		}
		@end
	结束 方法

	方法 遮罩进入完成态()
		@code
		try {
			if (dlAnimator != null) dlAnimator.cancel();
			dlAnimator = null;
			if (dlJitter != null) dlJitter.cancel();
			dlJitter = null;
			if (dlPlane != null) dlPlane.setVisibility(android.view.View.GONE);
			if (dlTrail != null) dlTrail.setVisibility(android.view.View.GONE);
			if (dlCheck != null) {
				dlCheck.setVisibility(android.view.View.VISIBLE);
				dlCheck.setScaleX(0f);
				dlCheck.setScaleY(0f);
				android.animation.ObjectAnimator sx = android.animation.ObjectAnimator.ofFloat(dlCheck, "scaleX", 0f, 1f);
				android.animation.ObjectAnimator sy = android.animation.ObjectAnimator.ofFloat(dlCheck, "scaleY", 0f, 1f);
				android.animation.AnimatorSet cs = new android.animation.AnimatorSet();
				cs.playTogether(sx, sy);
				cs.setDuration(260);
				cs.setInterpolator(new android.view.animation.OvershootInterpolator());
				cs.start();
			}
			if (dlProgress != null) dlProgress.setText(#<语言工具.长文>("下载完成", "下載完成", "Downloaded"));
			if (dlBtn != null) dlBtn.setText(#<语言工具.长文>("返回", "返回", "Back"));
			dlDone = true;
		} catch (Throwable t) { #<日志工具.记录>("遮罩完成态：" + t.toString()); }
		@end
	结束 方法

	方法 遮罩进入失败态(原因 : 文本)
		@code
		try {
			if (dlAnimator != null) dlAnimator.cancel();
			dlAnimator = null;
			if (dlJitter != null) dlJitter.cancel();
			dlJitter = null;
			if (dlPlane != null) dlPlane.setVisibility(android.view.View.GONE);
			if (dlTrail != null) dlTrail.setVisibility(android.view.View.GONE);
			if (dlCheck != null) dlCheck.setVisibility(android.view.View.GONE);
			if (dlTank != null) {
				dlTank.setVisibility(android.view.View.VISIBLE);
				dlTank.setScaleX(0f);
				dlTank.setScaleY(0f);
				android.animation.ObjectAnimator sx = android.animation.ObjectAnimator.ofFloat(dlTank, "scaleX", 0f, 1f);
				android.animation.ObjectAnimator sy = android.animation.ObjectAnimator.ofFloat(dlTank, "scaleY", 0f, 1f);
				android.animation.AnimatorSet fs = new android.animation.AnimatorSet();
				fs.playTogether(sx, sy);
				fs.setDuration(260);
				fs.setInterpolator(new android.view.animation.OvershootInterpolator());
				fs.start();
			}
			String reason = #原因;
			if (reason == null || reason.trim().length() == 0) reason = #<语言工具.长文>("下载失败", "下載失敗", "Download failed");
			if (dlProgress != null) dlProgress.setText(reason);
			if (dlBtn != null) dlBtn.setText(#<语言工具.长文>("知道了", "知道了", "OK"));
			dlDone = true;
		} catch (Throwable t) { #<日志工具.记录>("遮罩失败态：" + t.toString()); }
		@end
	结束 方法

	方法 关闭遮罩()
		@code
		try { if (dlAnimator != null) dlAnimator.cancel(); } catch (Throwable t) { }
		dlAnimator = null;
		try { if (dlJitter != null) dlJitter.cancel(); } catch (Throwable t) { }
		dlJitter = null;
		try {
			if (dlMask != null && dlMask.isShowing()) dlMask.dismiss();
		} catch (Throwable t) { }
		dlMask = null;
		dlProgress = null;
		dlPlane = null;
		dlTank = null;
		dlWrap = null;
		dlCheck = null;
		dlTrail = null;
		dlBtn = null;
		dlDone = false;
		@end
	结束 方法

	方法 提示结果(标题 : 文本, 正文 : 文本)
		@code
		final android.app.Activity act = this;
		android.app.AlertDialog.Builder b = new android.app.AlertDialog.Builder(act);
		b.setTitle(#标题);
		b.setMessage(#正文);
		b.setPositiveButton(#<语言工具.长文>("知道了", "知道了", "OK"), null);
		b.setCancelable(true);
		#<弹窗辅助.暗色化>(b.show());
		@end
	结束 方法

	// ===== 开始本地下载：当前页阻塞执行，遮罩锁定，完成/失败后关闭遮罩并提示 =====
	方法 开始本地下载()
		如果 运行中 则
			返回
		结束 如果
		变量 语音包名 : 文本 = 详情包名
		变量 地址 : 文本 = 详情地址.替换("\r", "").替换("\n", "").删首尾空()
		如果 语音包名.为空() 或 地址.为空() 则
			提示结果(语言工具.长文("下载失败", "下載失敗", "Download failed"), 语言工具.长文("包信息缺失，请返回重试", "包資訊缺失，請返回重試", "Pack info missing; go back and retry"))
			返回
		结束 如果
		变量 母目录 : 文本 = 取生效母目录()
		变量 重试 : 整数 = 取重试次数()
		变量 超时 : 整数 = 取下载超时毫秒()
		变量 卷地址表 : 文本集合
		变量 卷原始 : 文本[] = 地址.分割文本(";")
		循环(卷原始 -> 卷单)
			变量 卷净 : 文本 = 卷单.删首尾空()
			如果 卷净.为空() == 假 则
				卷地址表.添加成员(卷净)
			结束 如果
		结束 循环
		运行中 = 真
		已取消 = 假
		下载中 = 真
		显示遮罩(语音包名)
		流程处理.提交到新线程运行()
			容错处理()
			日志工具.记录("开始下载线程：母目录=" + 母目录 + " 卷数=" + 卷地址表.长度 + " 超时=" + 超时)
			变量 下载成功 : 逻辑型 = 假
			变量 解压成功 : 逻辑型 = 假
			变量 失败原因 : 文本 = ""
			// 母目录预检
			如果 母目录为默认() 则
				如果 文件操作.是否为目录(母目录) == 假 则
					文件操作.创建目录(母目录)
				结束 如果
			否则
				如果 文件操作.文件是否存在(母目录) == 假 或 文件操作.是否为目录(母目录) == 假 则
					失败原因 = 语言工具.长文("母目录不存在或不是文件夹", "母目錄不存在或不是資料夾", "Source folder missing or not a folder")
					日志工具.记录("下载预检失败：母目录不存在 " + 母目录)
				结束 如果
			结束 如果
			// 权限预检
			如果 失败原因.为空() 则
				如果 是否已授权所有文件() == 假 则
					失败原因 = 语言工具.长文("缺少所有文件访问权限", "缺少所有檔案存取權限", "Missing all-files access permission")
					日志工具.记录("下载预检失败：缺少所有文件访问权限")
				结束 如果
			结束 如果
			变量 临时zip : 文本 = 母目录 + "/在线包_" + 下载辅助.时间戳() + ".zip"
			如果 失败原因.为空() 则
				如果 卷地址表.长度 <= 1 则
					变量 尝试 : 整数
					循环(尝试, 1, 重试)
						如果 下载成功 == 假 且 已取消 == 假 则
							如果 文件操作.文件是否存在(临时zip) 则
								文件操作.删除文件(临时zip)
							结束 如果
							下载成功 = 下载文件带UA(卷地址表[0], 临时zip, 超时, 假)
							如果 下载成功 则
								如果 下载辅助.文件非空(临时zip) == 假 则
									下载成功 = 假
									失败原因 = 语言工具.长文("下载文件为空或已损坏", "下載檔案為空或已損壞", "Downloaded file is empty or broken")
								结束 如果
							否则
								失败原因 = 语言工具.长文("网络连接超时或服务器返回错误", "網路連線逾時或伺服器回應錯誤", "Network timeout or server error")
							结束 如果
						结束 如果
					结束 循环
				否则
					下载成功 = 下载合并分卷(地址, 母目录, 临时zip, 超时)
					如果 下载成功 == 假 且 失败原因.为空() 则
						失败原因 = 语言工具.长文("分卷下载或合并失败，请重试", "分卷下載或合併失敗，請重試", "Segment download/merge failed; retry")
					结束 如果
				结束 如果
				日志工具.记录("下载结束：临时包=" + 临时zip + " 大小=" + 下载辅助.文件大小文本(临时zip))
				如果 下载成功 则
					如果 下载辅助.含不安全路径(临时zip) 则
						解压成功 = 假
						失败原因 = 语言工具.长文("压缩包含不安全路径，已拦截", "壓縮檔含不安全路徑，已攔截", "Archive contains unsafe paths; blocked")
					否则
						变量 顶层清单 : 文本 = 下载辅助.列顶层目录名(临时zip)
						变量 顶层目录表 : 文本集合
						循环(顶层清单.分割文本("\n") -> 队目录名)
							如果 队目录名.为空() == 假 则
								顶层目录表.添加成员(队目录名)
							结束 如果
						结束 循环
						如果 顶层目录表.长度 <= 0 则
							解压成功 = 假
							失败原因 = 语言工具.长文("压缩包根层需带一个包文件夹，不要把文件直接散在根层", "壓縮檔根層需帶一個包資料夾，不要把檔案直接散在根層", ": archive must keep files inside one top-level pack folder")
						否则
							变量 解压前快照 : 文本 = 下载辅助.列子目录名(母目录)
							循环(顶层目录表 -> 队目录名)
								如果 队目录名.为空() == 假 则
									变量 旧路径 : 文本 = 母目录 + "/" + 队目录名
									如果 文件操作.是否为目录(旧路径) 则
										文件操作.重命名文件(旧路径, 母目录 + "/" + 队目录名 + "_旧版_" + 下载辅助.时间戳())
									结束 如果
								结束 如果
							结束 循环
							解压成功 = 下载辅助.解压ZIP(临时zip, 母目录)
							变量 落盘数 : 整数 = 0
							循环(顶层目录表 -> 队目录名)
								如果 队目录名.为空() == 假 则
									如果 下载辅助.目录为叶子(母目录 + "/" + 队目录名) 则
										落盘数 = 落盘数 + 1
									结束 如果
								结束 如果
							结束 循环
							变量 兜底新增 : 整数 = 下载辅助.新增叶子目录数(母目录, 解压前快照)
							日志工具.记录("解压校验：zip大小=" + 下载辅助.文件大小文本(临时zip) + " 顶层=[" + 顶层清单.替换("\n","|") + "] 清单名落盘=" + 落盘数 + " 兜底新增=" + 兜底新增 + " 母目录=[" + 下载辅助.列子目录名(母目录).替换("\n","|") + "]")
							如果 解压成功 且 落盘数 <= 0 且 兜底新增 <= 0 则
								解压成功 = 假
								失败原因 = 语言工具.长文("解压后包目录为空，请检查压缩包内容", "解壓後包資料夾為空，請檢查壓縮包內容", ": pack folder is empty after extraction; check archive contents")
							结束 如果
						结束 如果
					结束 如果
					文件操作.删除文件(临时zip)
					如果 解压成功 == 假 且 失败原因.为空() 则
						失败原因 = 语言工具.长文("压缩包无法解压，可能已损坏或格式不符", "壓縮檔無法解壓，可能已損壞或格式不符", "Archive cannot be unzipped; corrupted or wrong format")
					结束 如果
				结束 如果
			结束 如果
			变量 回传成功 : 逻辑型 = 下载成功 且 解压成功
			变量 回传原因 : 文本 = 失败原因
			流程处理.提交到主线程运行2()
				运行中 = 假
				下载中 = 假
				如果 回传成功 则
					遮罩进入完成态()
				否则
					变量 失败文案 : 文本 = 回传原因
					如果 已取消 则
						失败文案 = 语言工具.长文("已取消下载", "已取消下載", "Download canceled")
					结束 如果
					遮罩进入失败态(失败文案)
				结束 如果
			结束提交到主线程()
			结束容错()
		结束提交到新线程()
	结束 方法

	// ===== 带自定义 UA 的同步下载：跟随重定向，读取期间响应取消，失败清理半成品 =====
	方法 下载文件带UA(下载地址 : 文本, 本地路径 : 文本, 超时毫秒 : 整数, 分卷模式 : 逻辑型) : 逻辑型
		@code
		try {
			java.lang.String cur = #下载地址;
			java.io.File out = new java.io.File(#本地路径);
			if (out.getParentFile() != null) out.getParentFile().mkdirs();
			java.io.FileOutputStream fo = new java.io.FileOutputStream(out);
			boolean ok = false;
			for (int hop = 0; hop < 5; hop++) {
				java.net.URL u = new java.net.URL(cur);
				java.net.HttpURLConnection c = (java.net.HttpURLConnection) u.openConnection();
				c.setConnectTimeout(#超时毫秒);
				c.setReadTimeout(#超时毫秒);
				c.setInstanceFollowRedirects(true);
				c.setRequestProperty("User-Agent", "Mozilla/5.0 (Android) VoicePackReplacer");
				int code = c.getResponseCode();
				if (code >= 300 && code < 400) {
					String loc = c.getHeaderField("Location");
					c.disconnect();
					if (loc == null) break;
					cur = loc.startsWith("http") ? loc : new java.net.URL(u, loc).toString();
					continue;
				}
				if (code >= 200 && code < 300) {
					long total = c.getContentLength();
					long got = 0;
					java.io.InputStream is = c.getInputStream();
					byte[] buf = new byte[4096];
					int n;
					while ((n = is.read(buf)) != -1) {
						if (#已取消) { is.close(); fo.close(); out.delete(); c.disconnect(); return false; }
						fo.write(buf, 0, n);
						got += n;
						if (!#分卷模式 && total > 0) {
							final int pct = (int) (got * 100 / total);
							try {
								final android.widget.TextView tv = dlProgress;
								if (tv != null) {
									final String fLine = #详情包名 + "　·　" + pct + "%";
									tv.post(new Runnable() {
										public void run() { tv.setText(fLine); }
									});
								}
							} catch (Throwable t2) { #<日志工具.记录>("详情 UA 进度：" + t2.toString()); }
						}
					}
					is.close();
					// 完整性校验：Content-Length 已知时实际字节必须一致，截断/残缺即判失败重下，避免残缺 zip 进入解压
					if (total > 0 && got != total) {
						fo.close(); out.delete();
						#<日志工具.记录>("详情下载残缺：" + #本地路径 + " 期望=" + total + " 实际=" + got);
						return false;
					}
					ok = true;
				}
				c.disconnect();
				break;
			}
			fo.close();
			if (!ok) { out.delete(); return false; }
			return true;
		} catch (Throwable t) {
			#<日志工具.记录>("详情窗口 下载文件：" + t.toString());
			return false;
		}
		@end
	结束 方法

	// ===== 分卷下载：逐卷下载到临时目录，全部成功后按序合并为完整 zip；响应取消 =====
	方法 下载合并分卷(队列地址 : 文本, 母目录 : 文本, 合并路径 : 文本, 超时毫秒 : 整数) : 逻辑型
		变量 卷地址表 : 文本集合
		变量 卷原始 : 文本[] = 队列地址.分割文本(";")
		循环(卷原始 -> 卷单)
			变量 卷净 : 文本 = 卷单.删首尾空()
			如果 卷净.为空() == 假 则
				卷地址表.添加成员(卷净)
			结束 如果
		结束 循环
		变量 总卷 : 整数 = 卷地址表.长度
		变量 临时目录 : 文本 = 母目录 + "/.vpd_detail_" + 下载辅助.时间戳()
		下载辅助.清理目录树(临时目录)
		文件操作.创建目录(临时目录)
		变量 卷号 : 整数
		循环(卷号, 0, 总卷)
			变量 卷文件 : 文本 = 临时目录 + "/pack.part" + 下载辅助.补零(卷号 + 1)
			变量 卷成功 : 逻辑型 = 假
			变量 尝试 : 整数
			循环(尝试, 1, 取重试次数())
				如果 卷成功 == 假 则
					如果 文件操作.文件是否存在(卷文件) 则
						文件操作.删除文件(卷文件)
					结束 如果
					卷成功 = 下载文件带UA(卷地址表[卷号], 卷文件, 超时毫秒, 真)
					如果 卷成功 且 下载辅助.文件非空(卷文件) == 假 则
						卷成功 = 假
					结束 如果
				结束 如果
			结束 循环
			如果 卷成功 == 假 则
				日志工具.记录("分卷下载失败：第 " + (卷号 + 1) + " 卷 / 共 " + 总卷 + " 卷")
				下载辅助.清理目录树(临时目录)
				返回 假
			结束 如果
			变量 当前卷 : 整数 = 卷号 + 1
			更新遮罩进度(详情包名 + "　·　" + 当前卷 + "/" + 总卷 + " 卷")
		结束 循环
		变量 合并成功 : 逻辑型 = 下载辅助.合并分卷文件(临时目录, 总卷, 合并路径)
		下载辅助.清理目录树(临时目录)
		如果 合并成功 == 假 或 下载辅助.文件非空(合并路径) == 假 则
			返回 假
		结束 如果
		返回 真
	结束 方法

结束 类
