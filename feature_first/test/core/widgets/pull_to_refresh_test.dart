import 'package:flutter_app_template/core/widgets/pull_to_refresh/pull_to_refresh.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('追加読み込みの開始前に画面が破棄された場合、onLoadMoreを呼ばないこと', (tester) async {
    var isCalled = false;
    await tester.pumpWidget(
      MaterialApp(
        home: PullToRefresh(
          onLoadMore: () async => isCalled = true,
          slivers: [
            SliverList.builder(
              itemCount: 50,
              itemBuilder: (_, index) => SizedBox(
                height: 50,
                child: Text('$index'),
              ),
            ),
          ],
        ),
      ),
    );

    /// 末尾までスクロールして、読み込みが始まる前に画面を破棄する
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -5000));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));

    expect(isCalled, isFalse);
  });
}
