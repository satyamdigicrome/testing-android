import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/localization/strings/auth_strings.dart';

import 'package:hywork/features/login/data/auth_repo.dart';
import 'package:hywork/features/login/data/google_id_token_service.dart';

import 'login_event.dart';
import 'login_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repository) : super(const AuthInitial()) {
    on<OtpRequested>(_onOtpRequested);
    on<EmailOtpRequested>(_onEmailOtpRequested);
    on<GoogleSignInRequested>(_onGoogleSignInRequested);
  }

  final AuthRepository _repository;

  Future<void> _onOtpRequested(OtpRequested event, Emitter<AuthState> emit) =>
      _requestOtp(event.phone, emit);

  Future<void> _onEmailOtpRequested(
    EmailOtpRequested event,
    Emitter<AuthState> emit,
  ) => _requestOtp(event.email, emit, useEmail: true);

  Future<void> _onGoogleSignInRequested(
    GoogleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthLoading) return;

    emit(const AuthLoading(google: true));

    try {
      final signedIn = await _repository.signInWithGoogle();
      emit(signedIn ? const GoogleSignInSucceeded() : const AuthInitial());
    } on GoogleSignInUnavailable {
      emit(const AuthFailure(AuthStrings.googleUnavailable));
    } on DioException catch (error) {
      emit(AuthFailure(_googleError(error)));
    } catch (_) {
      emit(const AuthFailure(AuthStrings.googleFailed));
    }
  }

  String _googleError(DioException error) {
    final status = error.response?.statusCode;
    switch (status) {
      case 401:
        return AuthStrings.googleFailed;
      case 403:
        return AuthStrings.accountSuspended;
      case 409:
        return AuthStrings.googleAccountConflict;
      case 503:
        return AuthStrings.googleUnavailable;
      case 429:
        return AuthStrings.tooManyAttempts;
      case 500:
      case 502:
        return AuthStrings.serverUnavailable;
      default:
        return status == null
            ? AuthStrings.connectionFailed
            : AuthStrings.googleFailed;
    }
  }

  Future<void> _requestOtp(
    String identifier,
    Emitter<AuthState> emit, {
    bool useEmail = false,
  }) async {
    if (state is AuthLoading) return;

    emit(const AuthLoading());

    try {
      final value = useEmail
          ? await _repository.requestEmailOtp(identifier)
          : await _repository.requestOtp(identifier);

      emit(
        useEmail ? EmailOtpRequestAccepted(value) : OtpRequestAccepted(value),
      );
    } on FormatException {
      emit(
        AuthFailure(
          useEmail ? AuthStrings.invalidEmail : AuthStrings.invalidPhone,
        ),
      );
    } on DioException catch (error) {
      emit(AuthFailure(_networkError(error, useEmail: useEmail)));
    } catch (_) {
      emit(const AuthFailure(AuthStrings.otpRequestFailed));
    }
  }

  String _networkError(DioException error, {required bool useEmail}) {
    final status = error.response?.statusCode;
    if (status == 503 || status == 429) {
      final body = error.response?.data;
      final message = body is Map ? body['message'] : null;
      if (message is String && message.trim().isNotEmpty) {
        return message.trim();
      }
    }
    switch (status) {
      case 400:
      case 422:
        return useEmail ? AuthStrings.invalidEmail : AuthStrings.invalidPhone;
      case 429:
        return AuthStrings.tooManyAttempts;
      case 500:
      case 502:
      case 503:
        return AuthStrings.serverUnavailable;
      default:
        return AuthStrings.connectionFailed;
    }
  }
}
