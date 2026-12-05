import 'package:flutter/widgets.dart';

/// Motion baseline shared with the design canvases.
class NdMotion {
  NdMotion._();

  /// Dialogs, chat panel, toasts: 200 ms, 8 px shift plus fade.
  static const Curve enter = Cubic(0.23, 1, 0.32, 1);
  static const Duration enterDuration = Duration(milliseconds: 200);
  static const double enterOffset = 8;

  /// Button press: scale to 0.97.
  static const double pressScale = 0.97;
  static const Duration pressDuration = Duration(milliseconds: 100);

  /// Switch knob.
  static const Duration toggleDuration = Duration(milliseconds: 150);

  /// With the system "reduce motion" setting only opacity changes remain.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeOf(context)?.disableAnimations ?? false;
}
