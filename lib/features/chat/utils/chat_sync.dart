abstract final class ChatSync {
  static const messagePollInterval = Duration(seconds: 4);

  static const detailsPollInterval = Duration(seconds: 24);

  static const maxGapPages = 5;

  static const peerTypingTimeout = Duration(seconds: 5);
}
