import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/widgets.dart';

// The toolbar host includes the Duo's reserved strip in viewPadding.
bool hasVerticalSystemBar(EdgeInsets viewPadding) =>
    viewPadding.top == 0 && ((viewPadding.left > 0) != (viewPadding.right > 0));

double nativeBottomBarInset(BuildContext context) =>
    PlatformInfo.isIOS26OrHigher() &&
            MediaQuery.viewInsetsOf(context).bottom == 0 &&
            !hasVerticalSystemBar(MediaQuery.viewPaddingOf(context))
        ? 80
        : 0;

Color duoBackgroundColor(BuildContext context) =>
    MediaQuery.platformBrightnessOf(context) == Brightness.dark
        ? const Color(0xFF000000)
        : const Color(0xFFFFFFFF);
