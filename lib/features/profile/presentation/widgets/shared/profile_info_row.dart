
import 'package:flutter/material.dart';

class ProfileInfoRow extends StatelessWidget {
  final String label;
  final String? value;
  final String emptyText;

  const ProfileInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.emptyText = "Not Added",
  });

  @override
  Widget build(BuildContext context) {
    final hasValue = value != null && value!.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final labelWidth =
              (constraints.maxWidth * 0.34).clamp(125.0, 220.0);

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: labelWidth,
                child: Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ),

              const SizedBox(
                width: 20,
                child: Center(
                  child: Text(
                    ":",
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),

              Expanded(
                child: Text(
                  hasValue ? value!.trim() : emptyText,
                  style: TextStyle(
                    fontSize: 14,
                    color: hasValue ? Colors.black87 : Colors.red,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
