import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'presentation/pages/main/main_page.dart';
import 'presentation/widgets/have_scroll_bar_behavior.dart';
import 'utils/navigator_key_provider.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'テンプレアプリ',
      navigatorKey: ref.watch(navigatorKeyProvider),
      scrollBehavior: const HaveScrollBarBehavior(),
      debugShowCheckedModeBanner: false,
      supportedLocales: const [
        Locale('ja', 'JP'),
      ],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const MainPage(),
      // material_uiへ未移行のパッケージにテーマとローカライズを渡すためのブリッジ。
      // 依存パッケージの移行が完了したら削除する
      builder: (context, child) {
        // ignore: deprecated_member_use
        return MaterialUiCompatibilityBridge(child: child!);
      },
    );
  }
}
