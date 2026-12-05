/// NeoDesk switches for our screens and for RustDesk features the design
/// hides. Upstream code stays in place behind them, so monthly merges with
/// RustDesk stay cheap and any screen can be switched back while testing.
class NdFeatures {
  /// Our desktop screens: main window, settings, connection window, the
  /// technician's session bar.
  static const bool screens = true;
}
