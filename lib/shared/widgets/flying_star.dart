import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:klankie/features/progress/presentation/progress_notifier.dart';
import 'package:klankie/features/progress/domain/game.dart';
import 'package:klankie/core/theme/style.dart';

// Animatie: een verdiende ster vliegt van de plek waar het kind tikte
// naar de sterrenteller in de titelbalk.

// Onthoudt waar het kind het laatst op het scherm tikte.
// De vliegende ster vertrekt vanaf die plek.
class TapTracker extends StatelessWidget {
  static Offset? lastTap;

  final Widget child;

  const TapTracker({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (PointerDownEvent event) {
        lastTap = event.position;
      },
      child: child,
    );
  }
}

// Ster met het aantal sterren, rechts in de titelbalk.
// Komt er een vliegende ster aan, dan springt de teller even op.
class StarCounter extends ConsumerStatefulWidget {
  final Game game;

  const StarCounter({super.key, required this.game});

  @override
  ConsumerState<StarCounter> createState() {
    return StarCounterState();
  }
}

class StarCounterState extends ConsumerState<StarCounter>
    with SingleTickerProviderStateMixin {
  // De teller die nu op het scherm staat. Daar vliegt de ster naartoe.
  static StarCounterState? active;

  int stars = 0;
  late AnimationController bumpController;
  late Animation<double> bump;

  @override
  void initState() {
    super.initState();
    active = this;
    bumpController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    // Eerst groot worden, dan terugveren.
    bump = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 1.5,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.5,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.elasticOut)),
        weight: 70,
      ),
    ]).animate(bumpController);
    loadStars();
  }

  @override
  void dispose() {
    if (active == this) {
      active = null;
    }
    bumpController.dispose();
    super.dispose();
  }

  Future<void> loadStars() async {
    // ref.read, niet watch: het getal verandert pas als de ster aankomt.
    int saved = ref.read(progressProvider).starsFor(widget.game);
    if (!mounted) {
      return;
    }
    setState(() {
      stars = saved;
    });
  }

  // Het midden van de teller op het scherm.
  Offset? center() {
    RenderObject? box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) {
      return null;
    }
    return box.localToGlobal(box.size.center(Offset.zero));
  }

  Future<void> starArrived() async {
    if (!mounted) {
      return;
    }
    await loadStars();
    if (!mounted) {
      return;
    }
    bumpController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: bump,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.yellow,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.dark, width: 3),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star_rounded, color: AppColors.gold, size: 30),
            const SizedBox(width: 4),
            Text('$stars', style: AppText.title(22)),
          ],
        ),
      ),
    );
  }
}

// Laat een ster van de laatste tik naar de sterrenteller vliegen.
class FlyingStar {
  static void fly(BuildContext context) {
    StarCounterState? counter = StarCounterState.active;

    // Animaties uit in de instellingen van het toestel? Dan meteen tellen.
    if (MediaQuery.of(context).disableAnimations) {
      counter?.starArrived();
      return;
    }

    Size screen = MediaQuery.of(context).size;
    Offset start = TapTracker.lastTap ?? screen.center(Offset.zero);
    Offset end = counter?.center() ?? Offset(screen.width - 40, 40);

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (BuildContext context) {
        return FlyingStarAnimation(
          start: start,
          end: end,
          onDone: () {
            entry.remove();
            counter?.starArrived();
          },
        );
      },
    );
    Overlay.of(context).insert(entry);
  }
}

class FlyingStarAnimation extends StatefulWidget {
  final Offset start;
  final Offset end;
  final VoidCallback onDone;

  const FlyingStarAnimation({
    super.key,
    required this.start,
    required this.end,
    required this.onDone,
  });

  @override
  State<FlyingStarAnimation> createState() {
    return _FlyingStarAnimationState();
  }
}

class _FlyingStarAnimationState extends State<FlyingStarAnimation>
    with SingleTickerProviderStateMixin {
  static const double starSize = 44;

  late AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    controller.forward().then((value) {
      widget.onDone();
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  // Punt op de boog (kwadratische Bézier-kromme) op moment u (0 tot 1).
  // Het controlepunt ligt hoog boven start en einde: zo vliegt de ster
  // eerst omhoog en dan naar de teller.
  Offset pointOnArc(double u) {
    Offset a = widget.start;
    Offset b = widget.end;
    Offset control = Offset((a.dx + b.dx) / 2, min(a.dy, b.dy) - 150);
    double v = 1 - u;
    return a * (v * v) + control * (2 * v * u) + b * (u * u);
  }

  // Eerst "pop" groot, daarna steeds kleiner tot bij de teller.
  double scaleAt(double t) {
    if (t < 0.2) {
      return Curves.easeOutBack.transform(t / 0.2) * 1.8;
    }
    return 1.8 - Curves.easeIn.transform((t - 0.2) / 0.8) * 1.2;
  }

  // Kleine sterretjes die bij de start alle kanten op spatten.
  List<Widget> buildBurst(double t) {
    List<Widget> sparks = [];
    if (t > 0.35) {
      return sparks;
    }
    double progress = t / 0.35;
    double distance = 70 * Curves.easeOut.transform(progress);
    for (int i = 0; i < 8; i++) {
      double angle = i * pi / 4;
      Offset position =
          widget.start + Offset(cos(angle), sin(angle)) * distance;
      sparks.add(
        _Star(
          center: position,
          size: starSize * 0.35,
          angle: angle,
          opacity: 1 - progress,
        ),
      );
    }
    return sparks;
  }

  @override
  Widget build(BuildContext context) {
    // Niet aanraakbaar en niet voor de schermlezer: alleen een animatie.
    return IgnorePointer(
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: controller,
          builder: (BuildContext context, Widget? child) {
            double t = controller.value;
            double u = Curves.easeInOut.transform(t);

            List<Widget> layers = [];
            layers.addAll(buildBurst(t));

            // Een spoor van vervagende sterretjes achter de ster.
            for (int i = 4; i >= 1; i--) {
              double trailU = u - i * 0.04;
              if (trailU > 0) {
                layers.add(
                  _Star(
                    center: pointOnArc(trailU),
                    size: starSize * scaleAt(t) * (0.6 - i * 0.1),
                    angle: 0,
                    opacity: 0.5 - i * 0.1,
                  ),
                );
              }
            }

            // De ster zelf: draait anderhalve keer rond en vervaagt op het einde.
            double opacity = 1;
            if (t > 0.9) {
              opacity = (1 - t) / 0.1;
            }
            layers.add(
              _Star(
                center: pointOnArc(u),
                size: starSize * scaleAt(t),
                angle: t * 3 * pi,
                opacity: opacity,
              ),
            );

            return Stack(children: layers);
          },
        ),
      ),
    );
  }
}

// Eén ster op een plek in de Stack: grootte, draaiing en doorzichtigheid.
class _Star extends StatelessWidget {
  final double size;
  final Offset center;
  final double angle;
  final double opacity;

  const _Star({
    required this.center,
    required this.size,
    required this.angle,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: center.dx - size / 2,
      top: center.dy - size / 2,
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: Transform.rotate(
          angle: angle,
          child: Icon(
            Icons.star_rounded,
            size: size,
            color: AppColors.gold,
            shadows: const [
              Shadow(color: AppColors.dark, offset: Offset(0, 3)),
            ],
          ),
        ),
      ),
    );
  }
}
