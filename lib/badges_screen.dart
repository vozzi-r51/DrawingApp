import 'package:flutter/material.dart';

import 'app_state.dart';
import 'badges.dart';
import 'l10n.dart';
import 'theme3d.dart';

/// The reward shelf: every badge, earned or still to come, with plain
/// progress lines ("۶ / ۱۰ ستارے"). Nothing here is competitive — the
/// badges only ever say what the child has done, never what they lack.
class BadgeShelfScreen extends StatelessWidget {
  const BadgeShelfScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(isUrdu ? 'انعام' : 'Rewards'),
      ),
      body: Screen3D(
        accent: 'colour',
        child: AnimatedBuilder(
          animation: ProgressStore.instance,
          builder: (context, _) {
            final unlocked = unlockedBadgeCount();
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(top: kToolbarHeight),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                  children: [
                    DepthCard(
                      colors: const [Color(0xFFFFF7E2), Color(0xFFFFE9C2)],
                      child: Row(
                        children: [
                          const Icon3D(emoji: '🏆', size: 52),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              isUrdu
                                  ? '${num3(unlocked)} / ${num3(kBadges.length)} '
                                      'انعام مل گئے'
                                  : '$unlocked of ${kBadges.length} badges earned',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: K3D.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    for (final badge in kBadges) ...[
                      _BadgeTile(badge: badge),
                      const SizedBox(height: 10),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      isUrdu
                          ? 'انعام کبھی چھنٹے نہیں جاتے۔ آہستہ آہستہ، تمہاری رفتار سے۔'
                          : 'Badges are never taken away. One small step at a time, '
                              'at your own pace.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 13, color: K3D.inkSoft),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({required this.badge});

  final RewardBadge badge;

  @override
  Widget build(BuildContext context) {
    final done = badgeUnlocked(badge);
    final progress = badgeProgress(badge);
    final shown = progress > badge.target ? badge.target : progress;
    return DepthCard(
      padding: const EdgeInsets.all(14),
      colors: done
          ? const [Color(0xFFEAFBF0), Color(0xFFD3F1DF)]
          : const [Colors.white, Color(0xFFFFFBF3)],
      child: Row(
        children: [
          Opacity(
            opacity: done ? 1 : 0.45,
            child: Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: done ? K3D.mint : K3D.creamDeep,
                  width: 3,
                ),
              ),
              child: Text(badge.emoji, style: const TextStyle(fontSize: 26)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        badge.name(isUrdu),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: K3D.ink,
                        ),
                      ),
                    ),
                    Text(
                      done
                          ? (isUrdu ? '✓ مل گیا' : '✓ earned')
                          : '${num3(shown)} / ${num3(badge.target)}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: done ? const Color(0xFF2E9E5B) : K3D.inkSoft,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  badge.how(isUrdu),
                  style: const TextStyle(fontSize: 12.5, color: K3D.inkSoft),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: badge.target == 0
                        ? 0
                        : (shown / badge.target).toDouble(),
                    minHeight: 7,
                    backgroundColor: K3D.creamDeep,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      done ? K3D.mint : K3D.mango,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
