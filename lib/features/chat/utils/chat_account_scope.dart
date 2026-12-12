import 'package:hywork/features/login/cubit/session_cubit.dart';

class ChatAccountScope {
  ChatAccountScope.capture(SessionCubit session)
    : _session = session,
      _userId = session.state.userId,
      _accountRevision = session.state.accountRevision;

  final SessionCubit _session;
  final String? _userId;
  final int _accountRevision;

  bool isCurrent() {
    if (_session.isClosed) return false;
    final state = _session.state;
    return state.status == SessionStatus.authenticated &&
        !state.isLoggingOut &&
        !state.logoutCleanupRequired &&
        state.userId != null &&
        state.userId == _userId &&
        state.accountRevision == _accountRevision;
  }

  String? currentUserId() => isCurrent() ? _session.state.userId : null;
}

ChatAccountScope? captureChatAccountScope(SessionCubit? session) {
  if (session == null) return null;
  return ChatAccountScope.capture(session);
}
