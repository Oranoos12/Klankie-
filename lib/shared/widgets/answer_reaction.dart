import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:klankie/shared/domain/quiz_round.dart';
import 'package:klankie/shared/widgets/flying_star.dart';
import 'package:klankie/shared/widgets/mascot.dart';

// Wat het scherm laat zien na een antwoord: een vliegende ster en een
// blij hamstertje, of een verdrietig hamstertje. Dit is pure UI, daarom
// staat het hier en niet in de controller.
void reactToAnswer(BuildContext context, WidgetRef ref, AnswerResult result) {
  MascotEvents mascot = ref.read(mascotEventsProvider.notifier);
  switch (result) {
    case AnswerResult.correctWithStar:
      FlyingStar.fly(context);
      mascot.cheer();
    case AnswerResult.correct:
      mascot.cheer();
    case AnswerResult.wrong:
      mascot.oops();
    case AnswerResult.ignored:
      break;
  }
}
