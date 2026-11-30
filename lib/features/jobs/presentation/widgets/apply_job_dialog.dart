import 'package:btcclient/core/config/theme.dart';
import 'package:btcclient/core/widgets/button/app_button.dart';
import 'package:btcclient/core/widgets/reusable_dialog/reusable_dialog.dart';
import 'package:flutter/material.dart';

class ApplyJobDialog extends StatefulWidget {
  final Future<void> Function() onApply;

  const ApplyJobDialog({super.key, required this.onApply});

  @override
  State<ApplyJobDialog> createState() => _ApplyJobDialogState();
}

class _ApplyJobDialogState extends State<ApplyJobDialog> {
  bool _loading = false;

  Future<void> _apply() async {
    setState(() => _loading = true);

    try {
      await widget.onApply();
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
              color: Color.fromARGB(255, 113, 191, 246),
              size: 36,
            ),
          ),

          const SizedBox(height: 20),

          Text(
            "Apply",
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 12),

          Text(
            "Are you sure you want to apply for this job?",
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
                  onPressed: _loading ? null : () => Navigator.pop(context),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: AppButton(
                  label: "Apply",
                  showShimmer: true,
                  variant: AppButtonVariant.primary,
                  icon: Icons.arrow_forward,
                  loading: _loading,
                  onPressed: _loading ? null : _apply,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
