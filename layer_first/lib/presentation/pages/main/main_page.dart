import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../utils/tab_tap_operation_provider.dart';
import '../github_users/github_users_page.dart';
import '../local_counter/local_counter_page.dart';
import 'tab_navigator.dart';

class MainPage extends HookConsumerWidget {
  const MainPage({super.key});

  static String get pageName => 'main';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final widgets =
        useMemoized<List<(GlobalKey<NavigatorState>, String, Widget)>>(
          () => [
            (
              GlobalKey<NavigatorState>(),
              LocalCounterPage.pageName,
              const LocalCounterPage(),
            ),
            (
              GlobalKey<NavigatorState>(),
              GithubUsersPage.pageName,
              const GithubUsersPage(),
            ),
          ],
        );

    final selectedTabIndexState = useState(0);
    final selectedTabIndex = selectedTabIndexState.value;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) {
          return;
        }
        final navigator = widgets[selectedTabIndex].$1.currentState;
        if (navigator != null && navigator.canPop()) {
          await navigator.maybePop();
          return;
        }

        /// タブの最初の画面で戻る操作をした場合は、アプリを閉じる
        await SystemNavigator.pop();
      },
      child: Scaffold(
        body: IndexedStack(
          index: selectedTabIndex,
          children: List.generate(
            widgets.length,
            (index) => TabNavigator(
              navigatorKey: widgets[index].$1,
              page: widgets[index].$3,
            ),
          ),
        ),
        bottomNavigationBar: NavigationBar(
          onDestinationSelected: (int index) {
            /// 同じタブが選択されたことを通知する
            if (index == selectedTabIndex) {
              final pageName = widgets[index].$2;
              ref
                  .read(tabTapOperationProviders(pageName))
                  .call(TabTapOperationType.duplication);
            }

            /// タブを切り替える
            selectedTabIndexState.value = index;
          },
          selectedIndex: selectedTabIndex,
          destinations: const <Widget>[
            NavigationDestination(
              selectedIcon: Icon(Icons.home),
              icon: Icon(Icons.home_outlined),
              label: 'タブ1',
            ),
            NavigationDestination(
              selectedIcon: Icon(Icons.people),
              icon: Icon(Icons.people_outlined),
              label: 'タブ2',
            ),
          ],
        ),
      ),
    );
  }
}
