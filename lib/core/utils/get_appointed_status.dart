import 'package:btcclient/core/config/theme.dart';
import 'package:flutter/material.dart';

class StatusDataFormatter {
  static Color getStatusColor(String? status) {
    switch (status) {
      case "applied":
        return Colors.grey;
      case "shortlisted":
        return AppColors.primary01;
      case "appointed":
        return const Color(0xFF9C9700);
      case "confirmed":
      case "ongoing":
        return const Color(0xFF00c950);
      case "withdrawn":
      case "rejected":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  static Color getStatusColorGuardian(String? status) {
    switch (status) {
      case "pending":
        return const Color(0xFFca8a04);
      case "closed":
        return const Color(0xFF4a5565);
      case "ongoing":
        return const Color(0xFF00c950);
      case "cancelled":
        return const Color(0xFFe7000b);
      default:
        return const Color(0xFF00c950);
    }
  }

  static String getStatusLabel(String? status) {
    switch (status) {
      case "applied":
        return "Applied";
      case "shortlisted":
        return "Shortlisted";
      case "appointed":
        return "Appointed";
      case "confirmed":
        return "Confirmed";
      case "ongoing":
        return "Ongoing";
      case "withdrawn":
        return "Withdrawn";
      case "rejected":
        return "Rejected";
      default:
        return "Applied";
    }
  }

  static Color getJobApplicationStatusColor(String status) {
    switch (status) {
      case "applied":
        return Colors.blue;
      case "shortlisted":
        return Colors.orange;
      case "appointed":
      case "confirmed":
        return Colors.green;
      case "ongoing":
        return Colors.green;
      case "rejected":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  static String getApplicationStatus({
    required String? applicationStatus,
    required String? jobStatus,
  }) {
    if (jobStatus == null || jobStatus.isEmpty) return "N/A";

    if (jobStatus == "closed") {
      return "Closed";
    }

    if (jobStatus == "live") {
      return "Ongoing";
    }

    if (applicationStatus == "rejected") {
      return "Closed";
    }

    if (applicationStatus == "appointed") {
      return "appointed";
    }

    if (applicationStatus == "confirmed") {
      return "Closed";
    }

    if (applicationStatus == "applied") {
      return "Ongoing";
    }

    if (applicationStatus == "shortlisted") {
      return "Ongoing";
    }

    return "Closed";
  }

  static Color getApplicationStatusColor({
    required String? applicationStatus,
    required String? jobStatus,
  }) {
    if (jobStatus == "closed") {
      return Colors.red;
    }
    if (jobStatus == "live") {
      return Colors.green;
    }

    switch (applicationStatus) {
      case "rejected":
      case "confirmed":
        return Colors.red;

      case "appointed":
        return Colors.green;
      case "live":
        return Colors.green;

      case "applied":
      case "shortlisted":
        return Colors.green;

      default:
        return Colors.grey;
    }
  }
}
