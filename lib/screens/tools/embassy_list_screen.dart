import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:probashi_bondu/data/countries_data.dart';
import 'package:probashi_bondu/models/embassy_record.dart';
import 'package:probashi_bondu/screens/tools/embassy_detail_screen.dart';
import 'package:probashi_bondu/services/embassy_repository.dart';
import 'package:probashi_bondu/state/user_profile_store.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/utils/embassy_share_text.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class EmbassyListScreen extends StatefulWidget {
  const EmbassyListScreen({super.key});

  @override
  State<EmbassyListScreen> createState() => _EmbassyListScreenState();
}

class _EmbassyListScreenState extends State<EmbassyListScreen> {
  final _search = TextEditingController();
  String? _filterCountryBn;
  bool _initializedFilter = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _syncFilterFromProfile(UserProfileStore store) {
    if (_initializedFilter) return;
    final c = store.savedProfile?.currentCountry?.trim();
    if (c != null && c.isNotEmpty && c != 'বাংলাদেশ') {
      _filterCountryBn = c;
    }
    _initializedFilter = true;
  }

  Future<void> _pickCountry(BuildContext context) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.42),
      builder: (ctx) => const _CountryPickSheet(),
    );
    if (picked != null && mounted) {
      setState(() => _filterCountryBn = picked == '__all__' ? null : picked);
    }
  }

  List<EmbassyRecord> _visibleList(EmbassyRepository repo) {
    return repo.search(_search.text, countryBn: _filterCountryBn);
  }

  @override
  Widget build(BuildContext context) {
    final profileStore = context.watch<UserProfileStore>();
    _syncFilterFromProfile(profileStore);
    final repo = context.watch<EmbassyRepository>();
    final currentBn = profileStore.savedProfile?.currentCountry?.trim();

    if (!repo.isReady && !repo.loading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        repo.ensureLoaded();
      });
    }

    final list = repo.isReady ? _visibleList(repo) : <EmbassyRecord>[];

    return Scaffold(
      backgroundColor: PbColors.pageBackground,
      appBar: AppBar(
        title: const Text('দূতাবাস লিংক'),
        centerTitle: false,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (currentBn != null && currentBn.isNotEmpty)
                  Text(
                    'আপনার দেশ: $currentBn',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: PbColors.textMuted,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                if (currentBn == 'বাংলাদেশ')
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      'বাংলাদেশে থাকলে নিচে অন্য দেশ বেছে বিদেশের দূতাবাস দেখুন।',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).hintColor,
                            height: 1.35,
                          ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'খুঁজুন…',
                      prefixIcon: const Icon(Icons.search_rounded),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: PbColors.cardStroke),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: PbColors.cardStroke),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Material(
                  color: PbColors.forest,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: () => _pickCountry(context),
                    borderRadius: BorderRadius.circular(16),
                    child: const Padding(
                      padding: EdgeInsets.all(14),
                      child: Icon(Icons.public_rounded, color: PbColors.onForest),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilterChip(
                  label: Text(_filterCountryBn ?? 'সব দেশ'),
                  selected: _filterCountryBn != null,
                  onSelected: (_) => _pickCountry(context),
                  avatar: const Icon(Icons.tune_rounded, size: 18),
                ),
                if (_filterCountryBn != null)
                  ActionChip(
                    label: const Text('সব দেখুন'),
                    onPressed: () => setState(() => _filterCountryBn = null),
                  ),
              ],
            ),
          ),
          if (repo.errorBn != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: PbColors.pastelRed.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: PbColors.pastelRed),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.error_outline_rounded, color: Theme.of(context).colorScheme.error, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        repo.errorBn!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: PbColors.forest,
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: repo.loading && !repo.isReady
                ? const Center(child: CircularProgressIndicator())
                : list.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            _filterCountryBn != null
                                ? 'এই দেশের তথ্য পাওয়া যায়নি। অন্য দেশ বেছে নিন।'
                                : 'কোনো ফল নেই। অনুসন্ধান বা দেশ পরিবর্তন করুন।',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Theme.of(context).hintColor),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                        itemCount: list.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (_, i) {
                          return _EmbassyPremiumCard(
                            embassy: list[i],
                            highlight: list[i].countryBn == currentBn,
                            onOpenDetail: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => EmbassyDetailScreen(embassy: list[i]),
                                ),
                              );
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class _CountryPickSheet extends StatefulWidget {
  const _CountryPickSheet();

  @override
  State<_CountryPickSheet> createState() => _CountryPickSheetState();
}

class _CountryPickSheetState extends State<_CountryPickSheet> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final filtered = kCountryOptions.where((e) {
      if (_q.isEmpty) return true;
      final qq = _q.toLowerCase();
      return e['bn']!.toLowerCase().contains(qq) || (e['q'] ?? '').contains(qq);
    }).toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      minChildSize: 0.4,
      builder: (_, scroll) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Text(
                  'দেশ বেছে নিন',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.all_inclusive_rounded),
                title: const Text('সব দেশ'),
                onTap: () => Navigator.pop(context, '__all__'),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'দেশের নাম…',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _q = v),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: scroll,
                  itemCount: filtered.length,
                  itemBuilder: (_, i) {
                    final bn = filtered[i]['bn']!;
                    return ListTile(
                      title: Text(bn, style: const TextStyle(fontWeight: FontWeight.w600)),
                      onTap: () => Navigator.pop(context, bn),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EmbassyPremiumCard extends StatelessWidget {
  const _EmbassyPremiumCard({
    required this.embassy,
    required this.onOpenDetail,
    this.highlight = false,
  });

  final EmbassyRecord embassy;
  final VoidCallback onOpenDetail;
  final bool highlight;

  Future<void> _call() async {
    final p = embassy.phone;
    if (p == null || p.trim().isEmpty) return;
    final cleaned = p.replaceAll(RegExp(r'[^\d+]+'), '');
    if (cleaned.isEmpty) return;
    final uri = Uri(scheme: 'tel', path: cleaned);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _map() async {
    final u = embassy.mapUrl;
    if (u == null || u.trim().isEmpty) return;
    final uri = Uri.parse(u.trim());
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final e = embassy;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onOpenDetail,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: highlight ? PbColors.brandGreen.withValues(alpha: 0.55) : PbColors.cardStroke,
              width: highlight ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.045),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: highlight ? PbColors.pastelGreen : PbColors.pastelBlue,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      Icons.account_balance_rounded,
                      size: 28,
                      color: highlight ? PbColors.iconGreen : PbColors.iconBlue,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.nameBn,
                          style: t.titleMedium?.copyWith(
                            color: PbColors.forest,
                            fontWeight: FontWeight.w900,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${e.countryBn} · ${e.cityBn}',
                          style: t.labelLarge?.copyWith(
                            color: PbColors.textMuted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: PbColors.textMuted.withValues(alpha: 0.7)),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  if (e.phone != null && e.phone!.trim().isNotEmpty)
                    _MiniAction(
                      icon: Icons.call_rounded,
                      label: 'কল',
                      onTap: () {
                        _call();
                      },
                    ),
                  if (e.phone != null && e.phone!.trim().isNotEmpty) const SizedBox(width: 8),
                  if (e.mapUrl != null && e.mapUrl!.trim().isNotEmpty)
                    _MiniAction(
                      icon: Icons.map_outlined,
                      label: 'মানচিত্র',
                      onTap: _map,
                    ),
                  if (e.mapUrl != null && e.mapUrl!.trim().isNotEmpty) const SizedBox(width: 8),
                  _MiniAction(
                    icon: Icons.share_rounded,
                    label: 'শেয়ার',
                    onTap: () => SharePlus.instance.share(ShareParams(text: embassyShareTextBn(e))),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniAction extends StatelessWidget {
  const _MiniAction({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: PbColors.brandCreamDeep.withValues(alpha: 0.65),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: PbColors.forest),
              const SizedBox(width: 6),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}
