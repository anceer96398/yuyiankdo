/*
	语音包替换器 v4.5 —— 权限与日志窗口 · 深色暗夜 UI
	- 权限：Shizuku / Root / 所有文件访问 三项状态摘要，一键授权或打开 Shizuku 管理器。
	- 日志：读最近 30 行，支持刷新、清空、查看全文、导出到 export。
	从主页面侧滑栏进入。
*/

@外部依赖库("api-13.1.5.aar")
@外部依赖库("provider-13.1.5.aar")
@外部依赖库("aidl-13.1.5.aar")
@外部依赖库("shared-13.1.5.aar")
类 权限日志窗口 : 窗口

	变量 需请求授权 : 逻辑型 = 假

	@布局配置([[根布局=真,宽度=-1,高度=-1]])
	变量 空布局根 : 空布局
	@布局配置([[父布局=空布局根,宽度=-1,高度=-1]])
	变量 滚动布局1 : 滚动布局
	@布局配置([[父布局=滚动布局1,宽度=-1,高度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局1 : 线性布局
	@布局配置([[父布局=线性布局1,宽度=-1,纵向布局=假,@下外边距="4dp"]])
	变量 线性布局顶栏 : 线性布局
	@布局配置([[父布局=线性布局顶栏,宽度="40dp",高度=-1]])
	变量 按钮_返回 : 按钮
	@布局配置([[父布局=线性布局顶栏,宽度=0,高度=-1]])
	变量 文本框1 : 文本框
	@布局配置([[父布局=线性布局顶栏,宽度="40dp",高度=-1]])
	变量 布局_顶栏占位 : 线性布局
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="6dp"]])
	变量 卡片1 : 线性布局
	@布局配置([[父布局=卡片1,宽度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局2 : 线性布局
	@布局配置([[父布局=线性布局2,宽度=-1]])
	变量 文本框2 : 文本框
	@布局配置([[父布局=线性布局2,宽度=-1,@上外边距="8dp"]])
	变量 文本框3 : 文本框
	@布局配置([[父布局=线性布局2,宽度=-1,@上外边距="10dp"]])
	变量 按钮_权限 : 按钮
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="6dp"]])
	变量 卡片2 : 线性布局
	@布局配置([[父布局=卡片2,宽度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局3 : 线性布局
	@布局配置([[父布局=线性布局3,宽度=-1]])
	变量 文本框4 : 文本框
	@布局配置([[父布局=线性布局3,宽度=-1,@上外边距="6dp"]])
	变量 文本框5 : 文本框
	@布局配置([[父布局=线性布局3,宽度=-1,@上外边距="8dp"]])
	变量 按钮_刷新 : 按钮
	@布局配置([[父布局=线性布局3,宽度=-1,@上外边距="6dp"]])
	变量 按钮_清空 : 按钮
	@布局配置([[父布局=线性布局3,宽度=-1,@上外边距="6dp"]])
	变量 按钮_全部 : 按钮
	@布局配置([[父布局=线性布局3,宽度=-1,@上外边距="6dp"]])
	变量 按钮_导出 : 按钮
	@布局配置([[父布局=线性布局1,宽度=-1,@上外边距="6dp"]])
	变量 文本框6 : 文本框

	事件 权限日志窗口 : 创建完毕()
		日志工具.记录("进入权限与日志页")
		共享数据.初始化(本对象, "语音包替换器")

		本对象.状态栏颜色 = -15592682
		本对象.导航栏颜色 = -15592682
		本对象.状态栏字体黑色 = 假
		本对象.显示标题栏 = 假

		空布局根.背景颜色 = -15592682
		滚动布局1.完全显示 = 真
		滚动布局1.背景颜色 = -15592682

		按钮_返回.背景颜色 = -15592682
		按钮_返回.字体颜色 = -854793
		按钮_返回.字体大小 = 20
		按钮_返回.内边距DP = 0
		按钮_返回.对齐方式 = 对齐方式.居中
		按钮_返回.内容 = "‹"
		线性布局1.权重(文本框1, 1.0)
		文本框1.字体大小 = 18
		文本框1.粗体 = 真
		文本框1.字体颜色 = -854793
		文本框1.对齐方式 = 对齐方式.居中
		文本框1.内容 = 语言工具.文案(语言工具.文案("权限与日志", "權限與日誌", "Permissions & Logs", "権限とログ", "Разрешения и журнал", "Permissões e logs", "اجازتیں اور لاگ"), "權限與日誌", "Permissions & Logs", "権限とログ", "Разрешения и журнал", "Permissões e logs", "اجازتیں اور لاگ")

		文本框2.字体大小 = 12
		文本框2.字体颜色 = -9735552
		文本框2.内容 = 语言工具.文案(语言工具.文案("权限状态", "權限狀態", "Permission status", "権限状態", "Статус разрешений", "Status das permissões", "اجازتوں کی حالت"), "權限狀態", "Permission status", "権限状態", "Статус разрешений", "Status das permissões", "اجازتوں کی حالت")
		文本框3.字体颜色 = -1643792
		文本框3.字体大小 = 13
		文本框3.行距 = 1
		文本框3.最大显示行数 = 8
		按钮_权限.背景颜色 = -14013132
		按钮_权限.字体颜色 = -1644050
		按钮_权限.字体大小 = 13
		按钮_权限.内边距DP = 10
		按钮_权限.对齐方式 = 对齐方式.居中
		按钮_权限.内容 = 语言工具.文案(语言工具.文案("刷新权限状态", "重新整理權限狀態", "Refresh permissions", "権限を更新", "Обновить разрешения", "Atualizar permissões", "اجازتیں تازہ کریں"), "重新整理權限狀態", "Refresh permissions", "権限を更新", "Обновить разрешения", "Atualizar permissões", "اجازتیں تازہ کریں")

		文本框4.字体大小 = 12
		文本框4.字体颜色 = -9735552
		文本框4.内容 = 语言工具.文案(语言工具.文案("应用日志（最近 30 行）", "應用日誌（最近 30 行）", "App log (last 30 lines)", "アプリログ（最新 30 行）", "Журнал (последние 30 строк)", "Log do app (últimas 30 linhas)", "ایپ لاگ (آخری 30 سطریں)"), "應用日誌（最近 30 行）", "App log (last 30 lines)", "アプリログ（最新 30 行）", "Журнал (последние 30 строк)", "Log do app (últimas 30 linhas)", "ایپ لاگ (آخری 30 سطریں)")
		文本框5.字体颜色 = -9735552
		文本框5.字体大小 = 12
		文本框5.行距 = 1
		文本框5.最大显示行数 = 25
		文本框5.内容 = 语言工具.文案(语言工具.文案("（暂无日志）", "（暫無日誌）", "(no log yet)", "（ログなし）", "(журнала пока нет)", "(sem log)", "(ابھی کوئی لاگ نہیں)"), "（暫無日誌）", "(no log yet)", "（ログなし）", "(журнала пока нет)", "(sem log)", "(ابھی کوئی لاگ نہیں)")
		按钮_刷新.背景颜色 = -14013132
		按钮_刷新.字体颜色 = -1644050
		按钮_刷新.字体大小 = 13
		按钮_刷新.内边距DP = 9
		按钮_刷新.对齐方式 = 对齐方式.居中
		按钮_刷新.内容 = 语言工具.文案(语言工具.文案("刷新日志", "重新整理日誌", "Refresh log", "ログを更新", "Обновить журнал", "Atualizar log", "لاگ تازہ کریں"), "重新整理日誌", "Refresh log", "ログを更新", "Обновить журнал", "Atualizar log", "لاگ تازہ کریں")
		按钮_清空.背景颜色 = -14013132
		按钮_清空.字体颜色 = -1644050
		按钮_清空.字体大小 = 13
		按钮_清空.内边距DP = 9
		按钮_清空.对齐方式 = 对齐方式.居中
		按钮_清空.内容 = 语言工具.文案(语言工具.文案("清空日志", "清空日誌", "Clear log", "ログを消去", "Очистить журнал", "Limpar log", "لاگ صاف کریں"), "清空日誌", "Clear log", "ログを消去", "Очистить журнал", "Limpar log", "لاگ صاف کریں")
		按钮_全部.背景颜色 = -14013132
		按钮_全部.字体颜色 = -1644050
		按钮_全部.字体大小 = 13
		按钮_全部.内边距DP = 9
		按钮_全部.对齐方式 = 对齐方式.居中
		按钮_全部.内容 = 语言工具.文案(语言工具.文案("查看全部日志", "檢視全部日誌", "View full log", "すべてのログ", "Весь журнал", "Ver log completo", "پورا لاگ دیکھیں"), "檢視全部日誌", "View full log", "すべてのログ", "Весь журнал", "Ver log completo", "پورا لاگ دیکھیں")
		按钮_导出.背景颜色 = -14013132
		按钮_导出.字体颜色 = -1644050
		按钮_导出.字体大小 = 13
		按钮_导出.内边距DP = 9
		按钮_导出.对齐方式 = 对齐方式.居中
		按钮_导出.内容 = 语言工具.文案(语言工具.文案("导出日志到 export", "匯出日誌到 export", "Export log to export", "ログを export に出力", "Экспорт журнала в export", "Exportar log para export", "لاگ export میں محفوظ کریں"), "匯出日誌到 export", "Export log to export", "ログを export に出力", "Экспорт журнала в export", "Exportar log para export", "لاگ export میں محفوظ کریں")

		文本框6.字体颜色 = -4603700
		文本框6.字体大小 = 12
		文本框6.对齐方式 = 对齐方式.居中
		文本框6.内容 = ""

		订阅事件()
		挂圆角按钮()
		刷新权限状态()
		刷新日志()
	结束 事件

	事件 按钮_返回:被单击()
		关闭窗口()
	结束 事件

	// ===== Shizuku 状态判定 =====
	方法 Shizuku是否安装() : 逻辑型
		@code
		try {
			this.getPackageManager().getPackageInfo("moe.shizuku.privileged.api", 0);
			return true;
		} catch (android.content.pm.PackageManager.NameNotFoundException e) {
			return false;
		} catch (Throwable t) {
			#<日志工具.记录>("权限日志窗口.t 异常：" + t.toString());
			return false;
		}
		@end
	结束 方法

	方法 Shizuku服务已连接() : 逻辑型
		@code
		try {
			return rikka.shizuku.Shizuku.getBinder() != null;
		} catch (Throwable t) {
			#<日志工具.记录>("权限日志窗口.t 异常：" + t.toString()); return false; }
		@end
	结束 方法

	方法 Shizuku已授权() : 逻辑型
		@code
		try {
			if (rikka.shizuku.Shizuku.isPreV11()) return false;
			return rikka.shizuku.Shizuku.checkSelfPermission() == android.content.pm.PackageManager.PERMISSION_GRANTED;
		} catch (Throwable t) {
			#<日志工具.记录>("权限日志窗口.t 异常：" + t.toString()); return false; }
		@end
	结束 方法

	方法 请求Shizuku授权()
		@code
		try {
			if (!rikka.shizuku.Shizuku.isPreV11()) {
				rikka.shizuku.Shizuku.requestPermission(1001);
			}
		} catch (Throwable t) { android.util.Log.e("VoicePackPermLog", t.toString()); #<日志工具.记录>("VoicePackPermLog：" + t.toString()); }
		@end
	结束 方法

	方法 走新存储模型() : 逻辑型
		@code
		try {
			return android.os.Build.VERSION.SDK_INT >= 30 && this.getApplicationInfo().targetSdkVersion >= 30;
		} catch (Throwable t) {
			#<日志工具.记录>("权限日志窗口.t 异常：" + t.toString()); return false; }
		@end
	结束 方法

	方法 所有文件已授权() : 逻辑型
		@code
		try {
			if (android.os.Build.VERSION.SDK_INT < 30 || this.getApplicationInfo().targetSdkVersion < 30) {
				return true;
			}
			return android.os.Environment.isExternalStorageManager();
		} catch (Throwable t) {
			#<日志工具.记录>("权限日志窗口.t 异常：" + t.toString()); return true; }
		@end
	结束 方法

	方法 刷新权限状态()
		变量 行1 : 文本 = ""
		如果 Shizuku是否安装() 则
			如果 Shizuku服务已连接() == 假 则
				行1 = 语言工具.文案("Shizuku：已安装，服务未连接（请在 Shizuku 管理器激活服务后重进本页）", "Shizuku：已安裝，服務未連線（請在 Shizuku 管理器啟用服務後重進本頁）", "Shizuku: installed, service not connected (activate the service in Shizuku Manager, then re-enter this page)", "Shizuku：インストール済み、サービス未接続（Shizuku マネージャーでサービスを有効にしてから再度開いてください）", "Shizuku: установлен, служба не подключена (активируйте службу в Shizuku Manager и откройте страницу снова)", "Shizuku: instalado, serviço não conectado (ative o serviço no Shizuku Manager e reabra esta página)", "Shizuku: نصب ہے، سروس منسلک نہیں (Shizuku مینیجر میں سروس فعال کر کے یہ صفحہ دوبارہ کھولیں)")
				按钮_权限.内容 = 语言工具.文案("打开 Shizuku 管理器", "開啟 Shizuku 管理器", "Open Shizuku Manager", "Shizuku マネージャーを開く", "Открыть Shizuku Manager", "Abrir o Shizuku Manager", "Shizuku مینیجر کھولیں")
			否则
				如果 Shizuku已授权() 则
					行1 = 语言工具.文案("Shizuku：已授权", "Shizuku：已授權", "Shizuku: authorized", "Shizuku：許可済み", "Shizuku: доступ разрешён", "Shizuku: autorizado", "Shizuku: اجازت دی گئی")
					按钮_权限.内容 = 语言工具.文案("打开 Shizuku 管理器", "開啟 Shizuku 管理器", "Open Shizuku Manager", "Shizuku マネージャーを開く", "Открыть Shizuku Manager", "Abrir o Shizuku Manager", "Shizuku مینیجر کھولیں")
				否则
					行1 = 语言工具.文案("Shizuku：已安装，未授权", "Shizuku：已安裝，未授權", "Shizuku: installed, not authorized", "Shizuku：インストール済み、未許可", "Shizuku: установлен, нет разрешения", "Shizuku: instalado, não autorizado", "Shizuku: نصب ہے، اجازت نہیں")
					按钮_权限.内容 = 语言工具.文案("请求 Shizuku 授权", "請求 Shizuku 授權", "Request Shizuku permission", "Shizuku の許可を要求", "Запросить разрешение Shizuku", "Solicitar permissão do Shizuku", "Shizuku اجازت طلب کریں")
				结束 如果
			结束 如果
		否则
			行1 = 语言工具.文案("Shizuku：未安装（需先安装并在 Shizuku 中激活服务）", "Shizuku：未安裝（需先安裝並在 Shizuku 中啟用服務）", "Shizuku: not installed (install it and activate the service first)", "Shizuku：未インストール（先にインストールしてサービスを有効にしてください）", "Shizuku: не установлен (установите и активируйте службу)", "Shizuku: não instalado (instale e ative o serviço)", "Shizuku: نصب نہیں (پہلے نصب کریں اور سروس فعال کریں)")
			按钮_权限.内容 = 语言工具.文案("打开 Shizuku 管理器", "開啟 Shizuku 管理器", "Open Shizuku Manager", "Shizuku マネージャーを開く", "Открыть Shizuku Manager", "Abrir o Shizuku Manager", "Shizuku مینیجر کھولیں")
		结束 如果
		变量 行2 : 文本 = ""
		如果 ROOT操作.是否ROOT() 则
			行2 = 语言工具.文案("Root：可用", "Root：可用", "Root: available", "Root：利用可能", "Root: доступен", "Root: disponível", "Root: دستیاب")
		否则
			行2 = 语言工具.文案("Root：不可用", "Root：不可用", "Root: unavailable", "Root：利用不可", "Root: недоступен", "Root: indisponível", "Root: دستیاب نہیں")
		结束 如果
		变量 行3 : 文本 = ""
		如果 走新存储模型() 则
			如果 所有文件已授权() 则
				行3 = 语言工具.文案("所有文件访问：已授权", "所有檔案存取：已授權", "All files access: granted", "全ファイルアクセス：許可済み", "Доступ ко всем файлам: разрешён", "Acesso a todos os arquivos: concedido", "تمام فائلوں تک رسائی: دی گئی")
			否则
				行3 = 语言工具.文案("所有文件访问：未授权（在系统设置-应用-权限中开启）", "所有檔案存取：未授權（在系統設定－應用程式－權限中開啟）", "All files access: not granted (enable it in Settings - Apps - Permissions)", "全ファイルアクセス：未許可（設定－アプリ－権限で有効にしてください）", "Доступ ко всем файлам: нет (включите в Настройки - Приложения - Разрешения)", "Acesso a todos os arquivos: não concedido (ative em Configurações - Apps - Permissões)", "تمام فائلوں تک رسائی: نہیں (ترتیبات - ایپس - اجازتیں میں فعال کریں)")
			结束 如果
		否则
			行3 = 语言工具.文案("存储：旧模型模式（旧版存储权限即可）", "儲存：舊模型模式（舊版儲存權限即可）", "Storage: legacy model (old storage permission is enough)", "ストレージ：旧モデル（従来のストレージ権限で可）", "Хранилище: старая модель (достаточно старого разрешения)", "Armazenamento: modelo antigo (basta a permissão antiga)", "اسٹوریج: پرانا ماڈل (پرانی اسٹوریج اجازت کافی ہے)")
		结束 如果
		文本框3.内容 = 行1 + "\n" + 行2 + "\n" + 行3
		日志工具.记录("权限状态：" + 行1 + " / " + 行2 + " / " + 行3)
	结束 方法

	方法 打开Shizuku管理器()
		如果 Shizuku是否安装() == 假 则
			文本框6.内容 = 语言工具.文案("未检测到 Shizuku，请先安装 Shizuku 管理器", "未偵測到 Shizuku，請先安裝 Shizuku 管理器", "Shizuku not found. Install Shizuku Manager first.", "Shizuku が見つかりません。先に Shizuku マネージャーをインストールしてください。", "Shizuku не найден. Сначала установите Shizuku Manager.", "Shizuku não encontrado. Instale o Shizuku Manager primeiro.", "Shizuku نہیں ملا، پہلے Shizuku مینیجر نصب کریں")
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

	事件 按钮_权限:被单击()
		日志工具.记录("点击权限操作：" + 按钮_权限.内容)
		如果 按钮_权限.内容 == 语言工具.文案("请求 Shizuku 授权", "請求 Shizuku 授權", "Request Shizuku permission", "Shizuku の許可を要求", "Запросить разрешение Shizuku", "Solicitar permissão do Shizuku", "Shizuku اجازت طلب کریں") 则
			请求Shizuku授权()
			文本框6.内容 = 语言工具.文案("已发起授权请求，请在 Shizuku 弹窗中允许", "已發起授權請求，請在 Shizuku 彈窗中允許", "Permission request sent. Allow it in the Shizuku dialog.", "許可要求を送信しました。Shizuku のダイアログで許可してください。", "Запрос отправлен. Разрешите его в диалоге Shizuku.", "Pedido enviado. Permita na janela do Shizuku.", "اجازت کی درخواست بھیج دی گئی، Shizuku ڈائیلاگ میں اجازت دیں")
		否则
			打开Shizuku管理器()
		结束 如果
		刷新权限状态()
	结束 事件

	// ===== 日志 =====
	方法 刷新日志()
		文本框5.内容 = 日志工具.读最近(30)
	结束 方法

	事件 按钮_刷新:被单击()
		刷新日志()
		文本框6.内容 = 语言工具.文案("日志已刷新", "日誌已重新整理", "Log refreshed", "ログを更新しました", "Журнал обновлён", "Log atualizado", "لاگ تازہ ہو گیا")
	结束 事件

	事件 按钮_清空:被单击()
		日志工具.记录("点击清空日志")
		@code
		final android.app.Activity act = this;
		android.app.AlertDialog.Builder bb = new android.app.AlertDialog.Builder(act)
			.setTitle(#<语言工具.文案>("清空日志", "清空日誌", "Clear log", "ログを消去", "Очистить журнал", "Limpar log", "لاگ صاف کریں"))
			.setMessage(#<语言工具.文案>("确定删除全部日志吗？删除后无法恢复，已导出的文件不受影响。", "確定刪除全部日誌嗎？刪除後無法復原，已匯出的檔案不受影響。", "Delete the entire log? This cannot be undone; exported files are unaffected.", "すべてのログを削除しますか？元に戻せません。書き出し済みファイルは影響を受けません。", "Удалить весь журнал? Отменить нельзя; экспортированные файлы не пострадают.", "Excluir todo o log? Não pode ser desfeito; arquivos exportados não são afetados.", "پورا لاگ حذف کریں؟ واپس نہیں ہو سکتا؛ محفوظ شدہ فائلیں متاثر نہیں ہوں گی۔"))
			.setPositiveButton(#<语言工具.文案>("清空", "清空", "Clear", "消去", "Очистить", "Limpar", "صاف کریں"), new android.content.DialogInterface.OnClickListener() {
				public void onClick(android.content.DialogInterface d, int w) {
					try {
						java.io.File f = new java.io.File("/storage/emulated/0/VoicePackReplacer/logs/app.log");
						if (f.exists()) f.delete();
					} catch (Exception e) {
						#<日志工具.记录>("权限日志窗口.t 异常：" + e.toString()); }
					final android.widget.TextView tv = (android.widget.TextView) #文本框5.getView();
					act.runOnUiThread(new Runnable() {
						public void run() { if (tv != null) tv.setText(#<语言工具.文案>("（日志已清空）", "（日誌已清空）", "(log cleared)", "（ログを消去しました）", "(журнал очищён)", "(log limpo)", "(لاگ صاف ہو گیا)")); }
					});
				}
			})
			.setNegativeButton(#<语言工具.文案>("取消", "取消", "Cancel", "キャンセル", "Отмена", "Cancelar", "منسوخ"), null)
			;
		#<弹窗辅助.暗色化>(bb.show());
		@end
	结束 事件

	事件 按钮_全部:被单击()
		变量 全文 : 文本 = 日志工具.读最近(100000)
		@code
		final android.app.Activity act = this;
		String all = #全文;
		android.widget.TextView tv = new android.widget.TextView(act);
		tv.setText(all);
		tv.setTextSize(11);
		tv.setPadding(24, 24, 24, 24);
		tv.setTextColor(0xFFB0B7C3);
		android.widget.ScrollView sv = new android.widget.ScrollView(act);
		sv.addView(tv);
		android.app.AlertDialog.Builder bb2 = new android.app.AlertDialog.Builder(act)
			.setTitle(#<语言工具.文案>("全部日志", "全部日誌", "Full log", "すべてのログ", "Весь журнал", "Log completo", "پورا لاگ"))
			.setView(sv)
			.setPositiveButton(#<语言工具.文案>("关闭", "關閉", "Close", "閉じる", "Закрыть", "Fechar", "بند کریں"), null)
			;
		#<弹窗辅助.暗色化>(bb2.show());
		@end
	结束 事件

	事件 按钮_导出:被单击()
		变量 导出目录 : 文本 = "/storage/emulated/0/VoicePackReplacer/export"
		变量 路径 : 文本 = 日志工具.导出到(导出目录)
		如果 路径.为空() 则
			文本框6.内容 = 语言工具.文案("导出失败：暂无日志或目录不可写", "匯出失敗：暫無日誌或目錄不可寫", "Export failed: no log or folder not writable", "書き出し失敗：ログなし、または書き込み不可", "Экспорт не удался: нет журнала или папка недоступна для записи", "Falha ao exportar: sem log ou pasta sem escrita", "برآمد ناکام: لاگ نہیں یا فولڈر میں تحریر نہیں")
		否则
			文本框6.内容 = 语言工具.文案("已导出到：", "已匯出到：", "Exported to: ", "書き出し先：", "Экспортировано: ", "Exportado para: ", "برآمد ہوا: ") + 路径
		结束 如果
	结束 事件
	// ===== 按钮圆角背景：返回幽灵底 / 次灰，圆角 12dp =====
	方法 挂圆角按钮()
		@code
		float r = #<像素操作.DP到PX>(12);
		android.view.View[] btns = {
			#按钮_返回.getView(), #按钮_权限.getView(), #按钮_刷新.getView(),
			#按钮_清空.getView(), #按钮_全部.getView(), #按钮_导出.getView()
		};
		int[] colors = { -15592682, -14013132, -14013132, -14013132, -14013132, -14013132 };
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
