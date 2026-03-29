import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// লোকাল নোটিফিকেশন — চ্যানেল, অনুমতি ও সূচিবদ্ধ বার্তা।
class SmartLocalNotificationService {
  SmartLocalNotificationService._();
  static final SmartLocalNotificationService instance = SmartLocalNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  bool _tzReady = false;

  void Function(String? payload)? onNotificationTap;

  static const channelPrayer = 'pb_smart_prayer';
  static const channelDoc = 'pb_smart_docs';
  static const channelDaily = 'pb_smart_daily';
  static const channelTip = 'pb_smart_tips';
  static const channelActivity = 'pb_smart_activity';
  static const channelRemit = 'pb_smart_remit';
  static const channelSystem = 'pb_smart_system';

  Future<void> ensureTimezone() async {
    if (_tzReady) return;
    tzdata.initializeTimeZones();
    var name = 'Asia/Dhaka';
    try {
      name = await FlutterTimezone.getLocalTimezone();
    } catch (_) {}
    try {
      tz.setLocalLocation(tz.getLocation(name));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Asia/Dhaka'));
    }
    _tzReady = true;
  }

  Future<void> init() async {
    if (kIsWeb) return;
    if (_initialized) return;
    await ensureTimezone();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: darwinInit,
      macOS: darwinInit,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        onNotificationTap?.call(details.payload);
      },
    );

    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      await android.requestNotificationsPermission();
      const channels = [
        AndroidNotificationChannel(channelPrayer, 'নামাজ', description: 'ওয়াক্তের আগে মনে করিয়ে দেয়', importance: Importance.high),
        AndroidNotificationChannel(channelDoc, 'নথি', description: 'পাসপোর্ট ও পারমিট', importance: Importance.max),
        AndroidNotificationChannel(channelDaily, 'দৈনন্দিন', description: 'প্রবাস ও অনুপ্রেরণা', importance: Importance.defaultImportance),
        AndroidNotificationChannel(channelTip, 'টিপস', description: 'টুল ও পরামর্শ', importance: Importance.defaultImportance),
        AndroidNotificationChannel(channelActivity, 'সক্রিয়তা', description: 'হালনাগাদ', importance: Importance.low),
        AndroidNotificationChannel(channelRemit, 'রেমিট্যান্স', description: 'পাঠানোর স্মরণ', importance: Importance.defaultImportance),
        AndroidNotificationChannel(channelSystem, 'সিস্টেম', description: 'গুরুত্বপূর্ণ', importance: Importance.defaultImportance),
      ];
      for (final c in channels) {
        await android.createNotificationChannel(c);
      }
    }

    _initialized = true;
  }

  NotificationDetails detailsForChannel(String channelId) {
    final (name, desc, importance) = _channelMeta(channelId);
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        name,
        channelDescription: desc,
        importance: importance,
        priority: importance == Importance.high || importance == Importance.max ? Priority.high : Priority.defaultPriority,
      ),
      iOS: const DarwinNotificationDetails(),
      macOS: const DarwinNotificationDetails(),
    );
  }

  (String name, String desc, Importance importance) _channelMeta(String channelId) {
    switch (channelId) {
      case channelPrayer:
        return ('নামাজ', 'ওয়াক্তের আগে স্মরণ', Importance.high);
      case channelDoc:
        return ('নথি', 'পাসপোর্ট ও পারমিট', Importance.max);
      case channelDaily:
        return ('দৈনন্দিন', 'প্রবাস ও অনুপ্রেরণা', Importance.defaultImportance);
      case channelTip:
        return ('টিপস', 'টুল পরামর্শ', Importance.defaultImportance);
      case channelActivity:
        return ('সক্রিয়তা', 'হালনাগাদ', Importance.low);
      case channelRemit:
        return ('রেমিট্যান্স', 'পাঠানো', Importance.defaultImportance);
      default:
        return ('সিস্টেম', 'গুরুত্বপূর্ণ', Importance.defaultImportance);
    }
  }

  Future<void> cancelAll() async {
    if (kIsWeb) return;
    await _plugin.cancelAll();
  }

  /// [localWhen] ডিভাইসের স্থানীয় সময়।
  Future<void> zonedSchedule({
    required int id,
    required String title,
    required String body,
    required DateTime localWhen,
    required String channelId,
    String? payload,
  }) async {
    if (kIsWeb) return;
    if (defaultTargetPlatform == TargetPlatform.linux) return;
    await ensureTimezone();
    await init();

    final now = DateTime.now();
    if (!localWhen.isAfter(now.add(const Duration(seconds: 3)))) return;

    final scheduled = tz.TZDateTime.from(localWhen, tz.local);
    final mode = defaultTargetPlatform == TargetPlatform.android
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.exact;

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      scheduled,
      detailsForChannel(channelId),
      androidScheduleMode: mode,
      payload: payload,
    );
  }

  static int stableId(String key) {
    final h = key.hashCode & 0x7fffffff;
    return h == 0 ? 1 : h;
  }
}
