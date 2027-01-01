import 'package:flutter/material.dart';

import 'app_state.dart';
import 'audio_service.dart';
import 'avatar_animation.dart';
import 'characters.dart';
import 'l10n.dart';
import 'profile.dart';
import 'theme3d.dart';

/// First-run onboarding: the child's name, age, best friend and the app
/// language. Everything is saved on the device only.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;
  late final TextEditingController _name =
      TextEditingController(text: PlayerStore.instance.profile.name);
  int _age = 5;
  String _avatar = 'noor';
  String _language = AppSettings.instance.language;

  static const int _lastStep = 4;

  @override
  void initState() {
    super.initState();
    _age = PlayerStore.instance.profile.age;
    _avatar = PlayerStore.instance.profile.avatarId;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final store = PlayerStore.instance;
    store.profile
      ..name = _name.text.trim()
      ..age = _age
      ..avatarId = _avatar;
    store.onboarded = true;
    await store.saveProfile();
    AppSettings.instance
      ..language = _language
      ..ageMode =
          _age <= 4 ? 'Little Artist (3–4)' : 'Big Artist (5–7)';
    await AppSettings.instance.save();
    AudioService.instance.say(_avatar, 'home');
    if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  void _next() {
    if (_step == _lastStep) {
      _finish();
      return;
    }
    if (_step == 4) {
      AppSettings.instance.language = _language;
    }
    setState(() => _step++);
  }

  void _back() {
    if (_step == 0) return;
    setState(() => _step--);
  }

  @override
  Widget build(BuildContext context) {
    final urdu = _language == 'ur';
    return Directionality(
      textDirection: urdu ? TextDirection.rtl : TextDirection.ltr,
      child: Screen3D(
        accent: 'skills',
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
            child: Column(
              children: [
                _ProgressDots(step: _step, total: _lastStep + 1),
                const SizedBox(height: 12),
                Expanded(
                  child: SingleChildScrollView(
                    child: _stepBody(),
                  ),
                ),
                Row(
                  children: [
                    if (_step > 0)
                      Expanded(
                        child: Button3D(
                          label: t('common.back'),
                          colors: const [Color(0xFFB8AFA6), Color(0xFF8E8378)],
                          onPressed: _back,
                        ),
                      ),
                    if (_step > 0) const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: Button3D(
                        label: _step == _lastStep ? t('common.start') : t('common.next'),
                        icon: _step == _lastStep
                            ? Icons.play_arrow_rounded
                            : Icons.arrow_forward_rounded,
                        onPressed: _next,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _stepBody() {
    switch (_step) {
      case 0:
        return _welcome();
      case 1:
        return _nameStep();
      case 2:
        return _ageStep();
      case 3:
        return _friendStep();
      default:
        return _languageStep();
    }
  }

  Widget _welcome() {
    final urdu = _language == 'ur';
    return Column(
      children: [
        const SizedBox(height: 8),
        const Icon3D(emoji: '🎨', size: 96),
        const SizedBox(height: 16),
        Text(t('onb.welcome'),
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 28, fontWeight: FontWeight.w900, color: K3D.ink)),
        const SizedBox(height: 8),
        Text(t('onb.welcomeSub'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, color: K3D.inkSoft)),
        const SizedBox(height: 20),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final c in kCharacters)
              GestureDetector(
                onTap: () => AudioService.instance.say(c.id, 'home'),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedAvatar(
                        assetPath: c.imageAsset, size: 74, mood: AvatarMood.idle),
                    const SizedBox(height: 6),
                    Text(urdu ? c.nameUr : c.nameEn,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, color: K3D.ink)),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _nameStep() {
    return Column(
      children: [
        const Icon3D(emoji: '👋', size: 84),
        const SizedBox(height: 16),
        Text(t('onb.name'),
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 26, fontWeight: FontWeight.w900, color: K3D.ink)),
        const SizedBox(height: 18),
        DepthCard(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          child: TextField(
            controller: _name,
            textAlign: TextAlign.center,
            textCapitalization: TextCapitalization.words,
            style: const TextStyle(
                fontSize: 24, fontWeight: FontWeight.w800, color: K3D.ink),
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: t('onb.nameHint'),
            ),
            onSubmitted: (_) => _next(),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          _language == 'ur'
              ? 'یہ نام صرف اسی موبائل میں محفوظ رہے گا۔'
              : 'This name stays on this device only.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, color: K3D.inkSoft),
        ),
      ],
    );
  }

  Widget _ageStep() {
    return Column(
      children: [
        const Icon3D(emoji: '🎂', size: 84),
        const SizedBox(height: 16),
        Text(t('onb.age'),
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 26, fontWeight: FontWeight.w900, color: K3D.ink)),
        const SizedBox(height: 6),
        Text(t('onb.ageSub'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, color: K3D.inkSoft)),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: _ChoiceCard(
                emoji: '🐣',
                title: _language == 'ur' ? 'چھوٹا فنکار' : 'Little Artist',
                subtitle: _language == 'ur' ? '۳ سے ۴ سال' : '3–4 years',
                selected: _age <= 4,
                onTap: () => setState(() => _age = 3),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ChoiceCard(
                emoji: '🦅',
                title: _language == 'ur' ? 'بڑا فنکار' : 'Big Artist',
                subtitle: _language == 'ur' ? '۵ سے ۷ سال' : '5–7 years',
                selected: _age > 4,
                onTap: () => setState(() => _age = 6),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _friendStep() {
    final urdu = _language == 'ur';
    return Column(
      children: [
        Text(t('onb.friend'),
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 26, fontWeight: FontWeight.w900, color: K3D.ink)),
        const SizedBox(height: 16),
        for (final c in kCharacters)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: DepthCard(
              onTap: () {
                setState(() => _avatar = c.id);
                AudioService.instance.say(c.id, 'home');
              },
              colors: _avatar == c.id
                  ? const [Color(0xFFFFE8C9), Color(0xFFFFD8A8)]
                  : null,
              child: Row(
                children: [
                  AnimatedAvatar(
                      assetPath: c.imageAsset,
                      size: 62,
                      mood: _avatar == c.id ? AvatarMood.wave : AvatarMood.idle),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(urdu ? c.nameUr : c.nameEn,
                            style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                color: K3D.ink)),
                        Text(urdu ? c.roleUr : c.roleEn,
                            style: const TextStyle(
                                fontSize: 14, color: K3D.inkSoft)),
                      ],
                    ),
                  ),
                  if (_avatar == c.id)
                    const Icon(Icons.check_circle_rounded,
                        color: Color(0xFF35B56B), size: 28),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _languageStep() {
    return Column(
      children: [
        const Icon3D(emoji: '🌍', size: 84),
        const SizedBox(height: 16),
        Text(t('onb.language'),
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 26, fontWeight: FontWeight.w900, color: K3D.ink)),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: _ChoiceCard(
                emoji: '🇬🇧',
                title: 'English',
                subtitle: 'English',
                selected: _language == 'en',
                onTap: () => setState(() => _language = 'en'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ChoiceCard(
                emoji: '🇵🇰',
                title: 'اردو',
                subtitle: 'Urdu',
                selected: _language == 'ur',
                onTap: () => setState(() => _language = 'ur'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(t('onb.ready'),
            style: const TextStyle(
                fontSize: 22, fontWeight: FontWeight.w900, color: K3D.ink)),
        const SizedBox(height: 6),
        Text(t('onb.readySub'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, color: K3D.inkSoft)),
      ],
    );
  }
}

class _ProgressDots extends StatelessWidget {
  const _ProgressDots({required this.step, required this.total});
  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < total; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == step ? 26 : 10,
            height: 10,
            decoration: BoxDecoration(
              color: i <= step ? K3D.peach : Colors.white,
              borderRadius: BorderRadius.circular(6),
              boxShadow: K3D.depth(blur: 6, y: 2),
            ),
          ),
      ],
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DepthCard(
      onTap: onTap,
      colors: selected
          ? const [Color(0xFFFFE8C9), Color(0xFFFFD8A8)]
          : null,
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 34)),
          const SizedBox(height: 8),
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w900, color: K3D.ink)),
          const SizedBox(height: 2),
          Text(subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: K3D.inkSoft)),
          const SizedBox(height: 6),
          Icon(
            selected ? Icons.check_circle_rounded : Icons.circle_outlined,
            color: selected ? const Color(0xFF35B56B) : K3D.creamDeep,
            size: 22,
          ),
        ],
      ),
    );
  }
}
