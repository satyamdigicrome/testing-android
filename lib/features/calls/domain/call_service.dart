import 'package:hywork/features/calls/domain/call_session.dart';

abstract interface class CallService {
  CallSession get current;
  Stream<CallSession> get sessions;
  Future<void> start({required String contactId, required CallType type});
  Future<void> accept();

  Future<void> end();
  Future<void> setMicrophoneMuted(bool muted);
  Future<void> setSpeakerEnabled(bool enabled);
  Future<void> setCameraEnabled(bool enabled);
  Future<void> switchCamera();
  Future<void> dispose();
}
