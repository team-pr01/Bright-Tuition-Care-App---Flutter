
import 'package:btcclient/core/config/theme.dart';
import 'package:btcclient/core/widgets/button/app_button.dart';
import 'package:btcclient/core/widgets/reusable_dialog/reusable_dialog.dart';
import 'package:flutter/material.dart';

class SigninToApp extends StatefulWidget {
  final Future<void> Function() onSignIn;

  const SigninToApp({
    super.key,
    required this.onSignIn,
  });

  @override
  State<SigninToApp> createState() => _SigninToAppState();
}

class _SigninToAppState extends State<SigninToApp> {
  bool _loading = false;

  Future<void> _signIn() async {
    setState(() => _loading = true);

    try {
      await widget.onSignIn();
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ReusableDialog(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 70,
            width: 70,
            decoration: const BoxDecoration(
              color: Color.fromARGB(63, 116, 197, 255),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.work_outline_rounded,
              color: AppColors.primary01,
              size: 36,
            ),
          ),

          const SizedBox(height: 20),

          Text(
            "Sign In Required",
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 12),

          Text(
            "Please sign in to your account to \napply for this job.",
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              color: AppColors.neutrals03,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 28),

          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: "Cancel",
                  variant: AppButtonVariant.outlineGray,
                  textColor: AppColors.neutrals03,
                  loading: false,
                  onPressed: _loading
                      ? null
                      : () => Navigator.pop(context),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: AppButton(
                  label: "Sign In",
                  variant: AppButtonVariant.primary,
                  icon: Icons.arrow_forward,
                  iconPosition: AppButtonIconPosition.right,
                  loading: _loading,
                  onPressed: _loading ? null : _signIn,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
