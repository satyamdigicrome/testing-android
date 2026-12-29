import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:hywork/core/constants/app_assets/app_assets.dart';
import 'package:hywork/core/localization/strings/auth_strings.dart';
import 'package:hywork/features/dashboard/cubit/dashboard_navigation_cubit.dart';
import 'package:hywork/features/dashboard/screens/dashboard_screen.dart';
import 'package:hywork/features/login/cubit/session_cubit.dart';
import 'package:hywork/features/otp_verification/screens/otp_verification_screen.dart';
import 'package:hywork/features/login/widgets/auth_button/auth_button.dart';
import 'package:hywork/features/login/widgets/auth_screen_layout/auth_artwork.dart';
import 'package:hywork/features/login/widgets/auth_screen_layout/auth_screen_layout.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';

import 'package:hywork/features/login/data/auth_repo.dart';
import 'package:hywork/features/login/bloc/login_bloc.dart';
import 'package:hywork/features/login/bloc/login_event.dart';
import 'package:hywork/features/login/bloc/login_state.dart';
import 'package:hywork/features/login/widgets/login_phone_field/login_phone_field.dart';
import 'package:hywork/features/login/widgets/login_email_field/login_email_field.dart';
import 'package:hywork/features/login/widgets/login_other_ways/login_other_ways.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key}) : useEmail = false;

  const LoginScreen.email({super.key}) : useEmail = true;

  final bool useEmail;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  bool _awaitingSession = false;
  bool _navigated = false;

  @override
  void dispose() {
    _identifier.dispose();
    super.dispose();
  }

  void _requestOtp(BuildContext context) {
    final bloc = context.read<AuthBloc>();

    if (bloc.state is AuthLoading) return;
    if (_form.currentState?.validate() != true) return;

    FocusScope.of(context).unfocus();

    final identifier = _identifier.text.trim();

    bloc.add(
      widget.useEmail
          ? EmailOtpRequested(identifier)
          : OtpRequested(identifier),
    );
  }

  void _signInWithGoogle(BuildContext context) {
    final bloc = context.read<AuthBloc>();

    if (bloc.state is AuthLoading || _awaitingSession) return;

    FocusScope.of(context).unfocus();
    bloc.add(const GoogleSignInRequested());
  }

  void _openHome() {
    if (_navigated || !mounted) return;
    _navigated = true;

    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(
        builder: (_) => const DashboardScreen(initialTab: DashboardTab.home),
      ),
      (_) => false,
    );
  }

  void _onSessionChanged(BuildContext context, SessionState session) {
    if (!_awaitingSession || _navigated) return;

    if (session.status == SessionStatus.authenticated) {
      _openHome();
    } else if (session.status == SessionStatus.failure ||
        session.status == SessionStatus.unauthenticated) {
      setState(() => _awaitingSession = false);
      AppToast.error(context, AuthStrings.sessionRestoreFailed);
    }
  }

  void _openEmail(BuildContext context) {
    FocusScope.of(context).unfocus();

    Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => const LoginScreen.email()));
  }

  void _onAuthStateChanged(BuildContext context, AuthState state) {
    if (state is OtpRequestAccepted) {
      Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => OtpVerificationScreen(
            phoneNumber: '+98 ${state.phone.substring(1)}',
          ),
        ),
      );
    }

    if (state is EmailOtpRequestAccepted) {
      Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => OtpVerificationScreen.forEmail(email: state.email),
        ),
      );
    }

    if (state is GoogleSignInSucceeded) {
      setState(() => _awaitingSession = true);
      context.read<SessionCubit>().restore();
    }

    if (state is AuthFailure) {
      AppToast.error(context, state.message);
    }
  }

  Widget _buildLayout(BuildContext context, AuthState state) {
    final googleBusy =
        (state is AuthLoading && state.google) || _awaitingSession;
    final isLoading = state is AuthLoading || googleBusy;
    void onSubmitted() => _requestOtp(context);

    return AuthScreenLayout(
      illustration: AppAssets.loginIllustration,
      glow: AuthGlow.login,
      title: widget.useEmail ? AuthStrings.emailTitle : AuthStrings.loginTitle,
      subtitle: widget.useEmail
          ? AuthStrings.emailSubtitle
          : AuthStrings.loginSubtitle,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 22),
          child: Form(
            key: _form,
            autovalidateMode: AutovalidateMode.onUserInteractionIfError,
            child: widget.useEmail
                ? LoginEmailField(
                    controller: _identifier,
                    onSubmitted: onSubmitted,
                  )
                : LoginPhoneField(
                    controller: _identifier,
                    onSubmitted: onSubmitted,
                  ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: AuthButton(
            label: AuthStrings.getCode,
            isLoading: isLoading && !googleBusy,
            onPressed: isLoading ? null : onSubmitted,
          ),
        ),
        if (!widget.useEmail)
          Padding(
            padding: const EdgeInsets.only(top: 22),
            child: LoginOtherWays(
              googleBusy: googleBusy,
              onGoogle: isLoading ? null : () => _signInWithGoogle(context),
              onEmail: isLoading ? null : () => _openEmail(context),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AuthBloc(context.read<AuthRepository>()),
      child: BlocListener<SessionCubit, SessionState>(
        listener: _onSessionChanged,
        child: BlocConsumer<AuthBloc, AuthState>(
          listener: _onAuthStateChanged,
          builder: _buildLayout,
        ),
      ),
    );
  }
}
