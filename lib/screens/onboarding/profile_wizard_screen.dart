import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:probashi_bondu/data/bd_districts.dart';
import 'package:probashi_bondu/navigation/main_shell.dart';
import 'package:probashi_bondu/screens/documents/passport_hub_screen.dart';
import 'package:probashi_bondu/state/user_profile_store.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/theme/pb_motion.dart';
import 'package:probashi_bondu/utils/bn_date_format.dart';
import 'package:probashi_bondu/widgets/bn_country_search_sheet.dart';
import 'package:probashi_bondu/widgets/motion/pb_scale_wrap.dart';
import 'package:probashi_bondu/widgets/motion/pb_shake.dart';

class ProfileWizardScreen extends StatefulWidget {
  const ProfileWizardScreen({
    super.key,
    this.fresh = false,
    this.prefillFromSaved = false,
    this.afterSubmitGoToPassport = true,
  });

  /// নতুন রেজিস্ট্রেশন — খালি ড্রাফট
  final bool fresh;

  /// সংরক্ষিত প্রোফাইল থেকে সম্পাদনা
  final bool prefillFromSaved;

  /// অথ গেট থেকে এলে false — পাসপোর্ট স্ক্রিনে না গিয়ে হোম/গেট রিফ্রেশ।
  final bool afterSubmitGoToPassport;

  @override
  State<ProfileWizardScreen> createState() => _ProfileWizardScreenState();
}

class _ProfileWizardScreenState extends State<ProfileWizardScreen> {
  final GlobalKey<PbShakeState> _progressShakeKey = GlobalKey<PbShakeState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final s = context.read<UserProfileStore>();
      if (widget.prefillFromSaved) {
        await s.prepareEditFromSaved();
        if (s.savedProfile == null) await s.resumeWizard();
      } else if (widget.fresh) {
        await s.startFreshWizard();
      } else {
        await s.resumeWizard();
      }
    });
  }

  Future<void> _finishWizard(UserProfileStore store) async {
    await store.submitWizard();
    if (!mounted) return;
    if (widget.prefillFromSaved) {
      Navigator.of(context).pop();
    } else if (widget.afterSubmitGoToPassport) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const PassportHubScreen()),
      );
    }
  }

  Future<void> _onPrimary(UserProfileStore store) async {
    final steps = store.activeSteps;
    final last = steps.isNotEmpty && store.currentStep == steps.last;
    final err = store.validateCurrentStep();
    if (err != null) {
      _progressShakeKey.currentState?.shake();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err), behavior: SnackBarBehavior.floating));
      return;
    }
    if (last) {
      await _finishWizard(store);
    } else {
      await store.nextStep();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProfileStore>(
      builder: (context, store, _) {
        final steps = store.activeSteps;
        final idx = store.wizardStepIndex.clamp(0, steps.isEmpty ? 0 : steps.length - 1);
        final step = store.currentStep;
        final total = steps.length;
        final progress = total == 0 ? 0.0 : (idx + 1) / total;

        return Scaffold(
          backgroundColor: PbColors.pageBackground,
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFF5FBF7), PbColors.pageBackground],
              ),
            ),
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            if (idx > 0) {
                              store.previousStep();
                            } else {
                              Navigator.of(context).maybePop();
                            }
                          },
                          icon: Icon(Icons.arrow_back_ios_new_rounded, color: PbColors.forest.withValues(alpha: 0.9)),
                        ),
                        Expanded(
                          child: PbShake(
                            key: _progressShakeKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 0, end: progress),
                                  duration: PbMotion.d(context, const Duration(milliseconds: 480)),
                                  curve: PbMotion.easeOut,
                                  builder: (_, v, __) => LinearProgressIndicator(
                                    value: v,
                                    minHeight: 6,
                                    backgroundColor: PbColors.pastelGreen.withValues(alpha: 0.35),
                                    color: PbColors.forest,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'ধাপ ${toBnNumeral(idx + 1)} / ${toBnNumeral(total)}',
                                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                      color: PbColors.forestMuted,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                UserProfileStore.motivationLine(idx, total),
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: PbColors.forest.withValues(alpha: 0.75),
                                      height: 1.35,
                                    ),
                              ),
                            ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: PbMotion.d(context, const Duration(milliseconds: 380)),
                      switchInCurve: PbMotion.easeOut,
                      switchOutCurve: PbMotion.easeIn,
                      transitionBuilder: (child, anim) {
                        final curved = CurvedAnimation(parent: anim, curve: PbMotion.easeOut);
                        final sign = store.wizardAnimSign.toDouble();
                        final offset = Tween<Offset>(
                          begin: Offset(0.07 * sign, 0),
                          end: Offset.zero,
                        ).animate(curved);
                        return FadeTransition(
                          opacity: anim,
                          child: SlideTransition(position: offset, child: child),
                        );
                      },
                      child: KeyedSubtree(
                        key: ValueKey(step),
                        child: step == null
                            ? const SizedBox.shrink()
                            : SingleChildScrollView(
                                padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                                child: _WizardStepBody(step: step),
                              ),
                      ),
                    ),
                  ),
                  _BottomBar(
                    store: store,
                    isLast: steps.isNotEmpty && step == steps.last,
                    onPrimary: () => _onPrimary(store),
                    onSkipFinish: () => _finishWizard(store),
                  ),
                  TextButton(
                    onPressed: () async {
                      if (!widget.afterSubmitGoToPassport) {
                        await context.read<UserProfileStore>().setAuthOnboardingSkipped(true);
                      } else {
                        if (!context.mounted) return;
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute<void>(builder: (_) => const MainShell()),
                          (_) => false,
                        );
                      }
                    },
                    child: Text(widget.afterSubmitGoToPassport ? 'এখন স্কিপ করুন' : 'পরে সম্পূর্ণ করব — হোমে যান'),
                  ),
                  const SizedBox(height: 6),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.store,
    required this.isLast,
    required this.onPrimary,
    required this.onSkipFinish,
  });

  final UserProfileStore store;
  final bool isLast;
  final VoidCallback onPrimary;
  final Future<void> Function() onSkipFinish;

  @override
  Widget build(BuildContext context) {
    final step = store.currentStep;
    final showSkipOptional = step == ProfileWizardStep.plannedNext ||
        step == ProfileWizardStep.salary ||
        step == ProfileWizardStep.remittance;

    return Material(
      elevation: 18,
      shadowColor: Colors.black26,
      color: PbColors.pageBackground,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 14, 20, MediaQuery.paddingOf(context).bottom + 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showSkipOptional)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TextButton(
                  onPressed: () async {
                    if (step == ProfileWizardStep.plannedNext) store.draft.plannedNextMove = null;
                    if (step == ProfileWizardStep.salary) store.draft.monthlySalary = null;
                    if (step == ProfileWizardStep.remittance) store.draft.remittanceLastMonthBdt = null;
                    store.touchDraft();
                    if (isLast) {
                      await onSkipFinish();
                    } else {
                      await store.nextStep();
                    }
                  },
                  child: Text(
                    step == ProfileWizardStep.plannedNext ? 'পরে করব / এড়িয়ে যান' : 'এড়িয়ে যান',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: PbScaleWrap(
                child: FilledButton(
                  onPressed: onPrimary,
                  child: Text(
                    isLast ? 'সম্পন্ন ও এগিয়ে যান' : 'পরবর্তী',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WizardStepBody extends StatelessWidget {
  const _WizardStepBody({required this.step});

  final ProfileWizardStep step;

  @override
  Widget build(BuildContext context) {
    switch (step) {
      case ProfileWizardStep.fullName:
        return _NameStep();
      case ProfileWizardStep.dateOfBirth:
        return _DobStep();
      case ProfileWizardStep.gender:
        return _GenderStep();
      case ProfileWizardStep.currentCountry:
        return _CountryStep(isNationality: false);
      case ProfileWizardStep.nationality:
        return _CountryStep(isNationality: true);
      case ProfileWizardStep.district:
        return _DistrictStep();
      case ProfileWizardStep.religion:
        return _ReligionStep();
      case ProfileWizardStep.firstArrival:
        return _DatePickStep(
          title: 'প্রবাস শুরু',
          subtitle: 'আপনি কবে প্রবাস জীবন শুরু করেছেন?',
          value: context.watch<UserProfileStore>().draft.firstArrivalAbroad,
          onPick: (d) {
            final s = context.read<UserProfileStore>();
            s.draft.firstArrivalAbroad = d;
            s.touchDraft();
          },
          firstDate: DateTime(1970),
          lastDate: DateTime.now(),
        );
      case ProfileWizardStep.lastVisitHome:
        return _DatePickStep(
          title: 'দেশে যাওয়া',
          subtitle: 'শেষ কবে বাংলাদেশে (দেশে) গেছেন?',
          value: context.watch<UserProfileStore>().draft.lastVisitHome,
          onPick: (d) {
            final s = context.read<UserProfileStore>();
            s.draft.lastVisitHome = d;
            s.touchDraft();
          },
          firstDate: DateTime(1970),
          lastDate: DateTime.now(),
        );
      case ProfileWizardStep.plannedNext:
        return _DatePickStep(
          title: 'পরবর্তী দেশ (ঐচ্ছিক)',
          subtitle: 'পরের দেশে যাওয়ার পরিকল্পিত তারিখ',
          value: context.watch<UserProfileStore>().draft.plannedNextMove,
          onPick: (d) {
            final s = context.read<UserProfileStore>();
            s.draft.plannedNextMove = d;
            s.touchDraft();
          },
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 365 * 20)),
          optional: true,
        );
      case ProfileWizardStep.jobTitle:
        return _JobStep();
      case ProfileWizardStep.salary:
        return _NumericStep(
          title: 'মাসিক বেতন',
          subtitle: 'স্থানীয় মুদ্রায় (ঐচ্ছিক)',
          hint: 'যেমন: ১৫০০',
          initial: context.watch<UserProfileStore>().draft.monthlySalary,
          onChanged: (v) {
            final s = context.read<UserProfileStore>();
            s.draft.monthlySalary = v;
            s.touchDraft();
          },
        );
      case ProfileWizardStep.remittance:
        return _NumericStep(
          title: 'গত মাসে পাঠানো',
          subtitle: 'বাংলাদেশে কত টাকা পাঠিয়েছেন (ঐচ্ছিক)',
          hint: 'যেমন: ৫০০০০',
          initial: context.watch<UserProfileStore>().draft.remittanceLastMonthBdt,
          onChanged: (v) {
            final s = context.read<UserProfileStore>();
            s.draft.remittanceLastMonthBdt = v;
            s.touchDraft();
          },
        );
    }
  }
}

class _StepTitle extends StatelessWidget {
  const _StepTitle({required this.title, required this.helper});
  final String title;
  final String helper;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: PbColors.forest,
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
        ),
        const SizedBox(height: 12),
        Text(
          helper,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: PbColors.forestMuted,
                height: 1.45,
              ),
        ),
        const SizedBox(height: 28),
      ],
    );
  }
}

class _NameStep extends StatefulWidget {
  @override
  State<_NameStep> createState() => _NameStepState();
}

class _NameStepState extends State<_NameStep> {
  late final TextEditingController _c;

  @override
  void initState() {
    super.initState();
    _c = TextEditingController(text: context.read<UserProfileStore>().draft.fullName);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepTitle(
          title: 'পুরো নাম',
          helper: 'আপনার আসল নাম লিখুন—পরে প্রোফাইলে দেখাবে',
        ),
        TextField(
          controller: _c,
          textCapitalization: TextCapitalization.words,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
          decoration: const InputDecoration(
            hintText: 'যেমন: মোঃ রহিম উদ্দিন',
            contentPadding: EdgeInsets.symmetric(vertical: 20, horizontal: 18),
          ),
          onChanged: (v) {
            context.read<UserProfileStore>().draft.fullName = v;
            context.read<UserProfileStore>().touchDraft();
          },
        ),
      ],
    );
  }
}

class _DobStep extends StatelessWidget {
  Future<void> _pick(BuildContext context) async {
    final store = context.read<UserProfileStore>();
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: store.draft.dateOfBirth ?? DateTime(now.year - 25, now.month, now.day),
      firstDate: DateTime(1940),
      lastDate: now,
      helpText: 'জন্মতারিখ নির্বাচন করুন',
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: Theme.of(ctx).colorScheme.copyWith(primary: PbColors.forest),
          ),
          child: child!,
        );
      },
    );
    if (d != null) {
      store.draft.dateOfBirth = d;
      store.touchDraft();
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<UserProfileStore>();
    final d = store.draft.dateOfBirth;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepTitle(
          title: 'জন্মতারিখ',
          helper: 'ক্যালেন্ডার থেকে সহজেই নির্বাচন করুন',
        ),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            onTap: () => _pick(context),
            borderRadius: BorderRadius.circular(18),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: PbColors.cardStroke),
              ),
              child: Row(
                children: [
                  Icon(Icons.calendar_month_rounded, size: 32, color: PbColors.forest.withValues(alpha: 0.85)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      d == null ? 'তারিখ নির্বাচন করুন' : formatBnFullDate(d),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: d == null ? Theme.of(context).hintColor : PbColors.forest,
                          ),
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GenderStep extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final store = context.watch<UserProfileStore>();
    final g = store.draft.gender;
    Widget card(String label) {
      final sel = g == label;
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () {
              store.draft.gender = label;
              store.touchDraft();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: sel ? PbColors.forest : PbColors.cardStroke, width: sel ? 2.2 : 1),
                color: sel ? PbColors.forest.withValues(alpha: 0.07) : Colors.white,
                boxShadow: sel
                    ? [BoxShadow(color: PbColors.forest.withValues(alpha: 0.12), blurRadius: 16, offset: const Offset(0, 6))]
                    : [],
              ),
              child: Center(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: sel ? FontWeight.w800 : FontWeight.w600,
                        color: PbColors.forest,
                      ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepTitle(
          title: 'লিঙ্গ',
          helper: 'একটি বেছে নিন',
        ),
        card('পুরুষ'),
        card('মহিলা'),
        card('অন্যান্য'),
      ],
    );
  }
}

class _ReligionStep extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final opts = ['ইসলাম', 'হিন্দু', 'বৌদ্ধ', 'খ্রিস্টান', 'অন্যান্য'];
    final store = context.watch<UserProfileStore>();
    final r = store.draft.religion;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepTitle(
          title: 'ধর্ম',
          helper: 'আপনার ধর্ম নির্বাচন করুন',
        ),
        ...opts.map((label) {
          final sel = r == label;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  store.draft.religion = label;
                  store.touchDraft();
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: sel ? PbColors.forest : PbColors.cardStroke, width: sel ? 2 : 1),
                    color: sel ? PbColors.pastelGreen.withValues(alpha: 0.45) : Colors.white,
                  ),
                  child: Center(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontWeight: sel ? FontWeight.w800 : FontWeight.w600,
                        color: PbColors.forest,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _CountryStep extends StatelessWidget {
  const _CountryStep({required this.isNationality});
  final bool isNationality;

  Future<void> _open(BuildContext context) async {
    final picked = await showBnCountrySearchSheet(context);
    if (picked != null && context.mounted) {
      final s = context.read<UserProfileStore>();
      if (isNationality) {
        s.draft.nationality = picked;
        s.onNationalityChanged();
      } else {
        s.draft.currentCountry = picked;
        s.touchDraft();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<UserProfileStore>();
    final v = isNationality ? store.draft.nationality : store.draft.currentCountry;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StepTitle(
          title: isNationality ? 'জাতীয়তা' : 'বর্তমান দেশ',
          helper: isNationality ? 'আপনার পাসপোর্ট অনুযায়ী' : 'এখন কোথায় অবস্থান করছেন',
        ),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            onTap: () => _open(context),
            borderRadius: BorderRadius.circular(18),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: PbColors.cardStroke),
              ),
              child: Row(
                children: [
                  Icon(Icons.public_rounded, color: PbColors.forest.withValues(alpha: 0.85)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      v ?? 'খুঁজে নির্বাচন করুন',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: v == null ? Theme.of(context).hintColor : PbColors.forest,
                          ),
                    ),
                  ),
                  const Icon(Icons.search_rounded),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DistrictStep extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final store = context.watch<UserProfileStore>();
    final d = store.draft.district;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepTitle(
          title: 'জেলা',
          helper: 'বাংলাদেশি হিসেবে আপনার জেলা নির্বাচন করুন',
        ),
        DropdownButtonFormField<String>(
          value: d != null && kBdDistricts.contains(d) ? d : null,
          decoration: const InputDecoration(
            hintText: 'জেলা বেছে নিন',
          ),
          items: kBdDistricts
              .map(
                (e) => DropdownMenuItem(value: e, child: Text(e)),
              )
              .toList(),
          onChanged: (v) {
            store.draft.district = v;
            store.touchDraft();
          },
        ),
      ],
    );
  }
}

class _DatePickStep extends StatelessWidget {
  const _DatePickStep({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onPick,
    required this.firstDate,
    required this.lastDate,
    this.optional = false,
  });

  final String title;
  final String subtitle;
  final DateTime? value;
  final void Function(DateTime) onPick;
  final DateTime firstDate;
  final DateTime lastDate;
  final bool optional;

  Future<void> _pick(BuildContext context) async {
    final d = await showDatePicker(
      context: context,
      initialDate: value ?? DateTime.now(),
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: title,
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: Theme.of(ctx).colorScheme.copyWith(primary: PbColors.forest),
          ),
          child: child!,
        );
      },
    );
    if (d != null) onPick(d);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StepTitle(title: title, helper: subtitle),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            onTap: () => _pick(context),
            borderRadius: BorderRadius.circular(18),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: PbColors.cardStroke),
              ),
              child: Row(
                children: [
                  Icon(Icons.event_rounded, color: PbColors.forest.withValues(alpha: 0.85)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      value == null ? 'তারিখ নির্বাচন করুন' : formatBnFullDate(value!),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: value == null ? Theme.of(context).hintColor : PbColors.forest,
                          ),
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ),
        ),
        if (optional) ...[
          const SizedBox(height: 12),
          Text(
            'ঐচ্ছিক—নিচে “পরে করব” বা “এড়িয়ে যান” চাপতে পারেন',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).hintColor),
          ),
        ],
      ],
    );
  }
}

class _JobStep extends StatefulWidget {
  @override
  State<_JobStep> createState() => _JobStepState();
}

class _JobStepState extends State<_JobStep> {
  late final TextEditingController _c;

  @override
  void initState() {
    super.initState();
    _c = TextEditingController(text: context.read<UserProfileStore>().draft.jobTitle);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepTitle(
          title: 'বর্তমান চাকরির নাম',
          helper: 'পদবি বা প্রতিষ্ঠানের নাম লিখুন',
        ),
        TextField(
          controller: _c,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          decoration: const InputDecoration(
            hintText: 'যেমন: সুপারভাইজার',
            contentPadding: EdgeInsets.symmetric(vertical: 18, horizontal: 18),
          ),
          onChanged: (v) {
            context.read<UserProfileStore>().draft.jobTitle = v;
            context.read<UserProfileStore>().touchDraft();
          },
        ),
      ],
    );
  }
}

class _NumericStep extends StatefulWidget {
  const _NumericStep({
    required this.title,
    required this.subtitle,
    required this.hint,
    required this.initial,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final String hint;
  final double? initial;
  final void Function(double?) onChanged;

  @override
  State<_NumericStep> createState() => _NumericStepState();
}

class _NumericStepState extends State<_NumericStep> {
  late final TextEditingController _c;

  @override
  void initState() {
    super.initState();
    _c = TextEditingController(text: widget.initial?.toString() ?? '');
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StepTitle(title: widget.title, helper: widget.subtitle),
        TextField(
          controller: _c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          decoration: InputDecoration(
            hintText: widget.hint,
            contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 18),
          ),
          onChanged: (v) {
            if (v.isEmpty) {
              widget.onChanged(null);
            } else {
              widget.onChanged(double.tryParse(v));
            }
          },
        ),
      ],
    );
  }
}
