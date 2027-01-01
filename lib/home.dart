import 'package:flutter/material.dart';

import 'app_state.dart';
import 'audio_service.dart';
import 'avatar_animation.dart';
import 'characters.dart';

/// Home: all five animated friends, tap one to hear their own voice
/// (with lip-sync), plus big menu cards into every activity.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpen});

  /// Opens a section by id: draw, designs, games, stories, skills,
  /// learn, gallery.
  final void Function(String section) onOpen;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Assalam-o-Alaikum, chhotay artist!',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const Text(
          'Apne dost ko tap karo, wo tum se baat karega. '
          'Tap a friend to hear their voice!',
          style: TextStyle(fontSize: 16),
        ),
        const SizedBox(height: 14),
        _FriendsRow(),
        const SizedBox(height: 10),
        _SpeechBubble(),
        const SizedBox(height: 18),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.25,
          children: [
            _MenuCard('🎨', 'Draw', 'Drawing banao', () => onOpen('draw')),
            _MenuCard('🖼️', 'Designs', '1200+ rang bharne wali tasveerein',
                () => onOpen('designs')),
            _MenuCard('🎮', 'Games', 'Rangon wale khel', () => onOpen('games')),
            _MenuCard('📖', 'Stories', 'Rang bharo, kahani suno',
                () => onOpen('stories')),
            _MenuCard('⭐', '50 Skills', 'Drawing seekho, sitare jeeto',
                () => onOpen('skills')),
            _MenuCard('🔤', 'Learn', 'Letters, haroof, numbers',
                () => onOpen('learn')),
            _MenuCard(
                '💾', 'My Gallery', 'Meri drawings', () => onOpen('gallery')),
            _MenuCard('🦋', 'Quick Colour', 'Seb, machli, ghar, phool',
                () => onOpen('colour')),
          ],
        ),
        const SizedBox(height: 16),
        AnimatedBuilder(
          animation: ProgressStore.instance,
          builder: (context, _) => Card(
            child: ListTile(
              leading: const Text('⭐', style: TextStyle(fontSize: 30)),
              title:
                  Text('Tumhare sitare: ${ProgressStore.instance.totalStars}'),
              subtitle:
                  const Text('Skills mukammal karo aur sitare jama karo!'),
            ),
          ),
        ),
      ],
    );
  }
}

class _FriendsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String?>(
      valueListenable: AudioService.instance.speakingCharacter,
      builder: (context, speaking, _) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (final character in kCharacters)
              GestureDetector(
                onTap: () =>
                    AudioService.instance.speak(character.id, 'greeting'),
                child: Column(
                  children: [
                    AnimatedAvatar(
                      assetPath: character.imageAsset,
                      size: speaking == character.id ? 76 : 64,
                      mood: speaking == character.id
                          ? AvatarMood.talk
                          : AvatarMood.idle,
                      speaking: speaking == character.id,
                    ),
                    const SizedBox(height: 4),
                    Text(character.nameEn,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _SpeechBubble extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: AudioService.instance.lastLine,
      builder: (context, line, _) {
        if (line == null) return const SizedBox.shrink();
        final character = characterById(line.character);
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFFCCBC), width: 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${character.nameEn}: ${line.en}',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(line.ur, style: const TextStyle(fontSize: 15)),
            ],
          ),
        );
      },
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard(this.emoji, this.title, this.subtitle, this.onTap);
  final String emoji;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 38)),
              const SizedBox(height: 6),
              Text(title,
                  style: const TextStyle(
                      fontSize: 19, fontWeight: FontWeight.w800)),
              Text(subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small avatar + bubble header reused on activity screens, with
/// lip-sync while that character's voice clip plays.
class CharacterHeader extends StatelessWidget {
  const CharacterHeader({super.key, required this.characterId});
  final String characterId;

  @override
  Widget build(BuildContext context) {
    final character = characterById(characterId);
    return ValueListenableBuilder<String?>(
      valueListenable: AudioService.instance.speakingCharacter,
      builder: (context, speaking, _) {
        return ValueListenableBuilder(
          valueListenable: AudioService.instance.lastLine,
          builder: (context, line, _) {
            final showLine = line != null && line.character == characterId;
            return Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () =>
                        AudioService.instance.speak(characterId, 'greeting'),
                    child: AnimatedAvatar(
                      assetPath: character.imageAsset,
                      size: 62,
                      mood: speaking == characterId
                          ? AvatarMood.talk
                          : AvatarMood.idle,
                      speaking: speaking == characterId,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: const Color(0xFFFFCCBC), width: 2),
                      ),
                      child: Text(
                        showLine
                            ? '${line.en}\n${line.ur}'
                            : '${character.catchphraseEn}\n'
                                '${character.catchphraseUr}',
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
