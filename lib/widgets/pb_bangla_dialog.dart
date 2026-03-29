import 'package:flutter/material.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';

Future<void> pbShowBanglaAlert({
  required BuildContext context,
  required String title,
  required String message,
  String confirmLabel = 'ঠিক আছে',
  String? retryLabel,
  VoidCallback? onRetry,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        backgroundColor: Colors.white,
        title: Text(
          title,
          style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                color: PbColors.forest,
                fontWeight: FontWeight.w800,
              ),
        ),
        content: Text(
          message,
          style: Theme.of(ctx).textTheme.bodyLarge?.copyWith(
                color: PbColors.forestMuted,
                height: 1.4,
              ),
        ),
        actions: [
          if (onRetry != null)
            OutlinedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                onRetry();
              },
              child: Text(retryLabel ?? 'আবার চেষ্টা'),
            ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
}

Future<bool> pbShowBanglaConfirm({
  required BuildContext context,
  required String title,
  required String message,
  String cancelLabel = 'বাতিল',
  String confirmLabel = 'নিশ্চিত',
}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        backgroundColor: Colors.white,
        title: Text(
          title,
          style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                color: PbColors.forest,
                fontWeight: FontWeight.w800,
              ),
        ),
        content: Text(
          message,
          style: Theme.of(ctx).textTheme.bodyLarge?.copyWith(
                color: PbColors.forestMuted,
                height: 1.4,
              ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(cancelLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
  return r == true;
}

/// সফলতার প্রিমিয়াম বটম শিট (স্ন্যাকবার নয়)।
Future<void> pbShowBanglaSuccessSheet({
  required BuildContext context,
  required String title,
  required String message,
  String primaryLabel = 'ঠিক আছে',
  VoidCallback? onPrimary,
  String? secondaryLabel,
  VoidCallback? onSecondary,
}) {
  final secLabel = secondaryLabel;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: PbColors.cardStroke),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: PbColors.pastelGreen.withValues(alpha: 0.45),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.verified_rounded, size: 40, color: PbColors.forest),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                          color: PbColors.forest,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: Theme.of(ctx).textTheme.bodyLarge?.copyWith(
                          color: PbColors.forestMuted,
                          height: 1.45,
                        ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        onPrimary?.call();
                      },
                      child: Text(primaryLabel),
                    ),
                  ),
                  if (secLabel != null) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          onSecondary?.call();
                        },
                        child: Text(secLabel),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
