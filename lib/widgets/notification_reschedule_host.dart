import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:probashi_bondu/services/notifications/notification_inbox_store.dart';
import 'package:probashi_bondu/services/notifications/smart_local_notification_service.dart';
import 'package:probashi_bondu/services/notifications/smart_notification_orchestrator.dart';
import 'package:probashi_bondu/state/notification_prefs_store.dart';
import 'package:probashi_bondu/state/user_profile_store.dart';

/// অ্যাপ ও প্রোফাইল পরিবর্তনে স্মার্ট নোটিফিকেশন সূচি রিফ্রেশ।
class NotificationRescheduleHost extends StatefulWidget {
  const NotificationRescheduleHost({super.key, required this.child});

  final Widget child;

  @override
  State<NotificationRescheduleHost> createState() => _NotificationRescheduleHostState();
}

class _NotificationRescheduleHostState extends State<NotificationRescheduleHost> with WidgetsBindingObserver {
  Timer? _debounce;
  UserProfileStore? _profileStore;
  NotificationPrefsStore? _prefsStore;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      SmartLocalNotificationService.instance.onNotificationTap = (payload) async {
        if (payload == null || !mounted) return;
        await context.read<NotificationInboxStore>().markRead(payload);
      };
      _profileStore = context.read<UserProfileStore>();
      _prefsStore = context.read<NotificationPrefsStore>();
      _profileStore!.addListener(_debouncedSync);
      _prefsStore!.addListener(_debouncedSync);
      _debouncedSync();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _debounce?.cancel();
    _profileStore?.removeListener(_debouncedSync);
    _prefsStore?.removeListener(_debouncedSync);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _debouncedSync();
    }
  }

  void _debouncedSync() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 900), _sync);
  }

  Future<void> _sync() async {
    if (!mounted) return;
    final profile = context.read<UserProfileStore>().savedProfile;
    final prefs = context.read<NotificationPrefsStore>();
    final inbox = context.read<NotificationInboxStore>();
    await SmartNotificationOrchestrator.instance.sync(profile: profile, prefs: prefs, inbox: inbox);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
