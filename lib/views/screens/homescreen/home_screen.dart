import 'package:flutter/material.dart';
import 'package:rev/generated/l10n/app_localizations.dart';
import '../../../commons/constants.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.home),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.directions_car_filled, size: 72, color: AppColors.primary),
            const SizedBox(height: 16),
            Text(l10n.welcome, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.logOut),
            )
          ],
        ),
      ),
    );
  }
}


