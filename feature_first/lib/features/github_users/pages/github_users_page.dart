import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/custom_hooks/use_effect_once.dart';
import '../../../core/extensions/context_extension.dart';
import '../../../core/extensions/exception_extension.dart';
import '../../../core/extensions/scroll_controller_extension.dart';
import '../../../core/utils/logger.dart';
import '../../../core/utils/tab_tap_operation_provider.dart';
import '../../../core/widgets/images/thumbnail.dart';
import '../../../core/widgets/pull_to_refresh/pull_to_refresh.dart';
import '../use_cases/github_users_controller.dart';
import 'widgets/error_message.dart';

class GithubUsersPage extends HookConsumerWidget {
  const GithubUsersPage({super.key});
  static String get pageName => 'github_users';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final githubUsers = ref.watch(githubUsersControllerProvider);
    final scrollController = useScrollController();

    final tabTapOperation = ref.watch(tabTapOperationProviders(pageName));

    useEffectOnce(() {
      /// 同じタブが選択された場合、上にスクロールする
      tabTapOperation.addListener((value) {
        if (value == TabTapOperationType.duplication) {
          scrollController.animateToTop();
        }
      });
      return null;
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Github Users',
          style: context.subtitleStyle.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: githubUsers.when(
        data: (items) {
          return PullToRefresh(
            controller: scrollController,
            onRefresh: () async {
              ref.invalidate(githubUsersControllerProvider);
              // 失敗した場合はasyncValue側でエラーを表示する
              try {
                await ref.read(githubUsersControllerProvider.future);
              } on Exception catch (e) {
                logger.shout(e);
              }
            },
            onLoadMore: () async {
              try {
                await ref
                    .read(githubUsersControllerProvider.notifier)
                    .onFetchMore();
              } on Exception catch (e) {
                if (context.mounted) {
                  context.showSnackBar(
                    e.errorMessage,
                    backgroundColor: Colors.grey,
                  );
                }
              }
            },
            slivers: [
              SliverList(
                delegate: SliverChildBuilderDelegate((
                  BuildContext context,
                  int index,
                ) {
                  final data = items[index];
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        leading: CircleThumbnail(size: 40, url: data.avatarUrl),
                        title: Text(data.login, style: context.bodyStyle),
                        subtitle: Text(
                          data.htmlUrl ?? '-',
                          style: context.smallStyle,
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          final url = data.htmlUrl;
                          if (url != null) {
                            launchUrl(Uri.parse(url));
                          }
                        },
                      ),
                      const Divider(height: 1),
                    ],
                  );
                }, childCount: items.length),
              ),
            ],
          );
        },
        error: (e, _) => ErrorMessage(
          message: e.toString(),
          onTapRetry: () {
            ref.invalidate(githubUsersControllerProvider);
          },
        ),
        loading: () => const Center(child: CupertinoActivityIndicator()),
      ),
    );
  }
}
