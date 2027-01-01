/*
	下载辅助 · 6.9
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
				if (it.hasNext()) sb.append("\n");
			}
			return sb.toString();
		} catch (Throwable t) {
			#<日志工具.记录>("下载辅助 顶层目录读取：" + t.toString());
			return "";
		}
		@end
	结束 方法

	// 目录是否为可收录的包：存在、是目录、递归含至少一个非空文件（不再要求无子目录）；分步状态落日志便于真机定位
	@静态
	方法 目录为叶子(路径 : 文本) : 逻辑型
		@code
		try {
			java.io.File root = new java.io.File(#路径);
			final boolean[] found = {false};
			if (root.isDirectory()) {
				new Object() {
					void scan(java.io.File f) {
						java.io.File[] kids = f.listFiles();
						if (kids == null) return;
						for (java.io.File c : kids) {
							if (c.isDirectory()) { scan(c); }
							else if (c.length() > 0) { found[0] = true; }
						}
					}
				}.scan(root);
			}
			java.io.File[] probe = root.isDirectory() ? root.listFiles() : null;
			int len = (probe == null) ? -1 : probe.length;
			#<日志工具.记录>("目录为叶子 诊断：isDir=" + root.isDirectory() + " 子项数=" + len + " 含文件=" + found[0] + " 路径=" + #路径);
			return root.isDirectory() && found[0];
		} catch (Throwable t) {
			#<日志工具.记录>("下载辅助 叶子判定：" + t.toString());
			return false;
		}
		@end
	结束 方法

	// 列出母目录下全部子目录名（"|" 分隔），用于解压前后快照对比
	@静态
	方法 列子目录名(母目录 : 文本) : 文本
		@code
		try {
			java.io.File d = new java.io.File(#母目录);
			java.io.File[] fs = d.listFiles();
			if (fs == null) return "";
			java.util.Set<String> set = new java.util.LinkedHashSet<>();
			for (java.io.File f : fs) { if (f.isDirectory()) set.add(f.getName()); }
			java.util.Iterator<String> it = set.iterator();
			StringBuilder sb = new StringBuilder();
			while (it.hasNext()) { sb.append(it.next()); if (it.hasNext()) sb.append("\n"); }
			return sb.toString();
		} catch (Throwable t) {
			#<日志工具.记录>("下载辅助 列子目录：" + t.toString());
			return "";
		}
		@end
	结束 方法

	// 工程内自实现 ZIP 解压（替代内置黑盒组件）：逐条目落盘、统计文件数与字节数、写日志；返回是否至少落盘 1 个文件
	@静态
	方法 解压ZIP(zip路径 : 文本, 目标目录 : 文本) : 逻辑型
		@code
		try {
			java.io.File dest = new java.io.File(#目标目录);
			if (!dest.exists()) dest.mkdirs();
			java.util.zip.ZipFile zf = new java.util.zip.ZipFile(#zip路径);
			java.util.Enumeration e = zf.entries();
			int files = 0;
			long bytes = 0;
			while (e.hasMoreElements()) {
				java.util.zip.ZipEntry ze = (java.util.zip.ZipEntry) e.nextElement();
				String name = ze.getName();
				if (name == null) continue;
				name = name.replaceAll("^/", "");
				if (name.contains("..")) continue;
				java.io.File f = new java.io.File(dest, name);
				if (ze.isDirectory()) { f.mkdirs(); continue; }
				java.io.File parent = f.getParentFile();
				if (parent != null) parent.mkdirs();
				java.io.InputStream in = zf.getInputStream(ze);
				java.io.FileOutputStream out = new java.io.FileOutputStream(f);
				byte[] buf = new byte[8192];
				int n; long s = 0;
				while ((n = in.read(buf)) != -1) { out.write(buf, 0, n); s += n; }
				out.flush();
				out.close();
				in.close();
				files++;
				bytes += s;
			}
			zf.close();
			#<日志工具.记录>("解压ZIP：落盘文件=" + files + " 字节=" + bytes);
			return files > 0;
		} catch (Throwable t) {
			#<日志工具.记录>("解压ZIP 异常：" + t.toString());
			return false;
		}
		@end
	结束 方法

	// 文件大小转文本（字节），供诊断日志
	@静态
	方法 文件大小文本(路径 : 文本) : 文本
		@code
		try { return String.valueOf(new java.io.File(#路径).length()); }
		catch (Throwable t) { return "-1"; }
		@end
	结束 方法

	// 在母目录下统计「解压前不存在、且至少含一个文件」的目录数（兜底校验，规避落盘名与清单名不一致）
	@静态
	方法 新增叶子目录数(母目录 : 文本, 解压前清单 : 文本) : 整数
		@code
		try {
			java.util.Set<String> before = new java.util.HashSet<>();
			for (String s : #解压前清单.split("\n")) { if (s.length() > 0) before.add(s); }
			java.io.File d = new java.io.File(#母目录);
			java.io.File[] fs = d.listFiles();
			if (fs == null) return 0;
			int count = 0;
			for (java.io.File f : fs) {
				if (!f.isDirectory()) continue;
				if (before.contains(f.getName())) continue;
				java.io.File[] inner = f.listFiles();
				if (inner != null && inner.length > 0) count++;
			}
			return count;
		} catch (Throwable t) {
			#<日志工具.记录>("下载辅助 新增叶子统计：" + t.toString());
			return 0;
		}
		@end
	结束 方法

结束 类
