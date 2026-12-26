/*
	语音包替换器 v4.5 —— 自检守护服务
	- 常驻前台通知 + 每 4 秒检测《战争雷霆》是否启动
	- 检测到启动：先把 backup 里最近一批原文件还原回游戏目录，让游戏自检看到原版
	- 检测方式双通道：Shizuku/Root 查进程（准）→ 使用情况访问（需授权）兜底
	- 还原动作走普通 File API（targetSdk 28 + 所有文件访问，实测可写）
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
@附加权限("android.permission.PACKAGE_USAGE_STATS")
@附加权限("android.permission.FOREGROUND_SERVICE")
类 自检守护 : 服务

	变量 运行中 : 逻辑型 = 假
	变量 本轮已还原批次 : 文本 = ""
	变量 备份根目录 : 文本 = "/storage/emulated/0/VoicePackReplacer/backup"
	变量 默认目标目录 : 文本 = "/storage/emulated/0/Android/data/com.gaijingames.wtm/files/sound"
	变量 游戏包名 : 文本 = "com.gaijingames.wtm"

	事件 自检守护 : 创建完毕()
		共享数据.初始化(本对象, "语音包替换器")
		启动前台通知()
		日志工具.记录("守护服务启动")
		启动监控()
	结束 事件

	事件 自检守护 : 被启动(数据 : 启动信息)
		如果 运行中 == 假 则
			启动监控()
		结束 如果
	结束 事件

	事件 自检守护 : 被销毁()
		运行中 = 假
		日志工具.记录("守护服务停止")
	结束 事件

	// ===== 前台通知：Android 8+ 必须有常驻通知才不会被系统掐断 =====
	方法 启动前台通知()
		@code
		try {
			String channel = "voicepack_guard";
			android.app.NotificationManager nm = (android.app.NotificationManager) getSystemService("notification");
			if (android.os.Build.VERSION.SDK_INT >= 26) {
				android.app.NotificationChannel ch = new android.app.NotificationChannel(channel, "语音包守护", android.app.NotificationManager.IMPORTANCE_LOW);
				ch.setShowBadge(false);
				nm.createNotificationChannel(ch);
			}
			android.app.Notification.Builder b = new android.app.Notification.Builder(this, channel)
				.setSmallIcon(getApplicationInfo().icon)
				.setContentTitle(#<语言工具.文案>("语音包守护", "語音包守護", "Pack guard", "パック監視", "Защита пакетов", "Proteção de pacotes", "پیک گارڈ"))
				.setContentText("正在待命……")
				.setOngoing(true);
			startForeground(2001, b.build());
		} catch (Throwable t) { android.util.Log.e("VoicePackGuard", t.toString()); #<日志工具.记录>("VoicePackGuard：" + t.toString()); }
		@end
	结束 方法

	// ===== 更新通知状态：待命 / 已还原 =====
	方法 更新通知(状态文本 : 文本)
		@code
		try {
			android.app.NotificationManager nm = (android.app.NotificationManager) getSystemService("notification");
			android.app.Notification.Builder b = new android.app.Notification.Builder(this, "voicepack_guard")
				.setSmallIcon(getApplicationInfo().icon)
				.setContentTitle(#<语言工具.文案>("语音包守护", "語音包守護", "Pack guard", "パック監視", "Защита пакетов", "Proteção de pacotes", "پیک گارڈ"))
				.setContentText(#状态文本)
				.setOngoing(true);
			nm.notify(2001, b.build());
		} catch (Throwable t) { android.util.Log.e("VoicePackGuard", t.toString()); #<日志工具.记录>("VoicePackGuard：" + t.toString()); }
		@end
	结束 方法

	// ===== 监控线程：4 秒一轮 =====
	方法 启动监控()
		运行中 = 真
		流程处理.提交到新线程运行()
			容错处理()
			循环(轮次, 0, 2000000)
				如果 运行中 == 假 则
					返回
				结束 如果
				如果 共享数据.取文本("守护开关", "假") != "真" 则
					返回
				结束 如果
				变量 在跑 : 逻辑型 = 游戏在运行()
				如果 在跑 则
					变量 当前批次 : 文本 = 取最近备份()
					如果 当前批次.为空() == 假 且 当前批次 != 本轮已还原批次 则
						本轮已还原批次 = 当前批次
						执行还原原文件()
					结束 如果
				否则
					如果 本轮已还原批次.为空() == 假 则
						日志工具.记录("游戏已退出，守护回到待命")
					结束 如果
					本轮已还原批次 = ""
				结束 如果
				安卓线程.延时(4000)
			结束 循环
			结束容错()
		结束提交到新线程()
	结束 方法

	// ===== 双通道检测：Shizuku/Root 查进程优先，使用情况访问兜底 =====
	方法 游戏在运行() : 逻辑型
		@code
		try {
			final String gpkg = #游戏包名;
			if (rikka.shizuku.Shizuku.getBinder() != null) {
				moe.shizuku.server.IShizukuService svc2 = moe.shizuku.server.IShizukuService.Stub.asInterface(rikka.shizuku.Shizuku.getBinder());
				String[] argv = {"sh", "-c", "ps -A"};
				final moe.shizuku.server.IRemoteProcess p = svc2.newProcess(argv, null, null);
				if (p != null) {
					final StringBuilder pout = new StringBuilder();
					final StringBuilder perr = new StringBuilder();
					try {
						Thread et = new Thread(new Runnable() {
							public void run() {
								try {
									android.os.ParcelFileDescriptor ep = p.getErrorStream();
									if (ep != null) {
										java.io.FileInputStream fe = new java.io.FileInputStream(ep.getFileDescriptor());
										byte[] b = new byte[2048];
										int m;
										while ((m = fe.read(b)) > 0) perr.append(new String(b, 0, m, "UTF-8"));
									}
								} catch (Throwable ignore2) { }
							}
						});
						et.start();
						android.os.ParcelFileDescriptor op = p.getInputStream();
						if (op != null) {
							java.io.FileInputStream fis = new java.io.FileInputStream(op.getFileDescriptor());
							byte[] buf = new byte[4096];
							int n;
							while ((n = fis.read(buf)) > 0) pout.append(new String(buf, 0, n, "UTF-8"));
						}
						final boolean[] done = {false};
						Thread wt = new Thread(new Runnable() {
							public void run() { try { p.waitFor(); done[0] = true; } catch (Throwable ignore3) { } }
						});
						wt.start();
						wt.join(5000);
						et.join(500);
						if (pout.indexOf(gpkg) >= 0) return true;
					} finally {
						try { p.destroy(); } catch (Throwable ignore4) { }
					}
				}
			}
		} catch (Throwable t) { android.util.Log.e("VoicePackGuard", t.toString()); #<日志工具.记录>("VoicePackGuard：" + t.toString()); }
		try {
			android.app.usage.UsageStatsManager usm = (android.app.usage.UsageStatsManager) getSystemService("usagestats");
			long now = System.currentTimeMillis();
			android.app.usage.UsageEvents ue = usm.queryEvents(now - 8000, now);
			android.app.usage.UsageEvents.Event e = new android.app.usage.UsageEvents.Event();
			while (ue.hasNextEvent()) {
				ue.getNextEvent(e);
				if (e.getEventType() == android.app.usage.UsageEvents.Event.MOVE_TO_FOREGROUND
					&& #游戏包名.equals(e.getPackageName())) return true;
			}
		} catch (Throwable t) { android.util.Log.e("VoicePackGuard", t.toString()); #<日志工具.记录>("VoicePackGuard：" + t.toString()); }
		@end
		返回 假
	结束 方法

	// ===== 还原：取 backup 下名字最大（最新）的批次，逐个写回游戏目录 =====
	方法 执行还原原文件()
		变量 批次 : 文本 = 取最近备份()
		如果 批次.为空() 则
			日志工具.记录("检测到游戏启动，但没有可用备份，跳过还原")
			返回
		结束 如果
		变量 目标目录 : 文本 = 取生效目标目录()
		如果 文件操作.是否为目录(目标目录) == 假 则
			文件操作.创建目录(目标目录)
		结束 如果
		变量 文件集 : 文本集合 = 文件操作.取子文件集合2(批次, 文件操作.文件排序_名称排序, 真)
		变量 成功数 : 整数 = 0
		变量 失败数 : 整数 = 0
		循环(文件集 -> 项)
			如果 文件操作.是否为目录(项) == 假 则
				变量 目标 : 文本 = 目标目录 + "/" + 文件操作.取文件名(项)
				如果 文件操作.复制文件(项, 目标) 则
					成功数 = 成功数 + 1
				否则
					失败数 = 失败数 + 1
				结束 如果
			结束 如果
		结束 循环
		日志工具.记录("检测到游戏启动，已还原原文件：成功 " + 成功数 + "，失败 " + 失败数 + "，来源 " + 文件操作.取文件名(批次))
		如果 失败数 == 0 则
			变量 _S3 : 文本 = 语言工具.文案("已还原原文件，游戏运行中", "已還原原檔案，遊戲執行中", "Original files restored while the game runs", "ゲーム実行中に元ファイルを復元しました", "Оригиналы восстановлены, игра запущена", "Arquivos originais restaurados com o jogo aberto", "اصل فائلیں بحال، گیم چل رہی ہے")
			更新通知(_S3)
		否则
			变量 _S4 : 文本 = 语言工具.文案("已还原 ", "已還原 ", "Restored ", "復元 ", "Восстановлено ", "Restaurado ", "بحال ")
			变量 _S5 : 文本 = 语言工具.文案(" 个，失败 ", " 個，失敗 ", ", failed ", " 件、失敗 ", ", ошибок ", ", falhas ", "، ناکام ")
			变量 _S6 : 文本 = 语言工具.文案(" 个", " 個", " files", " 件", " файлов", " arquivos", " فائلیں")
			更新通知(_S4 + 成功数 + _S5 + 失败数 + _S6)
		结束 如果
	结束 方法

	方法 取最近备份() : 文本
		如果 文件操作.是否为目录(备份根目录) == 假 则
			返回 ""
		结束 如果
		变量 目录集 : 文本集合 = 文件操作.取子文件集合2(备份根目录, 文件操作.文件排序_名称排序, 真)
		循环(序号, 0, 目录集.长度)
			变量 目录 : 文本 = 目录集[目录集.长度 - 1 - 序号]
			如果 文件操作.是否为目录(目录) 则
				返回 目录
			结束 如果
		结束 循环
		返回 ""
	结束 方法

	方法 取生效目标目录() : 文本
		变量 已填 : 文本 = 共享数据.取文本("目标目录", "").删首尾空()
		如果 已填.为空() 则
			返回 默认目标目录
		结束 如果
		返回 已填
	结束 方法
结束 类
