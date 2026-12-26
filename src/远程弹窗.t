/*
	远程弹窗 —— 纯提示型公告 / 通知弹窗（只展示信息，不跳转外链、不做行动按钮）
	- 启动时后台拉取 notice.txt，按配置决定是否弹窗、标题、正文
	- 同一 id 仅弹一次（once=真），去重状态存共享数据
	- 配置托管：仓库根 notice.txt（与 manifest.txt 同级），纯文本 键=值
	可用字段：
	  show       逻辑型  是否启用弹窗（真 / 假）
	  id         文本    弹窗标识，去重用，改动 id 可再次弹出
	  title      文本    弹窗标题
	  message    文本    弹窗正文，换行写 \n
	  cancelable 逻辑型  是否可点外部 / 返回键关闭，缺省真
	  once       逻辑型  同 id 是否只弹一次，缺省真
*/

@全局类
类 远程弹窗

	// ===== 入口：后台拉取配置，符合条件则在主线程弹窗 =====
	@静态
	方法 检查并显示(环境 : 安卓环境)
		变量 默认地址 : 文本 = "https://gitee.com/anceer/yuyiankdo/raw/master/notice.txt"
		日志工具.记录("检查远程弹窗：" + 默认地址)
		流程处理.提交到新线程运行()
			容错处理()
			变量 网络 : 网络工具
			变量 配置文本 : 文本 = 网络.取网页源码_同步(默认地址, 空, 15000)
			变量 启用 : 逻辑型 = 假
			变量 弹窗标识 : 文本 = ""
			变量 标题 : 文本 = ""
			变量 正文 : 文本 = ""
			变量 可取消 : 逻辑型 = 真
			变量 仅一次 : 逻辑型 = 真
			如果 配置文本.为空() == 假 则
				变量 行数组 : 文本[] = 配置文本.分割文本("\n")
				循环(行数组 -> 行)
					变量 行内容 : 文本 = 行.删首尾空().替换("\r", "")
					如果 行内容.为空() == 假 且 行内容.取文本左边(1) != "#" 则
						变量 分隔 : 整数 = 行内容.寻找文本("=", 0)
						如果 分隔 > 0 则
							变量 键 : 文本 = 行内容.取文本左边(分隔).删首尾空()
							变量 值 : 文本 = 行内容.取文本右边(分隔 + 1).删首尾空()
							值 = 值.替换("\\n", "\n")
							如果 键 == "show" 则
								启用 = 是真值(值)
							否则
								如果 键 == "id" 则
									弹窗标识 = 值
								否则
									如果 键 == "title" 则
										标题 = 值
									否则
										如果 键 == "message" 则
											正文 = 值
										否则
											如果 键 == "cancelable" 则
												可取消 = 是真值(值)
											否则
												如果 键 == "once" 则
													仅一次 = 是真值(值)
												结束 如果
											结束 如果
										结束 如果
									结束 如果
								结束 如果
							结束 如果
						结束 如果
					结束 如果
				结束 循环
			结束 如果
			变量 需要弹 : 逻辑型 = 假
			如果 启用 且 标题.为空() == 假 则
				如果 仅一次 则
					共享数据.初始化(环境, "语音包替换器")
					如果 共享数据.取文本("远程弹窗已看_" + 弹窗标识, "") != 弹窗标识 则
						需要弹 = 真
					结束 如果
				否则
					需要弹 = 真
				结束 如果
			结束 如果
			// 回传局部变量到主线程（闭包捕获）
			变量 回传标识 : 文本 = 弹窗标识
			变量 回传标题 : 文本 = 标题
			变量 回传正文 : 文本 = 正文
			变量 回传可取消 : 逻辑型 = 可取消
			变量 回传仅一次 : 逻辑型 = 仅一次
			变量 回传需要弹 : 逻辑型 = 需要弹
			流程处理.提交到主线程运行2()
				如果 回传需要弹 则
					显示弹窗(环境, 回传标题, 回传正文, 回传可取消)
					如果 回传仅一次 且 回传标识.为空() == 假 则
						共享数据.置文本("远程弹窗已看_" + 回传标识, 回传标识)
					结束 如果
				结束 如果
			结束提交到主线程()
			结束容错()
		结束提交到新线程()
	结束 方法

	// ===== 文本是否为“真”（兼容空值） =====
	@静态
	方法 是真值(值 : 文本) : 逻辑型
		@code
		String v = #值 == null ? "" : #值.trim();
		return v.equals("真");
		@end
	结束 方法

	// ===== 纯提示弹窗：标题 + 正文，单按钮关闭，不跳转外链 =====
	// 弹出动画：decorView 缩放 0.9→1 + 淡入 + 上移 12dp→0（220ms 缓出）
	@静态
	方法 显示弹窗(环境 : 安卓环境, 标题 : 文本, 正文 : 文本, 可取消 : 逻辑型)
		@code
		final android.content.Context ctx = #环境;
		final String title = #标题;
		final String msg = #正文;
		final boolean cancelable = #可取消;
		android.app.AlertDialog.Builder b = new android.app.AlertDialog.Builder(ctx);
		b.setTitle(title == null || title.isEmpty() ? "" : title);
		b.setMessage(msg == null ? "" : msg);
		b.setPositiveButton(#<语言工具.文案>("知道了", "知道了", "OK", "OK", "Понятно", "Entendi", "ٹھیک ہے"), null);
		b.setCancelable(cancelable);
		final android.app.Dialog d = b.show();
		#<弹窗辅助.暗色化>(d);
		final android.view.View decor = d.getWindow().getDecorView();
		final int lift = #<像素操作.DP到PX>(12);
		decor.setScaleX(0.9f);
		decor.setScaleY(0.9f);
		decor.setAlpha(0f);
		decor.setTranslationY((float) lift);
		decor.post(new Runnable() {
			public void run() {
				decor.animate().scaleX(1f).scaleY(1f).alpha(1f).translationY(0f)
					.setDuration(220)
					.setInterpolator(new android.view.animation.DecelerateInterpolator())
					.start();
			}
		});
		@end
	结束 方法

结束 类
