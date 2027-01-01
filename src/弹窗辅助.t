/*
	弹窗辅助 · 6.9
	- 纯 Java 无状态静态工具：把系统 AlertDialog 统一暗色化，贴合软件暗夜主题。
	- 供各窗口 @code 内跨类调用：#<弹窗辅助.暗色化>(对话框对象)。
	- 做法：窗口背景换成暗色圆角卡片渐变；递归遍历内部视图，正文/标题/勾选列表条目文字近白，按钮自绘次灰圆角底。
	- 注意：MultiChoiceItems / setItems 这类列表条目在 show 后才异步绑定，需延迟复刷并遍历对话框 ListView，否则条目文字仍是主题默认暗色。
*/

@全局类
类 弹窗辅助

	// 递归遍历根视图，把按钮与文字统一染成近白；density 用于按钮圆角
	@静态
	方法 遍历染色(根视图 : 对象, 密度 : 对象)
		@code
		final android.view.View root = (android.view.View) #根视图;
		final float density = #密度 == null ? 1.0f : (Float) #密度;
		if (root == null) return;
		new Object() {
			void walk(android.view.View v) {
				if (v == null) return;
				if (v instanceof android.widget.Button) {
					android.widget.Button btn = (android.widget.Button) v;
					btn.setTextColor(0xFFF2F4F7);
					android.graphics.drawable.GradientDrawable bg = new android.graphics.drawable.GradientDrawable();
					bg.setShape(android.graphics.drawable.GradientDrawable.RECTANGLE);
					bg.setCornerRadius(12 * density);
					bg.setColor(0xFF2A2D34);
					bg.setStroke((int) (1 * density), 0x12FFFFFF);
					btn.setBackground(bg);
				} else if (v instanceof android.widget.TextView) {
					((android.widget.TextView) v).setTextColor(0xFFF2F4F7);
				}
				if (v instanceof android.view.ViewGroup) {
					android.view.ViewGroup g = (android.view.ViewGroup) v;
					for (int i = 0; i < g.getChildCount(); i++) walk(g.getChildAt(i));
				}
			}
		}.walk(root);
		@end
	结束 方法

	// 将一个系统对话框按暗夜主题暗色化；入参为 android.app.Dialog，可空
	@静态
	方法 暗色化(对话框 : 对象)
		@code
		try {
			final android.app.Dialog d = (android.app.Dialog) #对话框;
			if (d == null) return;
			final android.view.Window w = d.getWindow();
			if (w == null) return;
			final android.content.Context ctx = d.getContext();
			final float density = ctx.getResources().getDisplayMetrics().density;
			// 暗色卡片底：与下载遮罩同一套渐变 #23252C → #181A1F，圆角 16dp，浅色细描边
			android.graphics.drawable.GradientDrawable card = new android.graphics.drawable.GradientDrawable();
			card.setShape(android.graphics.drawable.GradientDrawable.RECTANGLE);
			card.setCornerRadius(16 * density);
			card.setColors(new int[]{0xFF23252C, 0xFF181A1F});
			card.setStroke((int) (1 * density), 0x16FFFFFF);
			w.setBackgroundDrawable(card);
			final android.view.View decor = w.getDecorView();
			final android.app.AlertDialog ad = (d instanceof android.app.AlertDialog) ? (android.app.AlertDialog) d : null;
			// 立即染一次标题/正文/按钮
			#<弹窗辅助.遍历染色>(decor, density);
			// 勾选/列表条目 show 后才异步绑定，延迟复刷两次，确保首屏条目文字染近白
			Runnable repaint = new Runnable() {
				public void run() {
					if (d == null || !d.isShowing() || decor == null) return;
					#<弹窗辅助.遍历染色>(decor, density);
					if (ad != null) {
						android.widget.ListView lv = ad.getListView();
						if (lv != null) {
							for (int i = 0; i < lv.getChildCount(); i++) {
								#<弹窗辅助.遍历染色>(lv.getChildAt(i), density);
							}
						}
					}
				}
			};
			decor.postDelayed(repaint, 120);
			decor.postDelayed(repaint, 300);
			// 宽度按屏宽 0.85 约束
			w.setLayout((int) (ctx.getResources().getDisplayMetrics().widthPixels * 0.85), android.view.WindowManager.LayoutParams.WRAP_CONTENT);
		} catch (Throwable t) {
			#<日志工具.记录>("弹窗辅助 暗色化：" + t.toString());
		}
		@end
	结束 方法

结束 类
