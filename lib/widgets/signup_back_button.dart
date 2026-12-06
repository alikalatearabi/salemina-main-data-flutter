import 'package:flutter/material.dart';

/// Header back control for signup / onboarding screens.
/// Always points left and does not flip in RTL.
class SignupBackButton extends StatelessWidget {
  const SignupBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    // Signup steps reached right after login have nothing to go back to.
    if (!Navigator.of(context).canPop()) return const SizedBox.shrink();
    return IconButton(
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
      tooltip: 'بازگشت',
      onPressed: () => Navigator.of(context).pop(),
      icon: const Icon(
        Icons.chevron_left,
        color: Colors.black,
        size: 32,
        textDirection: TextDirection.ltr,
      ),
    );
  }
}

/// Layout: chevron left | counter | free space | title
class SignupOnboardingHeader extends StatelessWidget {
  final String title;
  final String? stepLabel;
  final Widget? afterBack;

  const SignupOnboardingHeader({
    super.key,
    required this.title,
    this.stepLabel,
    this.afterBack,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SignupBackButton(),
          if (stepLabel != null) ...[
            _StepCounter(label: stepLabel!),
            const SizedBox(width: 8),
          ],
          if (afterBack != null) afterBack!,
          const SizedBox(width: 8),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  title,
                  maxLines: 1,
                  softWrap: false,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepCounter extends StatelessWidget {
  final String label;

  const _StepCounter({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFF018A08),
          width: 2.0,
        ),
      ),
      child: Text(
        label,
        textDirection: TextDirection.rtl,
        style: const TextStyle(
          color: Color(0xFF018A08),
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
