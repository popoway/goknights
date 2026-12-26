import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart' show MaterialPageRoute;

PageRoute<T> adaptivePageRoute<T>({
  required WidgetBuilder builder,
  String? title,
  bool fullscreenDialog = false,
}) {
  if (PlatformInfo.isIOS) {
    return CupertinoPageRoute<T>(
      builder: builder,
      title: title,
      fullscreenDialog: fullscreenDialog,
    );
  }
  return MaterialPageRoute<T>(
    builder: builder,
    fullscreenDialog: fullscreenDialog,
  );
}
