import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/res/theme.dart';
import 'core/router/router.dart';
import 'core/widgets/have_scroll_bar_behavior.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'テンプレアプリ', // TODO(shohei): アプリ名を設定
      /// スクロールバーをデフォルトで付与したい場合は設定する
      scrollBehavior: const HaveScrollBarBehavior(),

      theme: getAppTheme(),
      darkTheme: getAppThemeDark(),
      debugShowCheckedModeBanner: false,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [
        Locale('ja', 'JP'),
      ],
      routeInformationParser: router.routeInformationParser,
      routerDelegate: router.routerDelegate,
      routeInformationProvider: router.routeInformationProvider,
      // material_uiへ未移行のパッケージにテーマとローカライズを渡すためのブリッジ。
      // 依存パッケージの移行が完了したら削除する
      builder: (context, child) {
        // ignore: deprecated_member_use
        return MaterialUiCompatibilityBridge(child: child!);
      },
    );
  }
}
