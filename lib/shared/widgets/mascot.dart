import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:rive/rive.dart' as rive;

import 'package:klankie/shared/services/speaker_service.dart';

enum MascotMood { normal, happy, sad }

// Laat alle hamstertjes op het scherm tegelijk reageren (een provider).
// De spelletjes roepen cheer() bij een juist en oops() bij een fout antwoord.
// Een gebeurtenis: welke reactie, en een teller zodat twee keer na elkaar
// "juist" ook twee keer een sprong geeft.
class MascotEvent {
  final MascotMood mood;
  final int count;

  const MascotEvent(this.mood, this.count);
}

class MascotEvents extends Notifier<MascotEvent> {
  @override
  MascotEvent build() {
    return const MascotEvent(MascotMood.normal, 0);
  }

  void cheer() {
    state = MascotEvent(MascotMood.happy, state.count + 1);
  }

  void oops() {
    state = MascotEvent(MascotMood.sad, state.count + 1);
  }
}

final mascotEventsProvider = NotifierProvider<MascotEvents, MascotEvent>(
  MascotEvents.new,
);

// Het muisje uit de mockup (nu een hamstertje uit Rive).
// Rive-figuur: "Hamster" van ersanakpinarr, licentie CC BY 4.0
// (https://rive.app/marketplace/15474-29211-hamster/).
// Is er een Rive-bestand, dan leeft het muisje (extra technologie: Rive):
// het praat mee met de stem en reageert op goede en foute antwoorden.
// Zonder Rive-bestand tonen we het gewone plaatje (of een emoji).
class Mascot extends ConsumerStatefulWidget {
  static const String riveFile = 'assets/rive/klankie.riv';
  // Het artboard met alleen het hamstertje. Het standaard-artboard
  // ("HasmterNested") heeft een donkere achtergrond.
  static const String artboardName = 'Artboard';

  // Het bestand wordt maar één keer geladen, voor alle muisjes samen.
  static Future<rive.File?>? loading;

  final double size;
  final MascotMood mood;

  const Mascot({super.key, this.size = 80, this.mood = MascotMood.normal});

  static Future<rive.File?> loadFile() {
    loading ??= tryLoadFile();
    return loading!;
  }

  static Future<rive.File?> tryLoadFile() async {
    try {
      // Bestaat het bestand niet? Dan stopt het hier (ook in de tests).
      await rootBundle.load(riveFile);
      bool isReady = await rive.RiveNative.init();
      if (!isReady) {
        return null;
      }
      return await rive.File.asset(riveFile, riveFactory: rive.Factory.rive);
    } catch (error) {
      return null;
    }
  }

  @override
  ConsumerState<Mascot> createState() {
    return _MascotState();
  }
}

class _MascotState extends ConsumerState<Mascot> with TickerProviderStateMixin {
  late final SpeakerService speaker;

  rive.RiveWidgetController? controller;
  rive.ViewModelInstance? viewModel;

  // Eigen Flutter-animaties rond het figuurtje. Die werken altijd,
  // ook als het Rive-bestand zelf geen praat-, blij- of boos-animatie heeft.
  // Blij = twee sprongetjes, verdrietig = nee schudden.
  late AnimationController moodController;
  // Praten = zacht op en neer veren (squash and stretch).
  late AnimationController talkController;
  // Welke reactie nu speelt (blij of verdrietig).
  MascotMood reaction = MascotMood.normal;

  @override
  void initState() {
    super.initState();
    speaker = ref.read(speakerServiceProvider);
    moodController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    talkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    speaker.isTalking.addListener(updateTalking);
    // listenManual: luisteren buiten build(). Riverpod stopt vanzelf
    // met luisteren als dit widget verdwijnt.
    ref.listenManual(mascotEventsProvider, (previous, next) {
      if (next.mood == MascotMood.happy) {
        playHappy();
      } else if (next.mood == MascotMood.sad) {
        playSad();
      }
    });
    startRive();
    updateTalking();
    showMood();
  }

  Future<void> startRive() async {
    rive.File? file = await Mascot.loadFile();
    if (file == null || !mounted) {
      return;
    }
    rive.RiveWidgetController newController;
    try {
      newController = rive.RiveWidgetController(
        file,
        artboardSelector: rive.ArtboardSelector.byName(Mascot.artboardName),
      );
    } catch (error) {
      // Geen artboard met die naam (ander bestand): het standaard-artboard.
      newController = rive.RiveWidgetController(file);
    }
    try {
      // De eigenschappen isTalking, happy en sad uit de Rive-editor.
      viewModel = newController.dataBind(rive.DataBind.auto());
    } catch (error) {
      // Geen view model: het figuurtje beweegt (Rive), en de Flutter-
      // animaties hieronder zorgen voor praten, blij en verdrietig.
      viewModel = null;
    }
    setState(() {
      controller = newController;
    });
    updateTalking();
  }

  void updateTalking() {
    bool isTalking = speaker.isTalking.value;
    viewModel?.boolean('isTalking')?.value = isTalking;
    if (isTalking) {
      talkController.repeat(reverse: true);
    } else {
      talkController.animateTo(0);
    }
  }

  void showMood() {
    if (widget.mood == MascotMood.happy) {
      playHappy();
    }
    if (widget.mood == MascotMood.sad) {
      playSad();
    }
  }

  // Juist antwoord: de echte sprong uit Rive en twee Flutter-sprongetjes.
  void playHappy() {
    viewModel?.trigger('happy')?.trigger();
    // Het hamstertje springt in Rive met de trigger "Trigger 1".
    // Dat is een state machine input: die werkt nog, maar Rive raadt nu
    // data binding aan (zoals 'happy' hierboven).
    // ignore: deprecated_member_use
    controller?.stateMachine.trigger('Trigger 1')?.fire();
    reaction = MascotMood.happy;
    moodController.forward(from: 0);
  }

  // Fout antwoord: nee schudden.
  void playSad() {
    viewModel?.trigger('sad')?.trigger();
    reaction = MascotMood.sad;
    moodController.forward(from: 0);
  }

  @override
  void didUpdateWidget(Mascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mood != widget.mood) {
      showMood();
    }
  }

  @override
  void dispose() {
    speaker.isTalking.removeListener(updateTalking);
    moodController.dispose();
    talkController.dispose();
    viewModel?.dispose();
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget figure = _Figure(controller: controller, size: widget.size);
    // Alleen versiering: de schermlezer slaat het hamstertje over.
    return ExcludeSemantics(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: Listenable.merge([moodController, talkController]),
          builder: (BuildContext context, Widget? child) {
            double t = moodController.value;
            double dx = 0;
            double dy = 0;
            if (moodController.isAnimating) {
              if (reaction == MascotMood.happy) {
                // Twee sprongetjes: |sin| geeft twee bogen omhoog.
                dy = -sin(t * 2 * pi).abs() * widget.size * 0.25;
              }
              if (reaction == MascotMood.sad) {
                // Nee schudden dat steeds zachter wordt.
                dx = sin(t * 6 * pi) * widget.size * 0.08 * (1 - t);
              }
            }
            // Praten: wat hoger en smaller, en een beetje naar de oefening
            // toe leunen (die staat rechts), alsof het hamstertje uitlegt.
            double talk = Curves.easeInOut.transform(talkController.value);
            return Transform.translate(
              offset: Offset(dx, dy),
              child: Transform.rotate(
                angle: talk * 0.06,
                alignment: Alignment.bottomCenter,
                child: Transform.scale(
                  scaleX: 1 - talk * 0.04,
                  scaleY: 1 + talk * 0.07,
                  alignment: Alignment.bottomCenter,
                  child: child,
                ),
              ),
            );
          },
          child: figure,
        ),
      ),
    );
  }
}

// Het figuurtje zelf: Rive als het bestand er is, anders het plaatje,
// en als ook dat ontbreekt een emoji.
class _Figure extends StatelessWidget {
  final rive.RiveWidgetController? controller;
  final double size;

  const _Figure({required this.controller, required this.size});

  @override
  Widget build(BuildContext context) {
    if (controller != null) {
      return rive.RiveWidget(controller: controller!, fit: rive.Fit.contain);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(size / 2),
      child: Image.asset(
        'assets/images/mascotte.jpg',
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) {
          return Center(
            child: Text('🐭', style: TextStyle(fontSize: size * 0.7)),
          );
        },
      ),
    );
  }
}
