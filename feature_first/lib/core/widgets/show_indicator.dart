import 'package:material_ui/material_ui.dart';

void showIndicator(BuildContext context) => showGeneralDialog(
  context: context,
  transitionDuration: const Duration(milliseconds: 300),
  barrierColor: Colors.black.withValues(alpha: 0.5),
  pageBuilder: (context, animation, secondaryAnimation) {
    // 戻る操作でインジケータだけが閉じると、dismissIndicatorが元の画面を閉じてしまうため無効にする
    return const PopScope(
      canPop: false,
      child: Center(
        child: CircularProgressIndicator(),
      ),
    );
  },
);

void dismissIndicator(BuildContext context) =>
    Navigator.of(context, rootNavigator: true).pop();
