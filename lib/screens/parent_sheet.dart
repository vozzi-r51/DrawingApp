import 'package:flutter/material.dart';

import '../app_info.dart';
import '../design/components/buttons.dart';
import '../design/tokens.dart';
import '../l10n.dart';
import '../store/pictures.dart';
import '../store/settings.dart';

/// Opens the parent area behind the gate. Returns when the sheet is closed.
Future<void> openParentSheet(BuildContext context) async {
  final allowed = await showParentGate(context);
  if (!allowed || !context.mounted) return;
  await Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => const ParentSheetScreen()),
  );
}

/// A small arithmetic gate: enough to keep a four-year-old out, never a
/// password, never an email, never a link out of the app.
Future<bool> showParentGate(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (_) => const ParentGateDialog(),
  );
  return result ?? false;
}

class ParentGateDialog extends StatefulWidget {
  const ParentGateDialog({super.key});

  @override
  State<ParentGateDialog> createState() => _ParentGateDialogState();
}

class _ParentGateDialogState extends State<ParentGateDialog> {
  late int _a;
  late int _b;
  String _typed = '';
  bool _wrong = false;

  @override
  void initState() {
    super.initState();
    _newQuestion();
  }

  void _newQuestion() {
    // A fixed, two-digit sum. Fixed, because a parent must never hunt for a
    // calculator and the gate must not change difficulty behind their back;
    // two digits, so typing the first digit of the answer is not treated as a
    // wrong answer. Honest limitation: the gate keeps a four-year-old out of
    // the settings, not a determined eight-year-old — the only thing behind it
    // is a switch and a delete confirmation that asks again.
    _a = 6;
    _b = 7;
    _typed = '';
    _wrong = false;
  }

  int get _answer => _a + _b;

  void _tapDigit(int digit) {
    setState(() {
      _wrong = false;
      _typed += '$digit';
    });
    final value = int.tryParse(_typed);
    if (value == null) return;
    if (value == _answer) {
      Navigator.of(context).pop(true);
      return;
    }
    if (_typed.length >= _answer.toString().length) {
      setState(() {
        _wrong = true;
        _typed = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AlertDialog(
      title: Text(t('parent.gate')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(tIn('parent.gateHint', {'a': _a, 'b': _b}), style: text.titleMedium),
          const SizedBox(height: Space.s2),
          Text(_typed.isEmpty ? '—' : _typed, style: text.displaySmall),
          if (_wrong)
            Padding(
              padding: const EdgeInsets.only(top: Space.s1),
              child: Text(t('parent.gateWrong'),
                  style: text.bodySmall?.copyWith(color: Palette.error)),
            ),
          const SizedBox(height: Space.s2),
          // Rows, not a GridView: a dialog measures its content with
          // IntrinsicWidth, and a scrollable cannot answer that.
          for (final row in const [
            [1, 2, 3],
            [4, 5, 6],
            [7, 8, 9],
          ])
            Padding(
              padding: const EdgeInsets.only(top: Space.s1),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final digit in row)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Space.s1),
                      child: _DigitButton(digit: digit, onTap: _tapDigit),
                    ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: Space.s1),
            child: _DigitButton(digit: 0, onTap: _tapDigit),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(t('common.cancel')),
        ),
      ],
    );
  }
}

class _DigitButton extends StatelessWidget {
  const _DigitButton({required this.digit, required this.onTap});

  final int digit;
  final void Function(int) onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      style: TextButton.styleFrom(
        minimumSize: const Size(56, 56),
        backgroundColor: Palette.paper1,
        foregroundColor: Palette.ink900,
      ),
      onPressed: () => onTap(digit),
      child: Text(num3(digit),
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
    );
  }
}

/// The parent area: language, sound, delete all pictures, privacy policy and
/// the version. Nothing else (R7).
class ParentSheetScreen extends StatelessWidget {
  const ParentSheetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = SettingsStore.instance;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: AnimatedBuilder(
          animation: settings,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.all(Space.s4),
            children: [
              Row(
                children: [
                  AppIconButton(
                    icon: Icons.arrow_back_rounded,
                    size: 52,
                    semanticLabel: t('common.back'),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  Expanded(
                    child: Text(
                      t('parent.title'),
                      textAlign: TextAlign.center,
                      style: text.titleMedium,
                    ),
                  ),
                  const SizedBox(width: 52),
                ],
              ),
              const SizedBox(height: Space.s4),

              // Language
              _Section(label: t('parent.language')),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: t('lang.en'),
                      expand: true,
                      variant: settings.language == 'en'
                          ? AppButtonVariant.filled
                          : AppButtonVariant.outline,
                      onPressed: () => settings.setLanguage('en'),
                    ),
                  ),
                  const SizedBox(width: Space.s2),
                  Expanded(
                    child: AppButton(
                      label: t('lang.ur'),
                      expand: true,
                      variant: settings.language == 'ur'
                          ? AppButtonVariant.filled
                          : AppButtonVariant.outline,
                      onPressed: () => settings.setLanguage('ur'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Space.s5),

              // Sound
              _Section(label: t('parent.sound')),
              AppButton(
                label: settings.soundOn ? t('parent.soundOn') : t('parent.soundOff'),
                icon: settings.soundOn
                    ? Icons.volume_up_rounded
                    : Icons.volume_off_rounded,
                expand: true,
                onPressed: () => settings.setSoundOn(!settings.soundOn),
              ),
              const SizedBox(height: Space.s5),

              // Delete all
              _Section(label: t('gallery.title')),
              AppButton(
                label: t('gallery.deleteAll'),
                icon: Icons.delete_sweep_rounded,
                variant: AppButtonVariant.outline,
                accent: Palette.error,
                expand: true,
                onPressed: () => _deleteAll(context),
              ),
              const SizedBox(height: Space.s5),

              // Privacy
              _Section(label: t('parent.policy')),
              AppButton(
                label: t('parent.policy'),
                icon: Icons.shield_outlined,
                variant: AppButtonVariant.outline,
                expand: true,
                onPressed: () => _policy(context),
              ),
              const SizedBox(height: Space.s5),

              Text('${t('parent.version')}: $kAppVersion', style: text.bodySmall),
              const SizedBox(height: Space.s6),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _deleteAll(BuildContext context) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t('gallery.deleteAll')),
        content: Text(t('gallery.deleteAllBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(t('common.cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(t('common.delete')),
          ),
        ],
      ),
    );
    if (sure != true) return;
    await PicturesStore.instance.deleteAll();
  }

  void _policy(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t('parent.policy')),
        content: SizedBox(
          width: 400,
          child: SingleChildScrollView(
            child: Text(t('parent.policyBody')),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(t('common.back')),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.s2),
      child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
    );
  }
}
