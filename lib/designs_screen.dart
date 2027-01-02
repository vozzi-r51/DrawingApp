import 'package:flutter/material.dart';

import 'app_state.dart';
import 'art_library.dart';
import 'audio_service.dart';
import 'drawing_canvas.dart';
import 'home.dart';
import 'l10n.dart';
import 'theme3d.dart';
import 'ui_strings.dart';
import 'vector/vector_library_screen.dart';
import 'design/responsive.dart';

/// Browse the new artwork: real, hand-drawn colouring pages with thick
/// outlines and large fill-friendly regions. Tap one to open it in the
/// canvas and use the bucket tool to fill any region.
class DesignsScreen extends StatefulWidget {
  const DesignsScreen({super.key});

  @override
  State<DesignsScreen> createState() => _DesignsScreenState();
}

class _DesignsScreenState extends State<DesignsScreen> {
  String _categoryId = kArtCategories.first.id;
  String _query = '';

  List<ColouringPage> get _visible => _query.trim().isEmpty
      ? pagesForCategory(_categoryId)
      : searchPages(_query);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const CharacterHeader(characterId: 'zimal', feature: 'colour'),
        _VectorPageCard(),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: TextField(
            decoration: InputDecoration(
              hintText: t('designs.search'),
              prefixIcon: const Icon(Icons.search_rounded),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 4),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        SizedBox(
          height: 60,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: kArtCategories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final category = kArtCategories[i];
              final selected = _categoryId == category.id && _query.isEmpty;
              return ChoiceChip(
                avatar: Text(category.emoji),
                label: Text(
                  '${category.name(isUrdu)} '
                  '(${num3(pagesForCategory(category.id).length)})',
                ),
                selected: selected,
                onSelected: (_) => setState(() {
                  _categoryId = category.id;
                  _query = '';
                }),
              );
            },
          ),
        ),
        Expanded(
          child: _visible.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(t('designs.empty'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 17, color: K3D.inkSoft)),
                  ),
                )
              : GridView.builder(
                  // `main.dart` uses extendBody, so the grid runs behind the
                  // nav bar; clear it plus one breathing step.
                  padding: insetsForSize(MediaQuery.sizeOf(context),
                      top: 4, bottom: navBarHeight(context) + Space.s4),
                  gridDelegate: appGridDelegate(context,
                      maxCard: 168, aspect: 0.94, gutter: 10),
                  itemCount: _visible.length,
                  itemBuilder: (context, i) =>
                      _PageCard(page: _visible[i]),
                ),
        ),
      ],
    );
  }
}

/// The Vector Art Engine's own library, offered next to the existing raster
/// pages without touching them. Everything else on this screen stays exactly
/// as it was: tapping this card opens the vector Art Library (the hand-drawn
/// elephant prototype plus every generated animal page).
class _VectorPageCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      child: DepthCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        colors: const [Color(0xFFFFFFFF), Color(0xFFFFF3D6)],
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => const VectorLibraryScreen(),
          ),
        ),
        child: Row(
          children: [
            const Text('🦁', style: TextStyle(fontSize: 30)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${ui('Art Library')} · ${vectorLibrarySummary()}',
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w900),
                  ),
                  Text(
                    ui('Crisp at any size — tap a shape to fill it'),
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: K3D.ink),
          ],
        ),
      ),
    );
  }
}

class _PageCard extends StatelessWidget {
  const _PageCard({required this.page});

  final ColouringPage page;

  @override
  Widget build(BuildContext context) {
    final category = artCategoryById(page.categoryId);
    final colors = K3D.colorsFor(category.id);
    return DepthCard(
      padding: const EdgeInsets.all(8),
      colors: [
        Color.lerp(Colors.white, colors.first, 0.10)!,
        Color.lerp(Colors.white, colors.last, 0.16)!,
      ],
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PageColouringScreen(page: page),
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: ColoredBox(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Image.asset(
                    page.asset,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.medium,
                    errorBuilder: (_, __, ___) => Center(
                      child: Text(page.emoji,
                          style: const TextStyle(fontSize: 40)),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${page.emoji} ${page.title(isUrdu)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 13.5, fontWeight: FontWeight.w900, color: K3D.ink),
          ),
        ],
      ),
    );
  }
}

/// One colouring page opened in the canvas: bucket fill any region,
/// draw, stamp and save to the gallery.
///
/// Guided colouring is on by default: three gentle steps ("fill the big
/// shapes", "now the small bits", "add your own touch") with the same
/// 1-2-3 bar as the games. Any paint action counts — a brush stroke or a
/// bucket fill — and the guide is only ever a help: a child can switch it
/// off with the lamp button and colour freely, and a page never loses a
/// finished step.
class PageColouringScreen extends StatefulWidget {
  const PageColouringScreen({super.key, required this.page});

  final ColouringPage page;

  @override
  State<PageColouringScreen> createState() => _PageColouringScreenState();
}

class _PageColouringScreenState extends State<PageColouringScreen> {
  /// 1-based guided step, starting where the saved steps left off.
  late int _step;

  /// Every paint action on this page: a stroke, a stamp or a fill.
  int _touches = 0;

  late bool _finished;
  bool _guideOn = true;

  @override
  void initState() {
    super.initState();
    final done = ProgressStore.instance.stepsForPage(widget.page.id);
    _finished = done >= kGuidedColourSteps.length;
    _step = _finished ? kGuidedColourSteps.length : done + 1;
  }

  String get _caption => isUrdu
      ? 'مرحلہ ${num3(_step)} از ${num3(kGuidedColourSteps.length)}'
      : 'Step $_step of ${kGuidedColourSteps.length}';

  String get _prompt => isUrdu
      ? kGuidedColourSteps[_step - 1].$2
      : kGuidedColourSteps[_step - 1].$1;

  String get _allDoneLine => isUrdu
      ? 'تینوں مرحلے مکمل! گیلری میں محفوظ کرو 🌟'
      : 'All three steps done! Save it in the gallery 🌟';

  String get _nextStepLine => isUrdu
      ? 'مرحلہ ${num3(_step)}! شاباش 🎉'
      : 'Step $_step! Well done 🎉';

  void _toast(String line) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(line)),
    );
  }

  /// One paint action happened. Steps are never failed, they just wait.
  void _onTouch() {
    if (!_guideOn) return;
    final touches = _touches + 1;
    setState(() => _touches = touches);
    if (_finished) return;
    if (touches < kGuidedColourTouches[_step - 1]) return;

    final wasLast = _step >= kGuidedColourSteps.length;
    ProgressStore.instance.awardPageStep(widget.page.id);
    AudioService.instance.praise('zimal');
    setState(() {
      if (wasLast) {
        _finished = true;
      } else {
        _step += 1;
      }
    });
    _toast(_finished ? _allDoneLine : _nextStepLine);
  }

  @override
  Widget build(BuildContext context) {
    final category = artCategoryById(widget.page.categoryId);
    final need = kGuidedColourTouches[_step - 1];
    final shown = _touches > need ? need : _touches;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(widget.page.title(isUrdu)),
        actions: [
          IconButton(
            tooltip: ui('Guide'),
            onPressed: () => setState(() => _guideOn = !_guideOn),
            icon: Icon(
              _guideOn ? Icons.lightbulb : Icons.lightbulb_outline,
              color: _guideOn ? K3D.mango : null,
            ),
          ),
        ],
      ),
      body: Screen3D(
        accent: category.id,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(top: kToolbarHeight + 8),
            child: Column(
              children: [
                if (_guideOn) ...[
                  ThreeStepBar(
                    current:
                        _finished ? kGuidedColourSteps.length + 1 : _step,
                    count: kGuidedColourSteps.length,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 2, 14, 6),
                    child: Column(
                      children: [
                        Text(
                          _finished ? _allDoneLine : _caption,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _prompt,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                        if (!_finished) ...[
                          const SizedBox(height: 3),
                          Text(
                            '🖌️ ${num3(shown)} / ${num3(need)}',
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                Expanded(
                  child: DrawingCanvas(
                    backgroundAsset: widget.page.asset,
                    // Quick Colour is the adventure step "Fill a quick colour
                    // page"; the big designs are "Colour a design".
                    adventureStep:
                        widget.page.quick ? 'colour1' : 'designs1',
                    voiceCharacter: 'zimal',
                    showStamps: false,
                    saveLabel: t('common.save'),
                    onTouch: _onTouch,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
