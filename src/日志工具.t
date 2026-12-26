/*
	语音包替换器 v4.5 —— 应用日志工具
	- 日志位置：/storage/emulated/0/VoicePackReplacer/logs/app.log
	- 单文件超过 512KB 自动截半，保留最近内容，避免无限增长
	- 写入失败静默放过，不影响主流程
*/

@全局类
类 日志工具

	// 追加一条：自动带 [月-日 时:分:秒] 前缀
	@静态
	方法 记录(内容 : 文本)
		@code
		try {
			java.io.File dir = new java.io.File("/storage/emulated/0/VoicePackReplacer/logs");
			dir.mkdirs();
			java.io.File f = new java.io.File(dir, "app.log");
			if (f.exists() && f.length() > 512 * 1024) {
				java.io.RandomAccessFile raf = new java.io.RandomAccessFile(f, "r");
				long len = raf.length();
				long keep = len / 2;
				byte[] buf = new byte[(int) (len - keep)];
				raf.seek(keep);
				raf.readFully(buf);
				raf.close();
				java.io.FileWriter fw = new java.io.FileWriter(f, false);
				fw.write(new String(buf, "UTF-8"));
				fw.close();
			}
			java.text.SimpleDateFormat fmt = new java.text.SimpleDateFormat("MM-dd HH:mm:ss");
			String s = #内容;
			if (s == null) s = "";
			String line = "[" + fmt.format(new java.util.Date()) + "] " + s + "\n";
			java.io.FileWriter w = new java.io.FileWriter(f, true);
			w.write(line);
			w.close();
		} catch (Exception e) { }
		@end
	结束 方法

	// 设备信息：品牌/型号/设备/产品/制造商/系统版本/SDK/CPU 架构，纯 Build 静态字段
	@静态
	方法 设备信息() : 文本
		@code
		try {
			String abi = "?";
			String[] abis = android.os.Build.SUPPORTED_ABIS;
			if (abis != null && abis.length > 0) abi = abis[0];
			String info = "品牌=" + android.os.Build.BRAND
				+ "，型号=" + android.os.Build.MODEL
				+ "，设备=" + android.os.Build.DEVICE
				+ "，产品=" + android.os.Build.PRODUCT
				+ "，制造商=" + android.os.Build.MANUFACTURER
				+ "，Android=" + android.os.Build.VERSION.RELEASE
				+ "，SDK=" + android.os.Build.VERSION.SDK_INT
				+ "，架构=" + abi;
			return info;
		} catch (Throwable t) {
			return "设备信息获取失败：" + t.toString();
		}
		@end
	结束 方法

	// 读最近 N 行；文件不存在返回提示语而不是空串
	@静态
	方法 读最近(最多行 : 整数) : 文本
		@code
		try {
			java.io.File f = new java.io.File("/storage/emulated/0/VoicePackReplacer/logs/app.log");
			if (!f.exists()) return "（暂无日志：还没有执行过替换或下载）";
			java.io.BufferedReader r = new java.io.BufferedReader(
				new java.io.InputStreamReader(new java.io.FileInputStream(f), "UTF-8"));
			java.util.ArrayList<String> lines = new java.util.ArrayList<>();
			String l;
			while ((l = r.readLine()) != null) {
				lines.add(l);
				if (lines.size() > 5000) lines.remove(0);
			}
			r.close();
			int n = #最多行;
			int start = lines.size() - n;
			if (start < 0) start = 0;
			StringBuilder sb = new StringBuilder();
			for (int i = start; i < lines.size(); i++) {
				sb.append(lines.get(i));
				if (i != lines.size() - 1) sb.append("\n");
			}
			if (sb.length() == 0) return "（日志为空）";
			return sb.toString();
		} catch (Exception e) {
			return "（读取日志失败：" + e.toString() + "）";
		}
		@end
	结束 方法

	// 导出到 export 目录，返回导出后的完整路径；失败返回空串
	@静态
	方法 导出到(目标目录 : 文本) : 文本
		@code
		try {
			java.io.File src = new java.io.File("/storage/emulated/0/VoicePackReplacer/logs/app.log");
			if (!src.exists()) return "";
			java.io.File dir = new java.io.File(#目标目录);
			dir.mkdirs();
			java.text.SimpleDateFormat fmt = new java.text.SimpleDateFormat("yyyyMMdd_HHmmss");
			String name = "app_log_" + fmt.format(new java.util.Date()) + ".txt";
			java.io.File dst = new java.io.File(dir, name);
			java.io.FileInputStream in = new java.io.FileInputStream(src);
			java.io.FileOutputStream out = new java.io.FileOutputStream(dst);
			byte[] buf = new byte[4096];
			int n;
			while ((n = in.read(buf)) > 0) out.write(buf, 0, n);
			in.close();
			out.close();
			return dst.getAbsolutePath();
		} catch (Exception e) {
			return "";
		}
		@end
	结束 方法
结束 类
