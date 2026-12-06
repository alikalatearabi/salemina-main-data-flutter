import 'package:flutter/material.dart';

import '../buy_subscription/buy_subscription_manager.dart';

/// Shown instead of an error when the server answers 402 for a Pro-only chart.
class DashboardLocked extends StatelessWidget {
  const DashboardLocked({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircleAvatar(
            radius: 36,
            backgroundColor: Color(0xFFEBF6EB),
            child: Icon(Icons.lock_outline, size: 32, color: Color(0xFF018A08)),
          ),
          const SizedBox(height: 16),
          const Text(
            'مخصوص اشتراک Pro',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF013C04)),
          ),
          const SizedBox(height: 8),
          const Text(
            'نمودارهای هفتگی، ماهانه و سالانه با اشتراک فعال می‌شوند.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF657381), height: 1.8),
          ),
          const SizedBox(height: 20),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF018A08),
              padding:
                  const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
            onPressed: () => showSalminaPurchaseModals(context),
            child: const Text('مشاهده طرح‌ها'),
          ),
        ],
      ),
    );
  }
}
