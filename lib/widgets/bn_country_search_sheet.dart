import 'package:flutter/material.dart';
import 'package:probashi_bondu/data/countries_data.dart';

/// দেশ বাছাই — উইজার্ড ও এডিট প্রোফাইলে একই UI।
Future<String?> showBnCountrySearchSheet(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.42),
    builder: (ctx) => const BnCountrySearchSheet(),
  );
}

class BnCountrySearchSheet extends StatefulWidget {
  const BnCountrySearchSheet({super.key});

  @override
  State<BnCountrySearchSheet> createState() => _BnCountrySearchSheetState();
}

class _BnCountrySearchSheetState extends State<BnCountrySearchSheet> {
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
      initialChildSize: 0.88,
      maxChildSize: 0.95,
      minChildSize: 0.45,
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
                child: TextField(
                  autofocus: true,
                  decoration: const InputDecoration(
                    hintText: 'দেশের নাম লিখে খুঁজুন…',
                    prefixIcon: Icon(Icons.search_rounded),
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
