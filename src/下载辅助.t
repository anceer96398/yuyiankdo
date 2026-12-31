/*
	下载辅助 · 6.8
	- 纯 Java 无状态静态工具：文件有效性、ZIP 路径穿越检测、分卷合并、目录树清理、编号补零、时间戳。
	- 这些方法不持有窗口控件 / 上下文，供详情窗口（以及将来的下载队列页）在 @code 内跨类调用：#<下载辅助.方法名>(...)。
*/

@全局类
类 下载辅助

	// 文件存在且字节非空
	@静态
	方法 文件非空(路径 : 文本) : 逻辑型
		@code
		java.io.File f = new java.io.File(#路径);
		return f.exists() && f.length() > 0;
		@end
	结束 方法

	// 取 zip 顶层包文件夹名（第一段目录）；条目直接散落文件时返回空串
	@静态
	方法 取顶层名(路径 : 文本) : 文本
		@code
		try {
			java.util.zip.ZipFile zf = new java.util.zip.ZipFile(#路径);
			java.util.Enumeration e = zf.entries();
			while (e.hasMoreElements()) {
				java.util.zip.ZipEntry ze = (java.util.zip.ZipEntry) e.nextElement();
				String n = ze.getName();
				if (n == null) continue;
				n = n.replaceAll("^/", "");
				int slash = n.indexOf('/');
				if (slash > 0) { zf.close(); return n.substring(0, slash); }
			}
			zf.close();
			return "";
		} catch (Throwable t) {
			#<日志工具.记录>("下载辅助 顶层名读取：" + t.toString());
			return "";
		}
		@end
	结束 方法

	// 目录存在且至少落盘一个文件（解压 / 复制后回读校验）
	@静态
	方法 目录含文件(路径 : 文本) : 逻辑型
		@code
		try {
			java.io.File d = new java.io.File(#路径);
			if (!d.isDirectory()) return false;
			java.io.File[] fs = d.listFiles();
			return fs != null && fs.length > 0;
		} catch (Throwable t) {
			#<日志工具.记录>("下载辅助 目录回读：" + t.toString());
			return false;
		}
		@end
	结束 方法

	// ZIP 内是否含 ../ 路径穿越条目（zip-slip 拦截）
	@静态
	方法 含不安全路径(路径 : 文本) : 逻辑型
		@code
		try {
			java.util.zip.ZipFile zf = new java.util.zip.ZipFile(#路径);
			java.util.Enumeration e = zf.entries();
			while (e.hasMoreElements()) {
				java.util.zip.ZipEntry ze = (java.util.zip.ZipEntry) e.nextElement();
				String n = ze.getName();
				if (n == null) continue;
				String[] segs = n.replaceAll("^/", "").split("/");
				for (String s : segs) { if (s.equals("..")) { zf.close(); return true; } }
			}
			zf.close();
			return false;
		} catch (Throwable t) {
			#<日志工具.记录>("下载辅助 穿越条目检测：" + t.toString());
			return false;
		}
		@end
	结束 方法

	// 按序合并 part01..partN 为完整 zip；缺卷 / 空卷返回假
	@静态
	方法 合并分卷文件(目录 : 文本, 总卷 : 整数, 合并路径 : 文本) : 逻辑型
		@code
		try {
			java.io.File out = new java.io.File(#合并路径);
			if (out.getParentFile() != null) out.getParentFile().mkdirs();
			java.io.FileOutputStream fo = new java.io.FileOutputStream(out);
			for (int k = 0; k < #总卷; k++) {
				java.io.File part = new java.io.File(#目录, String.format("pack.part%02d", k + 1));
				if (!part.exists() || part.length() <= 0) { fo.close(); out.delete(); return false; }
				java.io.FileInputStream fi = new java.io.FileInputStream(part);
				byte[] buf = new byte[8192];
				int n;
				while ((n = fi.read(buf)) != -1) fo.write(buf, 0, n);
				fi.close();
			}
			fo.close();
			return out.length() > 0;
		} catch (Throwable t) {
			#<日志工具.记录>("下载辅助 分卷合并异常：" + t.toString());
			return false;
		}
		@end
	结束 方法

	// 递归删除临时目录树
	@静态
	方法 清理目录树(目录 : 文本)
		@code
		try {
			new Object() {
				void del(java.io.File f) {
					if (f == null || !f.exists()) return;
					java.io.File[] kids = f.listFiles();
					if (kids != null) for (java.io.File c : kids) {
						if (c.isDirectory()) del(c); else c.delete();
					}
					f.delete();
				}
			}.del(new java.io.File(#目录));
		} catch (Throwable t) { }
		@end
	结束 方法

	// 1→"01" 两位补零
	@静态
	方法 补零(数 : 整数) : 文本
		@code
		if (#数 < 10) return "0" + #数;
		return "" + #数;
		@end
	结束 方法

	// 当前时间戳文本
	@静态
	方法 时间戳() : 文本
		@code
		return String.valueOf(System.currentTimeMillis());
		@end
	结束 方法

	// 取 zip 内全部顶层目录名（去重，"|" 连接）；根层无目录（散落文件）返回空串
	@静态
	方法 列顶层目录名(路径 : 文本) : 文本
		@code
		try {
			java.util.zip.ZipFile zf = new java.util.zip.ZipFile(#路径);
			java.util.Enumeration e = zf.entries();
			java.util.Set<String> names = new java.util.LinkedHashSet<>();
			while (e.hasMoreElements()) {
				java.util.zip.ZipEntry ze = (java.util.zip.ZipEntry) e.nextElement();
				String n = ze.getName();
				if (n == null) continue;
				n = n.replaceAll("^/", "");
				int slash = n.indexOf('/');
				if (slash > 0) names.add(n.substring(0, slash));
			}
			zf.close();
			java.util.Iterator<String> it = names.iterator();
			StringBuilder sb = new StringBuilder();
			while (it.hasNext()) {
				sb.append(it.next());
				if (it.hasNext()) sb.append("|");
			}
			return sb.toString();
		} catch (Throwable t) {
			#<日志工具.记录>("下载辅助 顶层目录读取：" + t.toString());
			return "";
		}
		@end
	结束 方法

	// 目录是否为可收录的叶子包：存在、是目录、无子目录、至少含一个文件
	@静态
	方法 目录为叶子(路径 : 文本) : 逻辑型
		@code
		try {
			java.io.File d = new java.io.File(#路径);
			if (!d.isDirectory()) return false;
			java.io.File[] fs = d.listFiles();
			if (fs == null || fs.length == 0) return false;
			for (java.io.File c : fs) { if (c.isDirectory()) return false; }
			return true;
		} catch (Throwable t) {
			#<日志工具.记录>("下载辅助 叶子判定：" + t.toString());
			return false;
		}
		@end
	结束 方法

结束 类
