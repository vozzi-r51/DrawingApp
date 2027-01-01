import 'dart:math';

import 'package:flutter/material.dart';

/// Avatar animation states used across the app.
///
/// Full character clips (wave, talk, clap) are produced from the final
/// avatar designs; this widget gives every avatar calm in-app motion
/// between clips: gentle idle bobbing and blinking-scale breathing,
/// a wave tilt on greeting, a happy jump on praise, and a soft pulse
/// while the avatar is "talking" (speech bubble + human voice clip).
enum AvatarMood { idle, wave, talk, celebrate, think, sleepy }

class AnimatedAvatar extends StatefulWidget {
  const AnimatedAvatar({
    super.key,
    required this.assetPath,
    this.mood = AvatarMood.idle,
    this.size = 64,
    this.celebrateTick = 0,
  });

  final String assetPath;
  final AvatarMood mood;
  final double size;

  /// Increment to replay the celebrate jump (e.g. on praise).
  final int celebrateTick;

  @override
  State<AnimatedAvatar> createState() => _AnimatedAvatarState();
}

class _AnimatedAvatarState extends State<AnimatedAvatar>
    with TickerProviderStateMixin {
  late final AnimationController _idle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat(reverse: true);

  late final AnimationController _jump = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  @override
  void didUpdateWidget(AnimatedAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.celebrateTick != oldWidget.celebrateTick ||
        (widget.mood == AvatarMood.celebrate &&
            oldWidget.mood != AvatarMood.celebrate)) {
      _jump.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _idle.dispose();
    _jump.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_idle, _jump]),
      builder: (context, child) {
        final t = _idle.value; // 0..1..0 gentle breathing
        final bob = -3.0 * sin(t * pi);
        final jump = -14.0 * sin(_jump.value * pi);
        final waveTilt = widget.mood == AvatarMood.wave
            ? 0.10 * sin(t * pi * 4)
            : 0.03 * sin(t * pi);
        final talkPulse = widget.mood == AvatarMood.talk
            ? 1.0 + 0.04 * sin(t * pi * 6)
            : 1.0 + 0.015 * sin(t * pi);
        return Transform.translate(
          offset: Offset(0, bob + jump),
          child: Transform.rotate(
            angle: waveTilt,
            child: Transform.scale(scale: talkPulse, child: child),
          ),
        );
      },
      child: ClipOval(
        child: Image.asset(
          widget.assetPath,
          width: widget.size,
          height: widget.size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => CircleAvatar(
            radius: widget.size / 2,
            child: Icon(Icons.pets, size: widget.size / 2),
          ),
        ),
      ),
    );
  }
}
