import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:probashi_bondu/data/emergency_contacts.dart';
import 'package:probashi_bondu/screens/tools/embassy_list_screen.dart';
import 'package:probashi_bondu/state/user_profile_store.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyNumbersScreen extends StatelessWidget {
  const EmergencyNumbersScreen({super.key});

  static Future<void> _dial(BuildContext context, String telUri) async {
    final t = telUri.trim();
    if (t.isEmpty) return;
    final cleaned = t.replaceAll(RegExp(r'[^\d+]'), '');
    if (cleaned.isEmpty) return;
    final uri = Uri(scheme: 'tel', path: cleaned);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('এই ডিভাইসে কল খোলা যায়নি।')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final country = context.watch<UserProfileStore>().savedProfile?.currentCountry?.trim();

    String? hint;
    if (country != null && country.isNotEmpty) {
      hint = 'প্রোফাইলের দেশ: $country — নিচে সেই অঞ্চলের নম্বর আগে খুঁজুন।';
    }

    final grouped = <String, List<EmergencyContact>>{};
    for (final c in kEmergencyContactsOrdered) {
      grouped.putIfAbsent(c.categoryBn, () => []).add(c);
    }
    final keys = grouped.keys.toList();

    return Scaffold(
      backgroundColor: PbColors.pageBackground,
      appBar: AppBar(
        title: const Text('ইমার্জেন্সি নম্বর'),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: PbColors.pastelRed.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: PbColors.pastelRed),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.health_and_safety_rounded, color: PbColors.iconRed, size: 28),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'জরুরি মুহূর্তে',
                        style: t.titleSmall?.copyWith(fontWeight: FontWeight.w900, color: PbColors.forest),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'নিচের বোতামে চেপে সরাসরি ডায়ালার খুলবে। নম্বর দেশভেদে আলাদা — আপনার অবস্থান অনুযায়ী বেছে নিন।',
                        style: t.bodySmall?.copyWith(color: PbColors.forest.withValues(alpha: 0.88), height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (hint != null) ...[
            const SizedBox(height: 14),
            Text(hint, style: t.bodySmall?.copyWith(color: Theme.of(context).hintColor, height: 1.35)),
          ],
          const SizedBox(height: 20),
          for (var ki = 0; ki < keys.length; ki++) ...[
            if (ki > 0) const SizedBox(height: 8),
            Text(
              keys[ki],
              style: t.titleSmall?.copyWith(fontWeight: FontWeight.w900, color: PbColors.forest),
            ),
            const SizedBox(height: 10),
            ...grouped[keys[ki]]!.map((c) => _EmergencyRow(
                  contact: c,
                  onCall: () => _dial(context, c.telUri),
                  onEmbassy: c.telUri.isEmpty
                      ? () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(builder: (_) => const EmbassyListScreen()),
                          );
                        }
                      : null,
                )),
          ],
        ],
      ),
    );
  }
}

class _EmergencyRow extends StatelessWidget {
  const _EmergencyRow({
    required this.contact,
    required this.onCall,
    this.onEmbassy,
  });

  final EmergencyContact contact;
  final VoidCallback onCall;
  final VoidCallback? onEmbassy;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final canCall = contact.telUri.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: canCall ? onCall : onEmbassy,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: PbColors.cardStroke),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: PbColors.pastelRed.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      canCall ? Icons.call_rounded : Icons.info_outline_rounded,
                      color: PbColors.iconRed,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          contact.titleBn,
                          style: t.titleSmall?.copyWith(fontWeight: FontWeight.w900, color: PbColors.forest),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          contact.subtitleBn,
                          style: t.bodyMedium?.copyWith(color: Theme.of(context).hintColor, height: 1.35),
                        ),
                      ],
                    ),
                  ),
                  if (canCall)
                    FilledButton.tonal(
                      onPressed: onCall,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                      child: const Text('কল', style: TextStyle(fontWeight: FontWeight.w800)),
                    )
                  else if (onEmbassy != null)
                    TextButton(
                      onPressed: onEmbassy,
                      child: const Text('দূতাবাস'),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
