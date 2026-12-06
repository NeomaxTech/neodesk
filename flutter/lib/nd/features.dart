/// NeoDesk switches for our screens and for RustDesk features the design
/// hides. Upstream code stays in place behind them, so monthly merges with
/// RustDesk stay cheap and any screen can be switched back while testing.
class NdFeatures {
  /// Our desktop screens: main window, settings, connection window, the
  /// technician's session bar.
  static const bool screens = true;
}

/// Layout facts upstream's canvas maths needs from our screens.
class NdLayout {
  /// Height of our bar above the remote screen on the phone, status bar
  /// included; 0 when upstream's layout is in use. The canvas starts below it.
  static double sessionTopInset = 0;
}
