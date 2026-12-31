/*
	语音包替换器 v4.5 —— 多语言文案工具
	- 七种界面语言：简体中文 / 繁体中文（台湾）/ English / 日本語 / Русский / Português (Brasil) / اردو
	- 语言值存在共享数据「界面语言」，由界面语言窗口维护。
	- 提供 @静态 方法，便于在 @code 块中通过 #<语言工具.文案>(...) 调用。
*/

@全局类
类 语言工具

	@静态
	方法 当前() : 文本
		@code
		String v = #<共享数据.取文本>("界面语言", "English");
		if (v == null || v.length() == 0) return "English";
		return v;
		@end
	结束 方法

	@静态
	方法 文案(简 : 文本, 繁 : 文本, 英 : 文本, 日 : 文本, 俄 : 文本, 葡 : 文本, 乌 : 文本) : 文本
		变量 语 : 文本 = 当前()
		如果 语 == "简体中文" 则
			返回 简
		结束 如果
		如果 语 == "台湾" 则
			返回 繁
		结束 如果
		如果 语 == "日本" 则
			返回 日
		结束 如果
		如果 语 == "苏联" 则
			返回 俄
		结束 如果
		如果 语 == "巴西" 则
			返回 葡
		结束 如果
		如果 语 == "巴基斯坦" 则
			返回 乌
		结束 如果
		返回 英
	结束 方法

	// 长文案用：简/繁/英，其余语言退回英文（后续可逐条补译）
	@静态
	方法 长文(简 : 文本, 繁 : 文本, 英 : 文本) : 文本
		变量 语 : 文本 = 当前()
		如果 语 == "简体中文" 则
			返回 简
		结束 如果
		如果 语 == "台湾" 则
			返回 繁
		结束 如果
		返回 英
	结束 方法

	// 清单多语串解析：zh:简体^tw:繁體^en:English；无 ^ 视为单语原文直接返回。
	// 回退：简中→zh；繁中→tw（缺回退 zh）；其余语言→en（缺回退 zh，再缺回退原文）。
	@静态
	方法 多语(混合 : 文本) : 文本
		@code
		String s = #混合 == null ? "" : #混合;
		if (s.length() == 0) return s;
		if (s.indexOf("^") < 0) return s;
		String cur = #<共享数据.取文本>("界面语言", "English");
		String want;
		if ("简体中文".equals(cur)) want = "zh";
		else if ("台湾".equals(cur)) want = "tw";
		else want = "en";
		String zh = null, fallback = null;
		String[] parts = s.split("\\^");
		for (String p : parts) {
			if (p == null) continue;
			p = p.trim();
			int c = p.indexOf(":");
			if (c < 0) { fallback = p; continue; }
			String lang = p.substring(0, c).trim();
			String val = p.substring(c + 1).trim();
			if ("zh".equals(lang)) zh = val;
			if (want.equals(lang)) return val;
		}
		if ("tw".equals(want) && zh != null) return zh;
		if (fallback != null) return fallback;
		if (zh != null) return zh;
		return s;
		@end
	结束 方法

结束 类
