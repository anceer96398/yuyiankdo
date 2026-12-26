/*
	语音包替换器 —— 使用教程窗口
*/

类 教程窗口 : 窗口

	@布局配置([[根布局=真,宽度=-1,高度=-1]])
	变量 滚动布局1 : 滚动布局
	@布局配置([[父布局=滚动布局1,宽度=-1,高度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局1 : 线性布局
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 文本框_标题 : 文本框
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 卡片1 : 线性布局
	@布局配置([[父布局=卡片1,宽度=-1,纵向布局=真,内边距="14dp"]])
	变量 线性布局2 : 线性布局
	@布局配置([[父布局=线性布局2,宽度=-1]])
	变量 文本框_正文 : 文本框
	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 按钮_返回 : 按钮

	事件 教程窗口 : 创建完毕()
		共享数据.初始化(本对象, "语音包替换器")
		日志工具.记录("打开使用教程")
		本对象.状态栏颜色 = -15592682
		本对象.导航栏颜色 = -15592682
		本对象.状态栏字体黑色 = 假
		本对象.显示标题栏 = 假
		滚动布局1.完全显示 = 真
		滚动布局1.背景颜色 = -15592682
		线性布局1.背景颜色 = -15592682

		文本框_标题.粗体 = 真
		文本框_标题.字体大小 = 20
		文本框_标题.对齐方式 = 对齐方式.居中
		文本框_标题.字体颜色 = -854793
		文本框_标题.内容 = 语言工具.长文("使用教程", "使用教學", "How to use")

		卡片1.背景颜色 = -14802906
		文本框_正文.字体颜色 = -1643792
		文本框_正文.字体大小 = 14
		文本框_正文.行距 = 1
		文本框_正文.显示行数 = 80
		文本框_正文.内容 = 语言工具.长文("最重要的一条：替换必须在游戏运行中、并在正确的时机做\n· 语音包（_crew_dialogs_*.bank）：进入游戏大厅之后替换\n· 音效包（mobile_*.bank、launcher.bank 等）：登录之后、进入游戏大厅之前替换\n不在游戏里、或时机不对，游戏一加载就会用自己的文件，看起来就像没换成\n\n一、准备工作\n1. 打开「设置」→「权限与日志」→ 开启所有文件访问；装好并激活 Shizuku 后在这里授权（Android 11 以上读写游戏目录必需）\n2. 打开「覆盖前自动备份」\n3. 打开「游戏启动后自动替换备份原文件」= 守护开关（需要自动还原时打开）\n4. 加入语音包：在线下载 / 本地导入（见第二节）\n5. 「功能勾选」选择参与替换的包（默认全选）\n6. 主界面点「重新扫描」\n\n二、加入语音包（在线下载 / 本地导入）与格式\n2.1 在线下载\n· 主界面右上角下载图标 → 在线语音包 → 搜索、单击看详情 → 下载\n· 下完自动解压到母目录；回主界面「重新扫描」即可看到\n· 没开所有文件访问时，点下载会弹窗并可一键跳转系统开关\n\n2.2 本地导入\n· 主界面「功能」→「导入与打包」→「本地导入（ZIP / BANK）」\n· ① 导入语音包 ZIP：选 zip → 校验 → 导入母目录\n· ② 选择语音 BANK 文件导入：把零散 bank 归成一个新包\n· 「打包语音包」可把 bank/mp3 归包并导出 zip 分享\n\n2.3 格式\n· 一个语音包 = 一个文件夹（文件夹名即包名）\n· 文件夹里直接放：.bank（参与同名覆盖，文件名须和游戏一致）、.mp3（仅试听）、.txt/info.txt（说明：标题/作者/版本/说明 键值）\n· 文件夹里不要再套文件夹（只认最里层）\n· ZIP：根目录直接是包文件夹，别多套一层；至少 1 个 .bank 或 .mp3；不允许 .. 路径穿越\n· 在线清单 manifest.txt：UTF-8，一行一个包，字段 名称|简介|版本|大小|下载地址；兼容 6/7 段（图片/详情图），不需要的写 -；# 注释；公告|… 公告行；下载地址须为 HTTPS 直链\n· 图片列可写文件夹路径（方案B，自动拼 thumb.png/detail.png/pack.zip）\n· 完整规范见「关于 → 开发者建库格式」\n\n三、换语音包（游戏大厅）\n1. 打开游戏，登录并进入游戏大厅（车库界面）\n2. 切回本应用\n3. 点「手动同名覆盖替换（仅 .bank）」，等「替换完成」\n4. 切回游戏（不要退出游戏）\n5. 大厅里的语音即换成新包\n\n四、换音效包（登录后、进大厅前）\n1. 打开游戏并登录，到「已登录、还没进大厅」的界面\n2. 先别进大厅，切回本应用\n3. 点「手动同名覆盖替换（仅 .bank）」，等「替换完成」\n4. 回到游戏，让它进入大厅\n5. 炮声、击杀音效即是新包\n\n> 一个包里两类都有时，按各自时机各换一次\n\n五、常见问题\n· 换完没变化：多半是时机不对/没进对应界面 → 按三、四节重换\n· 「目标目录不存在或不是文件夹」：先进游戏一次生成目录；或设置里点「自动寻找游戏目录」\n· 「Shizuku 连接已断开」：重启 Shizuku 后重试\n· 下载慢/失败：设置 → 高级 调大超时与重试次数\n· 换完又变回去：开着守护就是这样，不想要就关守护开关\n\n六、守护 / 自动还原是什么\n打开「游戏启动后自动替换备份原文件」后，守护会在游戏启动时把上次备份的原版还回去（让启动自检看到原版）。流程：启动 → 守护还原 → 按三、四节再替换 → 游戏加载你的文件。不开守护也行，直接按时机替换即可。\n\n七、小提示\n· 切换应用建议用分屏或最近任务，别让系统把游戏杀掉\n· 日志在「权限与日志」里，可导出到 export 目录\n· 游戏更新后 .bank 文件名变了，旧包可能对不上，需要更新语音包", "最重要的一點：替換必須在遊戲執行中、並在正確的時機做\n· 語音包（_crew_dialogs_*.bank）：進入遊戲大廳之後替換\n· 音效包（mobile_*.bank、launcher.bank 等）：登入之後、進入遊戲大廳之前替換\n不在遊戲裡、或時機不對，遊戲一載入就會用自己的檔案，看起來就像沒換成\n\n一、準備工作\n1. 開啟「設定」→「權限與日誌」→ 開啟所有檔案存取；裝好並啟用 Shizuku 後在這裡授權（Android 11 以上讀寫遊戲目錄必需）\n2. 開啟「覆蓋前自動備份」\n3. 開啟「遊戲啟動後自動替換備份原檔案」= 守護開關（需要自動還原時開啟）\n4. 加入語音包：線上下載 / 本機匯入（見第二節）\n5. 「功能勾選」選擇參與替換的包（預設全選）\n6. 主介面點「重新掃描」\n\n二、加入語音包（線上下載 / 本機匯入）與格式\n2.1 線上下載\n· 主介面右上角下載圖示 → 線上語音包 → 搜尋、單擊看詳情 → 下載\n· 下完自動解壓到母目錄；回主介面「重新掃描」即可看到\n· 沒開所有檔案存取時，點下載會彈窗並可一鍵跳轉系統開關\n\n2.2 本機匯入\n· 主介面「功能」→「匯入與打包」→「本機匯入（ZIP / BANK）」\n· ① 匯入語音包 ZIP：選 zip → 校驗 → 匯入母目錄\n· ② 選擇語音 BANK 檔案匯入：把零散 bank 歸成一個新包\n· 「打包語音包」可把 bank/mp3 歸包並匯出 zip 分享\n\n2.3 格式\n· 一個語音包 = 一個資料夾（資料夾名即包名）\n· 資料夾裡直接放：.bank（參與同名覆蓋，檔名須和遊戲一致）、.mp3（僅試聽）、.txt/info.txt（說明：標題/作者/版本/說明 鍵值）\n· 資料夾裡不要再放資料夾（只認最內層）\n· ZIP：根目錄直接是包資料夾，別多套一層；至少 1 個 .bank 或 .mp3；不允許 .. 路徑穿越\n· 線上清單 manifest.txt：UTF-8，一行一個包，欄位 名稱|簡介|版本|大小|下載位址；相容 6/7 段（圖片/詳情圖），不需要的寫 -；# 註解；公告|… 公告行；下載位址須為 HTTPS 直鏈\n· 圖片欄可寫資料夾路徑（方案B，自動拼 thumb.png/detail.png/pack.zip）\n· 完整規範見「關於 → 開發者建庫格式」\n\n三、換語音包（遊戲大廳）\n1. 開啟遊戲，登入並進入遊戲大廳（車庫介面）\n2. 切回本應用\n3. 點「手動同名覆蓋替換（僅 .bank）」，等「替換完成」\n4. 切回遊戲（不要退出遊戲）\n5. 大廳裡的語音即換成新包\n\n四、換音效包（登入後、進大廳前）\n1. 開啟遊戲並登入，到「已登入、還沒進大廳」的介面\n2. 先別進大廳，切回本應用\n3. 點「手動同名覆蓋替換（僅 .bank）」，等「替換完成」\n4. 回到遊戲，讓它進入大廳\n5. 砲聲、擊殺音效即是新包\n\n> 一個包裡兩類都有時，按各自時機各換一次\n\n五、常見問題\n· 換完沒變化：多半是時機不對/沒進對應介面 → 按三、四節重換\n· 「目標目錄不存在或不是資料夾」：先進遊戲一次生成目錄；或設定裡點「自動尋找遊戲目錄」\n· 「Shizuku 連線已中斷」：重啟 Shizuku 後重試\n· 下載慢/失敗：設定 → 進階 調大逾時與重試次數\n· 換完又變回去：開著守護就是這樣，不想要就關守護開關\n\n六、守護 / 自動還原是什麼\n開啟「遊戲啟動後自動替換備份原檔案」後，守護會在遊戲啟動時把上次備份的原版還回去（讓啟動自檢看到原版）。流程：啟動 → 守護還原 → 按三、四節再替換 → 遊戲載入你的檔案。不開守護也行，直接按時機替換即可。\n\n七、小提示\n· 切換應用建議用分割畫面或最近任務，別讓系統把遊戲殺掉\n· 日誌在「權限與日誌」裡，可匯出到 export 目錄\n· 遊戲更新後 .bank 檔名變了，舊包可能對不上，需要更新語音包", "Most important: replace while the game is running, at the right moment\n· Voice packs (_crew_dialogs_*.bank): replace after entering the game lobby\n· Sound effect packs (mobile_*.bank, launcher.bank, ...): replace after login and before entering the lobby\nOutside the game or at the wrong moment, the game reloads its own files and it looks like nothing changed\n\n1. Preparation\n1. Settings -> Permissions and logs -> enable All files access; install and start Shizuku, then authorize it here (required on Android 11+ to write the game folder)\n2. Turn on Auto backup before overwrite\n3. Turn on Auto restore on game launch = guard switch (needed for automatic restore)\n4. Add packs: online download / local import (see section 2)\n5. Use the pack selection to choose which packs take part (all by default)\n6. Tap Rescan on the main screen\n\n2. Adding packs (online download / local import) and formats\n2.1 Online download\n· Top-right download icon -> Online packs -> search, tap for details -> Download\n· Files are unzipped into the pack folder; tap Rescan to see them\n· Without all-files access a prompt appears with a one-tap jump to the system switch\n\n2.2 Local import\n· Main screen -> Functions -> Import and build -> Local import (ZIP / BANK)\n· 1) Import a pack ZIP: pick a zip -> validate -> import into the pack folder\n· 2) Import BANK files: group loose bank files into a new pack\n· Build voice pack groups bank/mp3 into a pack and exports a zip\n\n2.3 Format\n· One pack = one folder (folder name is the pack name)\n· Put .bank (same-name overwrite; name must match the game), .mp3 (preview only) and .txt/info.txt (title/author/version/description) directly inside\n· Do not nest folders (only the innermost folder counts)\n· ZIP: the pack folder is the zip root, do not wrap it again; need at least one .bank or .mp3; no .. path traversal\n· Online manifest.txt: UTF-8, one pack per line: name|intro|version|size|url; 6/7 columns (image/detail image) supported, use - for empty; # comments; Notice|... lines; url must be a direct HTTPS link\n· The image column can be a folder path (mode B: thumb.png/detail.png/pack.zip auto-assembled)\n· Full spec: About -> Developer pack format\n\n3. Replace voice packs (in the lobby)\n1. Open the game, log in and enter the lobby\n2. Switch back to this app\n3. Tap Manual replace (.bank only) and wait for Done\n4. Switch back to the game (do not exit)\n5. The lobby voices are now the new pack\n\n4. Replace sound effect packs (after login, before the lobby)\n1. Open the game and log in, stop at the screen after login and before the lobby\n2. Do not enter the lobby yet; switch back to this app\n3. Tap Manual replace (.bank only) and wait for Done\n4. Return to the game and let it enter the lobby\n5. Gun sounds and kill sounds are now the new pack\n> If a pack contains both kinds, replace once for each timing\n\n5. FAQ\n· No change after replacing: usually the timing or the screen was wrong; redo it per sections 3/4\n· Target folder missing or not a folder: launch the game once so the folder is created, or tap Auto-detect game folder\n· Shizuku connection lost: restart Shizuku and retry\n· Slow or failed downloads: raise timeout and retry count in Settings -> Advanced\n· Everything reverts: that is the guard; turn the guard switch off if you do not want it\n\n6. What is the guard / auto-restore\nWith Auto restore on game launch enabled, the guard puts the last backup of the original files back when the game starts so the launch check sees originals. Flow: launch -> guard restores -> replace again per sections 3/4 -> the game loads your files. Without the guard, just replace at the right moment.\n\n7. Tips\n· Switch apps with split screen or the recents button; avoid letting the system kill the game\n· Logs are in Permissions and logs and can be exported\n· If the game updates and .bank names change, old packs may no longer match")

		按钮_返回.背景颜色 = -14013132
		按钮_返回.字体颜色 = -1644050
		按钮_返回.对齐方式 = 对齐方式.居中
		按钮_返回.内边距DP = 11
		按钮_返回.内容 = 语言工具.长文("返回主页面", "返回主頁面", "Back to main")

		订阅事件()
		挂圆角按钮()
	结束 事件

	事件 按钮_返回:被单击()
		关闭窗口()
	结束 事件

	方法 挂圆角按钮()
		@code
		float r = #<像素操作.DP到PX>(12);
		android.view.View[] btns = { #按钮_返回.getView() };
		int[] colors = { -14013132 };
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
