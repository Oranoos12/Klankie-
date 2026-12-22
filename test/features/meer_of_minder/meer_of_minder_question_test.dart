// Tests voor de vragen van "Meer of minder".
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:klankie/features/meer_of_minder/domain/meer_of_minder_question.dart';

// Een nep-internet dat altijd dit antwoord geeft.
http.Client answer(int status, List<int> body) {
  return MockClient((request) async {
    return http.Response.bytes(body, status);
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('US9 meer of minder', () {
    test('juiste keuze is true, foute keuze is false', () {
      MeerOfMinderQuestion question = MeerOfMinderQuestion(
        number: 3,
        isMore: true,
        options: [2, 4, 5],
      );
      expect(question.isCorrect(4), true);
      expect(question.isCorrect(5), false);
    });

    test('1 minder dan 3 is 2', () {
      MeerOfMinderQuestion question = MeerOfMinderQuestion(
        number: 3,
        isMore: false,
        options: [1, 2, 3],
      );
      expect(question.answer(), 2);
    });

    test('willekeurige vragen hebben altijd het juiste antwoord erbij', () {
      for (int i = 0; i < 200; i++) {
        MeerOfMinderQuestion question = MeerOfMinderQuestion.random();
        expect(question.options.length, 3);
        expect(question.options.contains(question.answer()), true);
        for (final int option in question.options) {
          expect(option >= 1, true);
        }
      }
    });
  });
}
