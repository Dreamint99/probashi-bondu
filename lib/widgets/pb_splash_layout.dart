import 'package:flutter/material.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/widgets/pb_brand_wordmark.dart';

/// স্প্ল্যাশ / লোডিং — সম্পূর্ণ লোগো + ওয়ার্ডমার্ক (অ্যাপ ভিতরে পুনরায় ব্যবহার নয়)।
class PbSplashLayout extends StatelessWidget {
  const PbSplashLayout({
    super.key,
    this.showProgress = true,
  });

  final bool showProgress;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            PbColors.brandCream,
            PbColors.surface,
            PbColors.brandCreamDeep,
          ],
          stops: [0.0, 0.5, 1.0],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/branding/app_logo.png',
                  width: 200,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Icon(
                    Icons.flight_takeoff_rounded,
                    size: 88,
                    color: PbColors.brandNavy.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 28),
                const PbBrandTitleBn(
                  fontSize: 26,
                  onDarkBackground: false,
                  textAlign: TextAlign.center,
                ),
                if (showProgress) ...[
                  const SizedBox(height: 28),
                  const SizedBox(
                    width: 36,
                    height: 36,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: PbColors.brandNavy,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
