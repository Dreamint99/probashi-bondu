import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

bool documentLooksPdf({String? fileName, String? mimeType}) {
  final m = mimeType?.toLowerCase() ?? '';
  if (m.contains('pdf')) return true;
  final n = fileName?.toLowerCase() ?? '';
  return n.endsWith('.pdf');
}

/// ব্রাউজার / সিস্টেম অ্যাপে খোলে (PDF ও ডাউনলোড)।
Future<bool> openDocumentUrlExternally(String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null) return false;
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}

/// ছবি ইন-অ্যাপ প্রিভিউ (সম্পূর্ণ স্ক্রিন)।
Future<void> showNetworkImagePreview(BuildContext context, {required String imageUrl}) async {
  await Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (ctx) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          title: const Text('প্রিভিউ'),
        ),
        body: Center(
          child: InteractiveViewer(
            minScale: 0.5,
            maxScale: 4,
            child: Image.network(
              imageUrl,
              fit: BoxFit.contain,
              loadingBuilder: (_, child, progress) {
                if (progress == null) return child;
                return const Padding(
                  padding: EdgeInsets.all(48),
                  child: CircularProgressIndicator(color: Colors.white),
                );
              },
              errorBuilder: (_, __, ___) => Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'ছবি লোড করা যায়নি। «ডাউনলোড» দিয়ে ব্রাউজারে খুলুন।',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.9)),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// দেখুন: PDF হলে বাইরে, ছবি হলে ইন-অ্যাপ।
Future<void> viewUserDocument(
  BuildContext context, {
  required String url,
  String? fileName,
  String? mimeType,
}) async {
  if (documentLooksPdf(fileName: fileName, mimeType: mimeType)) {
    await openDocumentUrlExternally(url);
    return;
  }
  await showNetworkImagePreview(context, imageUrl: url);
}
