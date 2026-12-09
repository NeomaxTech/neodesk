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

/// Where upstream's event loop hands our screens what they listen for.
class NdHooks {
  /// The peer of a session offers a file, by peer id: {id, name, path, size}.
  static final Map<String, void Function(Map<String, dynamic> evt)> fileOffer = {};

  /// On the shared side: our file offers' states and transfer progress.
  static void Function(Map<String, dynamic> evt)? cmFileLog;

  /// On the shared side: files the technician sends and their progress.
  static void Function(Map<String, dynamic> evt)? cmIncomingLog;

  /// On the shared side: a chat message from a connected client, by its conn id.
  static void Function(int id, String text)? chatIn;

  /// On the shared side: a reply typed in the chat notification, by conn id.
  static void Function(int id, String text)? chatReply;
}
