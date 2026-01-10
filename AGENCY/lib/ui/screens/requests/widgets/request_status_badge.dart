import 'package:flutter/material.dart';
import '../../../../core/constants.dart';
import '../../../../entities/rental_request.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class RequestStatusBadge extends StatelessWidget {
  final RequestStatus status;
  final bool isLarge;

  const RequestStatusBadge({
    super.key,
    required this.status,
    this.isLarge = false,
  });

  static Color getColor(RequestStatus status) {
    switch (status) {
      case RequestStatus.pending:
        return AppColors.warning;
      case RequestStatus.approved:
        return AppColors.info;
      case RequestStatus.rejected:
        return AppColors.error;
      case RequestStatus.cancelled:
        return Colors.grey;
      case RequestStatus.completed:
        return AppColors.success;
    }
  }

  String _getLocalizedStatus(BuildContext context) {
    switch (status) {
      case RequestStatus.pending:
        return AppLocalizations.of(context)!.pending;
      case RequestStatus.approved:
        return AppLocalizations.of(context)!.approved;
      case RequestStatus.rejected:
        return AppLocalizations.of(context)!.rejected;
      case RequestStatus.cancelled:
        return AppLocalizations.of(context)!.cancelled;
      case RequestStatus.completed:
        return AppLocalizations.of(context)!.completed;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = getColor(status);
    
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isLarge ? 16 : 12,
        vertical: isLarge ? 8 : 6,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _getLocalizedStatus(context),
        style: TextStyle(
          color: Colors.white,
          fontSize: isLarge ? 14 : 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

