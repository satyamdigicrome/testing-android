import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:hywork/core/constants/app_assets/app_assets.dart';
import 'package:hywork/core/localization/strings/auth_strings.dart';
import 'package:hywork/features/login/cubit/session_cubit.dart';
import 'package:hywork/features/login/screens/login_screen.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/features/login/widgets/auth_button/auth_button.dart';
import 'package:hywork/features/login/widgets/auth_screen_layout/auth_artwork.dart';
import 'package:hywork/features/login/widgets/auth_screen_layout/auth_screen_layout.dart';
import 'package:hywork/features/otp_verification/cubit/otp_verification_cubit.dart';

import 'package:hywork/features/dashboard/cubit/dashboard_navigation_cubit.dart';
import 'package:hywork/features/dashboard/screens/dashboard_screen.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';

import 'package:hywork/features/login/data/auth_repo.dart';
import 'package:hywork/features/otp_verification/data/otp_verification_repo.dart';
import 'package:hywork/features/otp_verification/widgets/otp_code_input/otp_code_input.dart';
import 'package:hywork/features/otp_verification/widgets/otp_countdown/otp_countdown.dart';
import 'package:hywork/features/otp_verification/widgets/otp_destination/otp_destination.dart';
import 'package:hywork/features/otp_verification/widgets/otp_message/otp_message.dart';

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({super.key, required this.phoneNumber})
    : email = null;

  const OtpVerificationScreen.forEmail({super.key, required String this.email})
    : phoneNumber = '';

  final String phoneNumber;
  final String? email;

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  late final AuthRepository _authRepository = context.read<AuthRepository>();

  late final OtpVerificationCubit _verification = OtpVerificationCubit(
    context.read<OtpVerificationRepository>(),
  );

  final _code = TextEditingController();
  final _codeFocus = FocusNode();

  bool _expired = false;
  bool _navigated = false;

  /// How long a refused code stays in its red boxes.
  static const _refusedFor = Duration(milliseconds: 800);

  void _verifyOtp() {
    if (_expired || !_verification.state.canVerify) return;

    FocusScope.of(context).unfocus();

    if (widget.email != null) {
      _verification.verifyEmailOtp(widget.email!);
    } else {
      _verification.verifyOtp(widget.phoneNumber);
    }
  }

  void _onExpired() {
    if (_expired || !mounted) return;

    // A code that is being checked at this moment is left to the server.
    final state = _verification.state;
    if (state.isLoading || state.isVerified) return;

    FocusScope.of(context).unfocus();
    setState(() => _expired = true);
    _code.clear();
    _verification.reset();
  }

  Future<void> _clearRefusedCode() async {
    final refused = _code.text;
    await Future<void>.delayed(_refusedFor);
    if (!mounted || _expired || _code.text != refused) return;

    _code.clear();
    _codeFocus.requestFocus();
  }

  Future<bool> _resendOtp() async {
    if (_verification.state.isLoading || _verification.state.isVerified) {
      return false;
    }

    try {
      if (widget.email != null) {
        await _authRepository.requestEmailOtp(widget.email!);
      } else {
        await _authRepository.requestOtp(widget.phoneNumber);
      }

      if (!mounted) return false;

      setState(() => _expired = false);
      _code.clear();
      _verification.reset();
      _codeFocus.requestFocus();
      AppToast.success(context, AuthStrings.newCodeSent);

      return true;
    } on DioException catch (error) {
      if (!mounted) return false;

      final message = error.response?.statusCode == 429
          ? 'درخواست‌ها زیاد است. بعداً دوباره تلاش کنید.'
          : 'ارسال دوباره کد ممکن نشد. دوباره تلاش کنید.';

      _showError(message);
      return false;
    } catch (_) {
      if (!mounted) return false;

      _showError('ارسال دوباره کد ممکن نشد. دوباره تلاش کنید.');
      return false;
    }
  }

  void _showError(String message) {
    AppToast.error(context, message);
  }

  void _openHome() {
    if (_navigated || !mounted) return;
    _navigated = true;
    FocusScope.of(context).unfocus();

    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(
        builder: (_) => const DashboardScreen(initialTab: DashboardTab.home),
      ),
      (_) => false,
    );
  }

  @override
  void dispose() {
    _verification.close();
    _code.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SessionCubit, SessionState>(
      listener: (context, session) {
        if (!_verification.state.isVerified || _navigated) return;
        if (session.status == SessionStatus.authenticated) {
          _openHome();
        } else if (session.status == SessionStatus.failure) {
          _showError(AuthStrings.sessionRestoreFailed);
        } else if (session.status == SessionStatus.unauthenticated) {
          _navigated = true;
          Navigator.of(context).pushAndRemoveUntil<void>(
            MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
            (_) => false,
          );
        }
      },
      child: BlocConsumer<OtpVerificationCubit, OtpVerificationState>(
        bloc: _verification,
        listenWhen: (previous, state) =>
            previous.isVerified != state.isVerified ||
            previous.isRefused != state.isRefused,
        listener: (context, state) {
          if (state.isVerified) {
            context.read<SessionCubit>().restore();
          } else if (state.isRefused) {
            _clearRefusedCode();
          }
        },
        builder: (context, state) {
          final session = context.watch<SessionCubit>().state;
          final checking = session.status == SessionStatus.checking;
          final email = widget.email;
          final busy = state.isLoading || checking;
          return PopScope(
            canPop: !busy,
            child: AuthScreenLayout(
              illustration: AppAssets.otpIllustration,
              illustrationScale: .8,
              glow: state.isVerified
                  ? (AppColors.authAccepted, AuthGlow.code.$2)
                  : AuthGlow.code,
              title: AuthStrings.enterOtp,
              subtitle: email == null
                  ? AuthStrings.codeSentToPhone
                  : AuthStrings.codeSentToEmail,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: OtpDestination(
                    text: email ?? _spacedPhone(widget.phoneNumber),
                    isEmail: email != null,
                    label: email == null
                        ? AuthStrings.editPhone
                        : AuthStrings.editEmail,
                    onTap: busy || state.isVerified
                        ? null
                        : () => Navigator.of(context).maybePop(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Column(
                    children: [
                      OtpCodeInput(
                        controller: _code,
                        focusNode: _codeFocus,
                        label: AuthStrings.codeFor(email ?? widget.phoneNumber),
                        status: state.isVerified
                            ? OtpCodeStatus.accepted
                            : state.isRefused
                            ? OtpCodeStatus.refused
                            : state.isLoading || _expired
                            ? OtpCodeStatus.locked
                            : OtpCodeStatus.entry,
                        onChanged: _verification.changeCode,
                        onCompleted: _verifyOtp,
                      ),
                      OtpMessage(
                        _expired ? AuthStrings.codeExpired : state.errorMessage,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: OtpCountdown(
                    onResend: _resendOtp,
                    onExpired: _onExpired,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: AuthButton(
                    label: state.isVerified
                        ? AuthStrings.retrySession
                        : AuthStrings.continueLabel,
                    isLoading: busy,
                    onPressed: busy
                        ? null
                        : state.isVerified
                        ? () => context.read<SessionCubit>().restore()
                        : state.canVerify && !state.isRefused && !_expired
                        ? _verifyOtp
                        : null,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// "+98 9121234567" as "+98 912 123 4567".
String _spacedPhone(String phone) => phone.replaceFirstMapped(
  RegExp(r'^(\+98) ?(.{3})(.{3})(.{4})$'),
  (part) => '${part[1]} ${part[2]} ${part[3]} ${part[4]}',
);
