// Tests voor het controleren van de voornaam.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:klankie/features/welcome/domain/name_validator.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Voornaam controleren', () {
    test('gewone voornamen zijn goed', () {
      expect(NameValidator.isValid('Eyad'), true);
      expect(NameValidator.isValid('Zoë'), true);
      expect(NameValidator.isValid('Anne-Sophie'), true);
      expect(NameValidator.isValid("D'Andre"), true);
    });

    test('leeg, cijfers, tekens en te lang zijn fout', () {
      expect(NameValidator.isValid(''), false);
      expect(NameValidator.isValid('Eyad1'), false);
      expect(NameValidator.isValid('<b>Eyad</b>'), false);
      expect(NameValidator.isValid('-Eyad'), false);
      expect(NameValidator.isValid('a' * 21), false);
    });

    test('spaties worden opgeruimd', () {
      expect(NameValidator.clean('  Anne   Sophie '), 'Anne Sophie');
    });
  });
}
