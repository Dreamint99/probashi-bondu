/// Google ML Kit টেক্সট রিকগনিশনের ফল।
class DocumentOcrOutput {
  const DocumentOcrOutput({
    required this.success,
    this.rawText,
    this.errorMessageBn,
    this.unsupportedPlatform = false,
  });

  final bool success;
  final String? rawText;
  final String? errorMessageBn;
  final bool unsupportedPlatform;

  factory DocumentOcrOutput.unsupportedWeb() => const DocumentOcrOutput(
        success: false,
        unsupportedPlatform: true,
        errorMessageBn: 'ওয়েব ব্রাউজারে স্ক্যান চালু নেই। অ্যাপ ফোনে চালান বা হাতে লিখুন।',
      );

  factory DocumentOcrOutput.unsupportedDevice() => const DocumentOcrOutput(
        success: false,
        unsupportedPlatform: true,
        errorMessageBn: 'স্ক্যান শুধু অ্যান্ড্রয়াইড ও আইফোনে কাজ করে। হাতে তথ্য লিখতে পারেন।',
      );

  factory DocumentOcrOutput.failure(String bn) => DocumentOcrOutput(success: false, errorMessageBn: bn);

  factory DocumentOcrOutput.ok(String text) => DocumentOcrOutput(success: true, rawText: text);
}
