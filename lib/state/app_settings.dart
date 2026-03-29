import 'package:flutter/material.dart';

/// অ্যাপ নীতি: শুধু বাংলা UI + শুধু লাইট থিম (পরিবর্তনযোগ্য নয়)।
class AppSettings extends ChangeNotifier {
  AppSettings();

  ThemeMode get themeMode => ThemeMode.light;
  Locale get locale => const Locale('bn', 'BD');

  @Deprecated('শুধু লাইট মোড সক্রিয়')
  void setThemeMode(ThemeMode mode) {}

  @Deprecated('শুধু বাংলা ভাষা সক্রিয়')
  void setLocale(Locale locale) {}
}
