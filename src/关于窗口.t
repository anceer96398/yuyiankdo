/*
	语音包替换器 v4 —— 关于窗口 · 深色暗夜 UI
	- 展示应用名称、版本、功能说明与免责声明。
	- 由主页面「关于本应用」按钮进入，返回关闭本窗口。
*/

类 关于窗口 : 窗口

	@code
	// 二次触底拦截计数（静态 Java 字段，匿名内部类内直接访问，避免成员翻译问题）
	public static int pullBlockCount = 0;
	@end

	@布局配置([[根布局=真,宽度=-1,高度=-1]])
	变量 滚动布局1 : 滚动布局
	@布局配置([[父布局=滚动布局1,宽度=-1,高度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局1 : 线性布局
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 文本框1 : 文本框
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="12dp"]])
	变量 卡片1 : 线性布局
	@布局配置([[父布局=卡片1,宽度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局2 : 线性布局
	@布局配置([[父布局=线性布局2,宽度=-1]])
	变量 文本框2 : 文本框
	@布局配置([[父布局=线性布局2,宽度=-1]])
	变量 文本框3 : 文本框
	@布局配置([[父布局=线性布局2,宽度=-1]])
	变量 文本框14 : 文本框
	@布局配置([[父布局=线性布局2,宽度=-1]])
	变量 文本框16 : 文本框
	@布局配置([[父布局=线性布局2,宽度=-1]])
	变量 文本框15 : 文本框
	@布局配置([[父布局=线性布局2,宽度=-1]])
	变量 文本框4 : 文本框
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="12dp"]])
	变量 卡片2 : 线性布局
	@布局配置([[父布局=卡片2,宽度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局3 : 线性布局
	@布局配置([[父布局=线性布局3,宽度=-1]])
	变量 文本框11 : 文本框
	@布局配置([[父布局=线性布局3,宽度=-1]])
	变量 文本框5 : 文本框
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="12dp"]])
	变量 卡片3 : 线性布局
	@布局配置([[父布局=卡片3,宽度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局4 : 线性布局
	@布局配置([[父布局=线性布局4,宽度=-1]])
	变量 文本框7 : 文本框
	@布局配置([[父布局=线性布局4,宽度=-1]])
	变量 文本框8 : 文本框
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="12dp"]])
	变量 卡片4 : 线性布局
	@布局配置([[父布局=卡片4,宽度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局5 : 线性布局
	@布局配置([[父布局=线性布局5,宽度=-1]])
	变量 文本框9 : 文本框
	@布局配置([[父布局=线性布局5,宽度=-1]])
	变量 文本框10 : 文本框
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="12dp"]])
	变量 卡片5 : 线性布局
	@布局配置([[父布局=卡片5,宽度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局6 : 线性布局
	@布局配置([[父布局=线性布局6,宽度=-1]])
	变量 文本框12 : 文本框
	@布局配置([[父布局=线性布局6,宽度=-1]])
	变量 文本框13 : 文本框
	@布局配置([[父布局=线性布局6,宽度=-1,@外边距="6dp"]])
	变量 按钮2 : 按钮
	@布局配置([[父布局=线性布局1,宽度=-1]])
	变量 按钮1 : 按钮
	@布局配置([[父布局=线性布局1,宽度=-1]])
	变量 文本框6 : 文本框

	事件 关于窗口 : 创建完毕()
		共享数据.初始化(本对象, "语音包替换器")
		日志工具.记录("打开关于页")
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
		文本框1.内容 = 语言工具.长文("关于", "關於", "About")

		文本框2.粗体 = 真
		文本框2.字体大小 = 18
		文本框2.字体颜色 = -854793
		文本框2.下内边距DP = 6
		文本框2.内容 = 语言工具.长文("语音包替换器", "語音包替換器", "Voicepack Replacer")
		文本框3.字体颜色 = -4603700
		文本框3.下内边距DP = 10
		文本框3.内容 = 语言工具.长文("版本 v6.7 · 公告弹窗改版、下载阻塞遮罩与界面精简", "版本 v6.7 · 公告彈窗改版、下載阻塞遮罩與介面精簡", "Version v6.7 · dialog refresh, blocking download overlay and UI cleanup")
		文本框14.字体颜色 = -4603700
		文本框14.下内边距DP = 4
		文本框14.内容 = 语言工具.长文("作者：Ance", "作者：Ance", "Author: Ance")
		文本框16.字体颜色 = -4603700
		文本框16.下内边距DP = 4
		文本框16.内容 = 语言工具.长文("技术支持：op", "技術支持：op", "Technical support: op")
		文本框15.字体颜色 = -4603700
		文本框15.下内边距DP = 10
		文本框15.内容 = 语言工具.长文("交流群：1138355572", "交流群：1138355572", "Community group: 1138355572")
		文本框4.字体颜色 = -1643792
		文本框4.行距 = 1
		文本框4.显示行数 = 10
		文本框4.内容 = 语言工具.长文("· 扫描语音包母目录，按语音包聚合列出，单击选中查看说明并试听\n· 选中包内 .mp3 可试听；.bank 文件按同名覆盖到游戏语音目录\n· 本地可批量导入已打包 zip（自动校验格式），或把零散 bank/mp3 归入同一个新包\n· 零散 bank/mp3 可填写包名与 TXT 说明后打包为 ZIP 导出分享\n· 在线拉取语音包清单，下载 zip 后自动解压到母目录，清单地址可自定义\n· 设置页可查看 Shizuku / Root / 文件访问授权状态；授权可用时经对应通道把 .bank 写入受保护的游戏目录", "· 掃描語音包母目錄，依語音包彙整列出，點選後檢視說明並試聽\n· 所選包內的 .mp3 可試聽；.bank 檔以同名覆蓋到遊戲語音目錄\n· 本機可批次匯入已打包 zip（自動驗證格式），或把零散 bank／mp3 歸入同一個新包\n· 零散 bank／mp3 可填寫包名與 TXT 說明後打包為 ZIP 匯出分享\n· 線上取得語音包清單，下載 zip 後自動解壓到母目錄，清單位址可自訂\n· 設定頁可檢視 Shizuku／Root／檔案存取授權狀態；授權可用時透過對應通道把 .bank 寫入受保護的遊戲目錄", "· Scans the pack source folder and groups packs by name; tap one to read its notes and preview\n· .mp3 in the selected pack can be previewed; .bank files overwrite the game voice folder by the same name\n· Import packaged zips in bulk locally (format validated), or gather loose bank/mp3 files into a new pack\n· Loose bank/mp3 files can be given a pack name and TXT notes, then packed into a ZIP to share\n· Pull an online pack manifest; downloads are unzipped into the source folder automatically, and the manifest URL is configurable\n· The settings page shows Shizuku / Root / file access status; when granted, .bank files are written into the protected game folder through that channel")

		文本框11.粗体 = 真
		文本框11.字体大小 = 16
		文本框11.字体颜色 = -854793
		文本框11.下内边距DP = 8
		文本框11.内容 = 语言工具.长文("免责与提示", "免責與提示", "Disclaimer")
		文本框5.字体颜色 = -1643792
		文本框5.行距 = 1
		文本框5.显示行数 = 7
		文本框5.内容 = 语言工具.长文("· 本工具仅供学习交流，语音包资源来源于网络，版权归原作者所有\n· 覆盖替换前可在设置页开启自动备份；关闭时为同名覆盖，请自行备份原文件\n· 部分游戏语音目录受系统权限限制，可能需要对应目录访问权限", "· 本工具僅供學習交流，語音包資源來自網路，版權歸原作者所有\n· 覆蓋替換前可在設定頁開啟自動備份；關閉時為同名覆蓋，請自行備份原檔案\n· 部分遊戲語音目錄受系統權限限制，可能需要對應目錄存取權限", "· For learning and exchange only. Pack resources come from the internet; copyright belongs to their authors\n· Enable auto backup in settings before overwriting; when off, files are overwritten by name, so back them up yourself\n· Some game voice folders are restricted by the system and may need folder access permission")

		文本框7.粗体 = 真
		文本框7.字体大小 = 16
		文本框7.字体颜色 = -854793
		文本框7.下内边距DP = 8
		文本框7.内容 = 语言工具.长文("在线清单地址 · 注意事项", "線上清單位址 · 注意事項", "Online manifest URL · Notes")
		文本框8.字体颜色 = -1643792
		文本框8.行距 = 1
		文本框8.显示行数 = 13
		文本框8.内容 = 语言工具.长文("· 清单地址须为公网可直接访问的纯文本链接，无需登录验证\n· 每行格式：名称|简介|版本|大小|下载地址；# 为注释行，空行忽略\n· 下载地址须为可直连的 zip 链接，避开需登录、防盗链或网页跳转\n· 仅填写你信任或自行维护的地址，第三方清单请自行甄别风险\n· 单个压缩包建议控制在托管平台免认证体积内（如直链 ≤10MB）\n· 下载解压、覆盖前确认来源可信，避免误替换原有文件", "· 清單位址須為公網可直接存取的純文字連結，無需登入驗證\n· 每行格式：名稱|簡介|版本|大小|下載位址；# 為註解行，空行忽略\n· 下載位址須為可直連的 zip 連結，避開需登入、防盜鏈或網頁跳轉\n· 僅填寫你信任或自行維護的位址，第三方清單請自行判斷風險\n· 單一壓縮檔建議控制在託管平台免驗證的容量內（如直鏈 ≤10MB）\n· 下載解壓、覆蓋前請確認來源可信，避免誤替換原有檔案", "· The manifest URL must be a public plain-text link that needs no login\n· Line format: name|intro|version|size|download URL; # starts a comment and blank lines are ignored\n· The download URL must be a direct zip link, avoiding logins, hotlink protection or page redirects\n· Only use URLs you trust or maintain yourself; judge third-party manifests at your own risk\n· Keep each archive within the hosting platform's no-auth size limit (e.g. direct link ≤10MB)\n· Verify the source before unzipping and overwriting to avoid replacing the wrong files")

		文本框9.粗体 = 真
		文本框9.字体大小 = 16
		文本框9.字体颜色 = -854793
		文本框9.下内边距DP = 8
		文本框9.内容 = 语言工具.长文("语音包开发者 · 分享你的作品", "語音包開發者 · 分享你的作品", "Pack developers · share your work")
		文本框10.字体颜色 = -1643792
		文本框10.行距 = 1
		文本框10.显示行数 = 9
		文本框10.内容 = 语言工具.长文("· 如果你是语音包开发者，可在 Gitee / GitHub 等公开仓库维护清单与语音包压缩包\n· 将清单链接填入设置页，即可通过本软件分享你的语音包作品\n· 分享本软件与你的清单链接，让更多人看到并使用你的作品\n· 请确保素材授权合规、版权清晰，不侵犯他人权益", "· 如果你是語音包開發者，可在 Gitee／GitHub 等公開倉庫維護清單與語音包壓縮檔\n· 將清單連結填入設定頁，即可透過本軟體分享你的語音包作品\n· 分享本軟體與你的清單連結，讓更多人看到並使用你的作品\n· 請確保素材授權合規、版權清晰，不侵犯他人權益", "· Pack developers can host manifests and archives in public repos such as Gitee / GitHub\n· Put the manifest link into the settings page to share your packs through this app\n· Share this app and your manifest link so more people can find and use your work\n· Make sure the materials are properly licensed and do not infringe on others' rights")

		文本框12.粗体 = 真
		文本框12.字体大小 = 16
		文本框12.字体颜色 = -854793
		文本框12.下内边距DP = 8
		文本框12.内容 = 语言工具.长文("开发者建库格式", "開發者建庫格式", "Developer pack format")
		文本框13.字体颜色 = -1643792
		文本框13.行距 = 1
		文本框13.显示行数 = 2
		文本框13.内容 = 语言工具.长文("· 面向语音包作者：清单格式、zip 结构与直链要求已内置在本应用", "· 給語音包作者：清單格式、zip 結構與直鏈要求已內建於本應用", "· For pack authors: manifest format, zip structure and direct-link rules are built into this app")
		按钮2.背景颜色 = -13058568
		按钮2.字体颜色 = -16051688
		按钮2.粗体 = 真
		按钮2.对齐方式 = 对齐方式.居中
		按钮2.内边距DP = 11
		按钮2.内容 = 语言工具.长文("查看建库格式规范", "檢視建庫格式規範", "View pack format spec")

		按钮1.背景颜色 = -14013132
		按钮1.字体颜色 = -1644050
		按钮1.对齐方式 = 对齐方式.居中
		按钮1.内边距DP = 11
		按钮1.内容 = 语言工具.长文("返回主页面", "返回主頁面", "Back to main")

		文本框6.字体颜色 = -4603700
		文本框6.对齐方式 = 对齐方式.居中
		文本框6.内容 = 语言工具.长文("感谢使用", "感謝使用", "Thanks for using")

		订阅事件()
		挂圆角按钮()
		挂二次触底拦截()
		// 入场动画：淡入
		变量 淡入 : 透明动画 = 透明动画.新建(0.0, 1.0)
		淡入.播放时间 = 300
		淡入.保持最终状态 = 真
		线性布局1.播放动画(淡入)
	结束 事件

	事件 按钮1:被单击()
		日志工具.记录("关闭关于页")
		关闭窗口()
	结束 事件

	事件 按钮2:被单击()
		日志工具.记录("打开建库格式页")
		切换窗口(建库格式窗口)
	结束 事件

	// ===== 二次触底拦截：到底后首次继续下拉被拦住不回弹，再次下拉放行 =====
	方法 挂二次触底拦截()
		@code
		try {
			final android.view.View sv = #滚动布局1.getView();
			if (sv == null) {
				#<日志工具.记录>("二次触底拦截：滚动布局 view 为空");
				return;
			}
			// 递归遍历整棵子视图，关闭每一层的越界回弹/拉伸/边缘发光，避免内层容器绕过外层设置
			java.util.ArrayDeque<android.view.View> stack = new java.util.ArrayDeque<android.view.View>();
			stack.push(sv);
			StringBuilder layoutLog = new StringBuilder("二次触底拦截：sv=").append(sv.getClass().getName());
			while (!stack.isEmpty()) {
				android.view.View cur = stack.pop();
				cur.setOverScrollMode(android.view.View.OVER_SCROLL_NEVER);
				if (cur instanceof android.view.ViewGroup) {
					android.view.ViewGroup g = (android.view.ViewGroup) cur;
					for (int i = 0; i < g.getChildCount(); i++) {
						android.view.View c = g.getChildAt(i);
						layoutLog.append(" | 子=").append(c.getClass().getSimpleName());
						stack.push(c);
					}
				}
			}
			#<日志工具.记录>(layoutLog.toString());
			// 向上遍历父链，逐层关闭越界回弹并记录层级，排查回弹是否来自父级容器
			android.view.ViewParent p = sv.getParent();
			StringBuilder pchain = new StringBuilder("二次触底拦截：父链=");
			while (p != null) {
				if (p instanceof android.view.View) {
					android.view.View pv = (android.view.View) p;
					pv.setOverScrollMode(android.view.View.OVER_SCROLL_NEVER);
					pchain.append(pv.getClass().getSimpleName()).append("<");
				}
				p = p.getParent();
			}
			#<日志工具.记录>(pchain.toString());
			android.view.ViewGroup svg = (android.view.ViewGroup) sv;
			int childH = svg.getChildCount() > 0 ? svg.getChildAt(0).getHeight() : 0;
			#<日志工具.记录>("二次触底拦截：scrollY=" + sv.getScrollY() + " 内容高=" + childH + " 视图高=" + sv.getHeight() + " 可下滚=" + sv.canScrollVertically(1));
			// 静态计数每次进页面复位，避免二次进入时残留导致首次直接放行
			pullBlockCount = 0;
			sv.setOnTouchListener(new android.view.View.OnTouchListener() {
				float lastY = 0f;
				boolean gestureBlocked = false;
				public boolean onTouch(android.view.View v, android.view.MotionEvent e) {
					int act = e.getAction();
					if (act == android.view.MotionEvent.ACTION_UP || act == android.view.MotionEvent.ACTION_CANCEL) {
						gestureBlocked = false;
						return false;
					}
					boolean atBottom = !v.canScrollVertically(1);
					if (act == android.view.MotionEvent.ACTION_DOWN) {
						lastY = e.getY();
						if (atBottom && pullBlockCount == 0) {
							gestureBlocked = true;
							pullBlockCount = 1;
							#<日志工具.记录>("二次触底拦截：DOWN 到底，整手势拦截");
							return true;
						}
						if (atBottom && pullBlockCount == 1) {
							#<日志工具.记录>("二次触底拦截：第二次触底，放行");
						}
						return false;
					}
					// 手势内已拦截：后续 MOVE 全程拦住，不交给 onTouchEvent，避免触发回弹
					if (gestureBlocked) {
						lastY = e.getY();
						return true;
					}
					boolean pullingDown = e.getY() > lastY;
					if (atBottom && pullingDown && pullBlockCount == 0) {
						gestureBlocked = true;
						pullBlockCount = 1;
						#<日志工具.记录>("二次触底拦截：MOVE 到底下拉，整手势拦截");
						lastY = e.getY();
						return true;
					}
					lastY = e.getY();
					return false;
				}
			});
		} catch (Throwable t) { #<日志工具.记录>("二次触底拦截：" + t.toString()); }
		@end
	结束 方法

	// ===== 按钮圆角背景：主青蓝 / 次灰，圆角 12dp =====
	方法 挂圆角按钮()
		@code
		float r = #<像素操作.DP到PX>(12);
		android.view.View[] btns = { #按钮2.getView(), #按钮1.getView() };
		int[] colors = { -13058568, -14013132 };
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
