import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_app_template/core/res/gen/assets.gen.dart';
import 'package:flutter_app_template/core/use_cases/images/save_image_to_media_folder.dart';
import 'package:flutter_app_template/core/widgets/images/image_viewer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class _FakeSaveImageToMediaFolder implements SaveImageToMediaFolder {
  Uint8List? savedBytes;

  @override
  Future<void> call(Uint8List imageBytes) async {
    savedBytes = imageBytes;
  }
}

void main() {
  final imagePath = Assets.images.neko.path;

  Future<Uint8List?> save(
    WidgetTester tester, {
    List<File> files = const [],
    List<String> assetNames = const [],
  }) async {
    final fake = _FakeSaveImageToMediaFolder();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [saveImageToMediaFolderProvider.overrideWithValue(fake)],
        child: MaterialApp(
          home: ImageViewer(
            urls: const [],
            files: files,
            assetNames: assetNames,
            initialPage: 0,
          ),
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.more_horiz));
    await tester.pumpAndSettle();
    await tester.tap(find.text('写真を保存する'));
    await tester.pumpAndSettle();

    /// ファイルの読み込みは実時間で進むため、完了するまで交互に進める
    for (var i = 0; i < 50 && fake.savedBytes == null; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    return fake.savedBytes;
  }

  testWidgets('アセットの画像を元のデータのまま保存できること', (tester) async {
    final bytes = await save(tester, assetNames: [imagePath]);
    expect(bytes, File(imagePath).readAsBytesSync());
  });

  testWidgets('ファイルの画像を元のデータのまま保存できること', (tester) async {
    final bytes = await save(tester, files: [File(imagePath)]);
    expect(bytes, File(imagePath).readAsBytesSync());
  });
}
