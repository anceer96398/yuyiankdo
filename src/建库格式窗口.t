/*
	语音包替换器 v4.0 —— 开发者建库格式窗口 · 深色暗夜 UI
	- 内置展示语音包作者如何在公开仓库维护清单与 zip、接通本 App 在线下载。
	- 由关于窗口「查看建库格式规范」按钮进入，返回关闭本窗口。
*/

类 建库格式窗口 : 窗口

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

	@布局配置([[父布局=线性布局1,宽度=-1,@外边距="10dp"]])
	变量 按钮1 : 按钮

	事件 建库格式窗口 : 创建完毕()
		共享数据.初始化(本对象, "语音包替换器")
		日志工具.记录("打开建库格式页")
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
		文本框1.内容 = 语言工具.长文("开发者建库格式规范", "開發者建庫格式規範", "Developer pack format spec")

		文本框2.字体颜色 = -1643792
		文本框2.行距 = 1
		文本框2.显示行数 = 120
		文本框2.内容 = 取规范文本()

		按钮1.背景颜色 = -14013132
		按钮1.字体颜色 = -1644050
		按钮1.对齐方式 = 对齐方式.居中
		按钮1.内边距DP = 11
		按钮1.内容 = 语言工具.长文("返回主页面", "返回主頁面", "Back to main")

		订阅事件()
		挂圆角按钮()
		// 入场动画：淡入
		变量 淡入 : 透明动画 = 透明动画.新建(0.0, 1.0)
		淡入.播放时间 = 300
		淡入.保持最终状态 = 真
		线性布局1.播放动画(淡入)
	结束 事件

	事件 按钮1:被单击()
		日志工具.记录("关闭建库格式页")
		关闭窗口()
	结束 事件

	// ===== 规范全文（纯文本，多行；跟随界面语言：简/繁/英，其余语言回退英文） =====
	方法 取规范文本() : 文本
		变量 规范文本 : 文本 = ""
		规范文本 = 语言工具.长文("【一、整体思路】", "【一、整體思路】", "1. Overview") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("在公开代码仓库维护一份清单 manifest.txt 加语音包 zip 压缩包；把清单直链填进本 App 设置页，用户即可在在线窗口看到并下载。资源由作者单向维护，无需注册、无需后端账号。", "在公開程式碼倉庫維護一份清單 manifest.txt 加語音包 zip 壓縮包；把清單直鏈填進本 App 設定頁，使用者即可在線上視窗看到並下載。資源由作者單向維護，無需註冊、無需後端帳號。", "Keep a manifest.txt plus voice-pack zips in a public code repository, then paste its direct link into this app settings; users can browse and download in the online tab. The author maintains it one-way: no sign-up, no backend account.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· 仓库必须公开，直链免登录、免提取码、长期有效。", "· 倉庫必須公開，直鏈免登入、免提取碼、長期有效。", "· The repository must be public; links need no login or extraction code and stay valid.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· App 拉取纯文本清单；下载的是 zip 压缩包。", "· App 拉取純文字清單；下載的是 zip 壓縮包。", "· The app fetches a plain-text manifest; downloads are zip archives.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· 接入：设置 → 在线语音包清单地址，填入清单 raw 直链；留空则使用默认地址。", "· 接入：設定 → 線上語音包清單位址，填入清單 raw 直鏈；留空則使用預設位址。", "· Setup: Settings → online manifest URL, paste the raw manifest link; empty means the default.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("【二、仓库目录结构】", "【二、倉庫目錄結構】", "2. Repository layout") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("voice-packs/", "voice-packs/", "voice-packs/") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("　　manifest.txt", "　　manifest.txt", "    manifest.txt") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("　　packs/", "　　packs/", "    packs/") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("　　　　wtm_baizi.zip", "　　　　wtm_baizi.zip", "        wtm_baizi.zip") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· 清单固定放在仓库根目录，文件名 manifest.txt。", "· 清單固定放在倉庫根目錄，檔案名 manifest.txt。", "· The manifest always sits at the repository root and is named manifest.txt.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· 所有 zip 放进 packs/ 目录；目录名可自定，但要和清单里写的下载路径一致。", "· 所有 zip 放進 packs/ 目錄；目錄名可自訂，但要和清單裡寫的下载路徑一致。", "· All zips go under packs/; the folder name is free but must match the download paths in the manifest.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· 命名对齐白子标准包：包文件夹名 WTM_角色名+语种+类型语音包（如 WTM_砂狼白子中系语音包）；zip 包体与仓库链接目录用英文小写、连字符或下划线，避免空格和特殊字符。", "· 命名對齊白子標準包：包資料夾名 WTM_角色名+語種+類型語音包（如 WTM_砂狼白子中系語音包）；zip 包體與倉庫連結目錄用英文小寫、連字號或底線，避免空格和特殊字元。", "· Name like the standard Baizi pack: pack folder WTM_Role+language+type voice pack (e.g. WTM_砂狼白子中系语音包); the zip and repo link folder use lowercase ASCII with hyphens/underscores, no spaces or special chars.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("【三、清单 manifest.txt 格式】", "【三、清單 manifest.txt 格式】", "3. manifest.txt format") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("基本规则：", "基本規則：", "Basic rules:") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· 编码 UTF-8；换行符均可（App 会自动清掉回车符）。", "· 編碼 UTF-8；換行符均可（App 會自動清掉回車符）。", "· UTF-8 encoding; either line ending works (the app strips carriage returns).") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· 每行一个语音包，字段用竖线 | 分隔，顺序固定，共 7 段（两张图片可空写 -）。", "· 每行一個語音包，欄位用豎線 | 分隔，順序固定，共 7 段（兩張圖片可空寫 -）。", "· One pack per line, fields separated by |, fixed order, 7 fields (images optional, - when empty).") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· 以 # 开头的行是注释行，空行忽略。", "· 以 # 開頭的行是註解行，空行忽略。", "· Lines starting with # are comments; blank lines are ignored.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· 可空字段占位写 -，不要留空段导致错位。", "· 可空欄位佔位寫 -，不要留空段導致錯位。", "· Use - for empty optional fields; never leave an empty segment.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· 字段内容里不要再出现 |（它是分隔符，会被切开造成错位）。", "· 欄位內容裡不要再出現 |（它是分隔符，會被切開造成錯位）。", "· Do not use | inside a field: it is the separator and will shift columns.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· 下载地址前后不要有空格、换行或回车。", "· 下載位址前後不要有空格、換行或回車。", "· No spaces, line breaks or carriage returns around the download URL.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("字段顺序：", "欄位順序：", "Field order:") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("1 名称（必填）：列表主标题，也是解压后展示的包名", "1 名稱（必填）：列表主標題，也是解壓後展示的包名", "1 Name (required): list title and the pack name after extraction") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("2 简介（可空）：一行说明，留空写 -", "2 簡介（可空）：一行說明，留空寫 -", "2 Intro (optional): one line of notes, - when empty") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("3 版本（可空）：版本号，如 v1.0，留空写 -", "3 版本（可空）：版本號，如 v1.0，留空寫 -", "3 Version (optional): e.g. v1.0, - when empty") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("4 大小（可空）：展示用大小，如 2.4 MB，留空写 -", "4 大小（可空）：展示用大小，如 2.4 MB，留空寫 -", "4 Size (optional): display size, e.g. 2.4 MB, - when empty") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("5 列表缩略图（可空）：列表左侧小图 HTTPS 直链，留空或写 - 用占位图", "5 列表縮圖（可空）：列表左側小圖 HTTPS 直鏈，留空或寫 - 用占位圖", "5 List thumbnail (optional): small list image HTTPS link; empty or - shows a placeholder") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("6 详情大图（可空）：详情页大图 HTTPS 直链，留空或写 - 时回退用列表缩略图", "6 詳情大圖（可空）：詳情頁大圖 HTTPS 直鏈，留空或寫 - 時回退用列表縮圖", "6 Detail image (optional): large detail image HTTPS link; falls back to the thumbnail when empty") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("7 下载地址（必填）：zip 的可直连 HTTPS 链接", "7 下載位址（必填）：zip 的可直連 HTTPS 連結", "7 Download URL (required): a directly reachable HTTPS link to the zip") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("示例：", "範例：", "Example:") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("# 名称|简介|版本|大小|列表缩略图|详情大图|下载地址", "# 名稱|簡介|版本|大小|列表縮圖|詳情大圖|下載位址", "# Name|Intro|Version|Size|Thumb|Detail|URL") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("WTM_砂狼白子中系语音包|砂狼白子中系语音包 原作者:KoseiKiki 搬运:Ance|-|5.66 MB|https://gitee.com/Anceer/yuyiankdo/raw/master/packs/wtm_baizi/cover.png|-|https://gitee.com/Anceer/yuyiankdo/raw/master/packs/wtm_baizi/wtm_baizi.zip", "WTM_砂狼白子中系語音包|砂狼白子中系語音包 原作者:KoseiKiki 搬運:Ance|-|5.66 MB|https://gitee.com/Anceer/yuyiankdo/raw/master/packs/wtm_baizi/cover.png|-|https://gitee.com/Anceer/yuyiankdo/raw/master/packs/wtm_baizi/wtm_baizi.zip", "WTM_砂狼白子中系语音包|Baizi CN pack Author:KoseiKiki 搬运:Ance|-|5.66 MB|https://gitee.com/Anceer/yuyiankdo/raw/master/packs/wtm_baizi/cover.png|-|https://gitee.com/Anceer/yuyiankdo/raw/master/packs/wtm_baizi/wtm_baizi.zip") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· 文件夹模式（推荐）：第5段填语音包文件夹相对路径（如 packs/wtm_baizi），App 自动拼 thumb.png（列表图）、detail.png（详情大图）与下载包；第6段可选填卷数：省略或 1 为单文件 pack.zip，≥2 为分卷 pack.part01..partN，App 逐卷下载后本地按序合并。", "· 資料夾模式（推薦）：第5段填語音包資料夾相對路徑（如 packs/wtm_baizi），App 自動拼 thumb.png（列表圖）、detail.png（詳情大圖）與下載包；第6段可選填卷數：省略或 1 為單檔案 pack.zip，≥2 為分卷 pack.part01..partN，App 逐卷下載後本地按序合併。", "· Folder mode (recommended): field 5 is the pack folder relative path (e.g. packs/wtm_baizi); the app appends thumb.png, detail.png and the download. Field 6 is the optional segment count: omitted/1 = single pack.zip; >=2 = pack.part01..partN, downloaded segment by segment and merged locally.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("文件夹模式示例：WTM_砂狼白子中系语音包|简介说明|-|5.66 MB|packs/wtm_baizi|1", "資料夾模式範例：WTM_砂狼白子中系語音包|簡介說明|-|5.66 MB|packs/wtm_baizi|1", "Folder mode: WTM_砂狼白子中系语音包|notes|-|5.66 MB|packs/wtm_baizi|1") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("公告行（可选，在线窗口顶部展示）：", "公告列（可選，線上視窗頂部展示）：", "Announcement lines (optional, shown at the top of the online tab):") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· 以 公告| 开头，竖线后是公告正文；不计入语音包列表。", "· 以 公告| 開頭，豎線後是公告正文；不計入語音包列表。", "· Start with 公告| ; the text after the bar is the body and is not listed as a pack.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· 可写多行，每行一条公告，App 自动换行拼接；正文内同样不要出现 |。", "· 可寫多行，每行一則公告，App 自動換行拼接；正文內同樣不要出現 |。", "· Several lines allowed, one announcement each; the app joins them. No | inside the body.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("示例：", "範例：", "Example:") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("公告|资源来源于网络，版权归原作者所有，仅供学习交流", "公告|資源來源於網路，版權歸原作者所有，僅供學習交流", "公告|Resources come from the internet, copyright belongs to the original authors, for study and sharing only") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("公告|作者：Ance　交流群：1138355572", "公告|作者：Ance　交流群：1138355572", "公告|Author: Ance   Group: 1138355572") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("【四、zip 压缩包内部结构】", "【四、zip 壓縮包內部結構】", "4. Layout inside the zip") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("App 按「叶子包」规则收录：解压后得到一个包文件夹，文件夹内只放文件、不再嵌套子文件夹。", "App 按「葉子包」規則收錄：解壓後得到一個包資料夾，資料夾內只放檔案、不再巢狀子資料夾。", "The app accepts leaf packs: after extraction you get one pack folder holding files only, with no nested folders.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("正确结构：", "正確結構：", "Correct layout:") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("wtm_baizi.zip", "wtm_baizi.zip", "wtm_baizi.zip") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("　　WTM_砂狼白子中系语音包/", "　　WTM_砂狼白子中系語音包/", "    WTM_砂狼白子中系语音包/") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("　　　　1.txt", "　　　　1.txt", "        1.txt") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("　　　　_crew_dialogs_ground_new_zh.assets.bank", "　　　　_crew_dialogs_ground_new_zh.assets.bank", "        _crew_dialogs_ground_new_zh.assets.bank") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("　　　　试听音频.mp3", "　　　　試聽音頻.mp3", "        试听音频.mp3") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("打包要点：", "打包要點：", "Packaging notes:") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· zip 根目录就是那个包文件夹，不要多套一层多余目录。", "· zip 根目錄就是那個包資料夾，不要多套一層多餘目錄。", "· The zip root is that pack folder; do not wrap it in an extra directory.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· 文件夹内不要再含子文件夹；多级目录里的文件不会被收录。", "· 資料夾內不要再含子資料夾；多級目錄裡的檔案不會被收錄。", "· No nested folders inside; files in deeper levels are ignored.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· .bank：参与同名覆盖替换到游戏语音目标目录。", "· .bank：參與同名覆蓋替換到遊戲語音目標目錄。", "· .bank: overwritten by name into the game voice folder.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· .mp3：仅在 App 内试听，不参与替换。", "· .mp3：僅在 App 內試聽，不參與替換。", "· .mp3: preview only, never replaced.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· .txt：包信息说明（标准包命名 1.txt；info.txt 同样兼容），App 取包内第一个 .txt 解析后展示在信息卡片。", "· .txt：包資訊說明（標準包命名 1.txt；info.txt 同樣相容），App 取包內第一個 .txt 解析後展示在資訊卡片。", "· .txt: pack info (standard name 1.txt; info.txt also works); the app parses the first .txt and shows it on the info card.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("包信息 TXT 格式：纯文本即可，标准包把作者、移植、搬运、原视频写在一行；也兼容 键:值 与两行（标题/说明）写法。", "包資訊 TXT 格式：純文字即可，標準包把作者、移植、搬運、原影片寫在一行；也相容 鍵:值 與兩行（標題/說明）寫法。", "Pack info TXT: plain text; the standard pack puts author/port/translator/source links on one line; key:value and two-line (title/notes) styles also work.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("识别键：title→标题，name→名称，author→作者，version→版本，desc / description→说明；未识别的键原样展示。", "識別鍵：title→標題，name→名稱，author→作者，version→版本，desc / description→說明；未識別的鍵原樣展示。", "Recognized keys: title, name, author, version, desc / description; unknown keys are shown as-is.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("1.txt 示例（白子标准包）：", "1.txt 範例（白子標準包）：", "1.txt example (standard Baizi pack):") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("原作者：KoseiKiki 移植处理:战争雷霆手游语音包 搬运：Ance 原视频：https://b23.tv/CS4uHgK https://b23.tv/MSHWwjj", "原作者：KoseiKiki 移植處理:戰爭雷霆手遊語音包 搬運：Ance 原影片：https://b23.tv/CS4uHgK https://b23.tv/MSHWwjj", "Author: KoseiKiki 移植处理:War Thunder mobile pack 搬运:Ance Video: https://b23.tv/CS4uHgK https://b23.tv/MSHWwjj") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("【五、直链要求与获取方式】", "【五、直鏈要求與取得方式】", "5. Direct-link requirements") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("必须满足：", "必須滿足：", "Must satisfy:") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· HTTPS，浏览器打开能直接下载文件（清单则直接显示文本），不跳登录页、不要提取码、不带时效签名。", "· HTTPS，瀏覽器開啟能直接下載檔案（清單則直接顯示文字），不跳登入頁、不要提取碼、不帶時效簽章。", "· HTTPS; opening it in a browser downloads the file (a manifest shows as text) without login, extraction code or expiring signature.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· 清单链接指向纯文本；下载链接指向 zip 文件本身。", "· 清單連結指向純文字；下載連結指向 zip 檔案本身。", "· The manifest link points to plain text; download links point to the zip itself.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("Gitee 公开仓库 raw（推荐，国内节点）：", "Gitee 公開倉庫 raw（推薦，國內節點）：", "Gitee raw on a public repository (recommended, fast in China):") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("https://gitee.com/用户名/仓库名/raw/分支名/文件路径", "https://gitee.com/使用者名/倉庫名/raw/分支名/檔案路徑", "https://gitee.com/username/repo/raw/branch/path/to/file") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· 仓库必须公开；raw 免认证文件 ≤10MB 可免登录直取，超过 10MB 会要求登录，zip 建议控制在 10MB 以内。", "· 倉庫必須公開；raw 免認證檔案 ≤10MB 可免登入直取，超過 10MB 會要求登入，zip 建議控制在 10MB 以內。", "· The repo must be public; unauthenticated raw files up to 10MB download directly, above that a login is required - keep zips under 10MB.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· 单文件上限 50MB，单仓库 500MB；大文件需升级套餐或走对象存储。", "· 單檔上限 50MB，單倉庫 500MB；大檔案需升級方案或走物件儲存。", "· Limits: 50MB per file, 500MB per repo; larger needs a paid plan or object storage.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· 取链：在仓库文件预览页点「原始数据」，地址栏复制 raw 链接；分支名要和仓库默认分支一致。", "· 取鏈：在倉庫檔案預覽頁點「原始資料」，網址列複製 raw 連結；分支名要和倉庫預設分支一致。", "· Getting the link: on the file preview page click Raw, copy the raw URL; the branch must match the default branch.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· raw 有 60~300 秒缓存，改完清单后等几分钟，重进在线窗口才能刷到新内容。", "· raw 有 60~300 秒快取，改完清單後等幾分鐘，重進線上視窗才能刷到新內容。", "· Raw caches for 60-300 seconds; after edits wait a few minutes and re-open the online tab.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("备选 GitHub + jsDelivr（境外节点，较慢）：", "備選 GitHub + jsDelivr（境外節點，較慢）：", "Alternative GitHub + jsDelivr (overseas, slower):") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("https://cdn.jsdelivr.net/gh/用户名/仓库名@分支/文件路径", "https://cdn.jsdelivr.net/gh/使用者名/倉庫名@分支/檔案路徑", "https://cdn.jsdelivr.net/gh/username/repo@branch/path/to/file") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("单文件 ≤20MB；文件放仓库目录即可，不要挂 Release 附件。", "單檔 ≤20MB；檔案放倉庫目錄即可，不要掛 Release 附件。", "Single file up to 20MB; keep files in the repository tree, do not attach them to releases.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("【六、接入 App】", "【六、接入 App】", "6. Wiring into the app") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("1. 打包 zip 并上传到仓库 packs/，拿到 zip 直链。", "1. 打包 zip 並上傳到倉庫 packs/，拿到 zip 直鏈。", "1. Build the zip, upload it to packs/, and copy its direct link.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("2. 编辑 manifest.txt，按第三节格式加一行并填直链，提交保存。", "2. 編輯 manifest.txt，按第三節格式加一行並填直鏈，提交儲存。", "2. Edit manifest.txt: add one line in the section 3 format with that link, then commit.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("3. 在 App 设置 → 在线语音包清单地址，填入清单直链（不是 zip 直链），保存。", "3. 在 App 設定 → 線上語音包清單位址，填入清單直鏈（不是 zip 直鏈），儲存。", "3. In the app Settings → online manifest URL paste the manifest link (not the zip link) and save.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("4. 进在线下载语音包，能看到条目即接通成功。", "4. 進線上下載語音包，能看到條目即接通成功。", "4. Open the online tab; seeing entries means it works.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("【七、日常更新流程】", "【七、日常更新流程】", "7. Routine updates") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("1. 按第四节规范打包新 zip，上传到 packs/ 并取直链。", "1. 按第四節規範打包新 zip，上傳到 packs/ 並取直鏈。", "1. Build a new zip per section 4, upload it to packs/, copy the link.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("2. 编辑 manifest.txt：新包加一行；旧包更新就改对应行的版本、大小、直链。", "2. 編輯 manifest.txt：新包加一行；舊包更新就改對應行的版本、大小、直鏈。", "2. Edit manifest.txt: new pack = new line; updating a pack = change its version, size and URL.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("3. 等缓存过期后，App 重新进在线窗口即可看到变化；不需要改 App。", "3. 等快取過期後，App 重新進線上視窗即可看到變化；不需要改 App。", "3. After the cache expires, re-open the online tab to see changes; no app update needed.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("【八、常见错误对照】", "【八、常見錯誤對照】", "8. Common errors") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· 清单加载失败：仓库私有、清单地址拼错、分支名不对，或刚提交还在缓存期；先用手机浏览器直接打开清单链接验证。", "· 清單載入失敗：倉庫私有、清單位址拼錯、分支名不對，或剛提交還在快取期；先用手機瀏覽器直接開啟清單連結驗證。", "· Manifest fails to load: private repo, mistyped URL, wrong branch, or still caching. First open the manifest URL in a mobile browser.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· 列表出条目但下载失败：该 zip 直链浏览器不能直接下载；检查是否上传到 packs/、文件名与清单是否一致。", "· 列表出條目但下載失敗：該 zip 直鏈瀏覽器不能直接下載；檢查是否上傳到 packs/、檔案名與清單是否一致。", "· Entries appear but downloads fail: the zip link does not download in a browser; check it is under packs/ and the name matches the manifest.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· 解压失败 / 母目录里看不到包：zip 多套了一层目录，或包里又嵌套子文件夹；按第四节重新打包。", "· 解壓失敗／母目錄裡看不到包：zip 多套了一層目錄，或包裡又巢狀子資料夾；按第四節重新打包。", "· Unzip fails or the pack is missing: an extra directory layer or nested folders; repack per section 4.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· 条目字段错位、名称散字：某段内容里用了 |；分隔符只能出现在字段之间，字段内改用 / 或空格。", "· 條目欄位錯位、名稱散字：某段內容裡用了 |；分隔符只能出現在欄位之間，欄位內改用 / 或空格。", "· Columns shifted or names split: a | inside a field; the bar may only separate fields - use / or a space instead.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· 可空字段导致整行被跳过：空段要写 -，不要留空；确保每行恰好 6 段。", "· 可空欄位導致整行被跳過：空段要寫 -，不要留空；確保每行恰好 6 段。", "· A whole line skipped: empty optional fields; write - and keep exactly 6 fields.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· 改了清单 App 没变化：raw 缓存 60~300 秒，等几分钟或重进在线窗口再拉取。", "· 改了清單 App 沒變化：raw 快取 60~300 秒，等幾分鐘或重進線上視窗再拉取。", "· Edits not visible: raw caches for 60-300 seconds; wait or re-open the online tab.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("【九、合规与版权提示】", "【九、合規與版權提示】", "9. Licensing and copyright") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· 分享的语音包素材应授权合规、版权清晰，不侵犯他人权益。", "· 分享的語音包素材應授權合規、版權清晰，不侵犯他人權益。", "· Shared voice assets must be properly licensed and must not infringe anyone.") + "\n"
		规范文本 = 规范文本 + 语言工具.长文("· 本工具仅用于本地语音包管理与学习交流；覆盖替换前可在设置页开启「覆盖前自动备份」，重要原文件建议另行留存。", "· 本工具僅用於本地語音包管理與學習交流；覆蓋替換前可在設定頁開啟「覆蓋前自動備份」，重要原檔建議另行留存。", "· This tool is for local pack management and learning; enable “back up before overwriting” in settings and keep your own copy of important files.") + "\n"
		返回 规范文本
	结束 方法

	// ===== 按钮圆角背景：次灰，圆角 12dp =====
	方法 挂圆角按钮()
		@code
		float r = #<像素操作.DP到PX>(12);
		android.view.View[] btns = { #按钮1.getView() };
		for (int i = 0; i < btns.length; i++) {
			if (btns[i] == null) continue;
			android.graphics.drawable.GradientDrawable gd = new android.graphics.drawable.GradientDrawable();
			gd.setShape(android.graphics.drawable.GradientDrawable.RECTANGLE);
			gd.setCornerRadius(r);
			gd.setColor(-14013132);
			btns[i].setBackground(gd);
		}
		@end
	结束 方法
结束 类
