/*
	开机自启 —— 广播接收器
	- 只在设置页「守护开关」为真时，开机后把自检守护服务重新拉起。
	- 守护关闭时不启动，避免无谓的后台常驻。
	- 需要 RECEIVE_BOOT_COMPLETED 权限，并在清单里注册 BOOT_COMPLETED 接收器。
*/

@附加权限("android.permission.RECEIVE_BOOT_COMPLETED")
@附加清单([[
<receiver
	android:name=".BootReceiver"
	android:enabled="true"
	android:exported="true">
	<intent-filter>
		<action android:name="android.intent.action.BOOT_COMPLETED" />
		<action android:name="android.intent.action.QUICKBOOT_POWERON" />
	</intent-filter>
</receiver>
]])
@输出名("BootReceiver")
@导入Java("android.content.Intent")
类 开机自启 : 广播接收器

	事件 开机自启 : 接收到广播(环境 : 安卓环境, 数据 : 启动信息)
		共享数据.初始化(环境, "语音包替换器")
		如果 共享数据.取文本("守护开关", "假") != "真" 则
			日志工具.记录("开机广播：守护已关闭，不启动服务")
			返回
		结束 如果
		日志工具.记录("开机广播：拉起自检守护")
		拉起守护(环境)
	结束 事件

	// ===== 用显式组件名启动守护服务（接收器里没有窗口的启动服务封装） =====
	方法 拉起守护(环境 : 安卓环境)
		@code
		try {
			Intent it = new Intent();
			it.setClassName(#环境, "anceer.yuyinbaotihuanqi.v40", "anceer.yuyinbaotihuanqi.v40.自检守护");
			#环境.startService(it);
		} catch (Throwable t) {
			#<日志工具.记录>("开机自启.t 异常：" + t.toString());
			try {
				java.lang.Class<?> c = java.lang.Class.forName(#环境.getPackageName() + ".自检守护");
				Intent it2 = new Intent(#环境, c);
				#环境.startService(it2);
			} catch (Throwable t2) {
				#<日志工具.记录>("开机自启.t 异常：" + t2.toString()); }
		}
		@end
	结束 方法

结束 类
