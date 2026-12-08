import 'package:ajyal/core/extensions/string_ext.dart';
import 'package:ajyal/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StringX', () {
    test('isValidEmail', () {
      expect('admin@ajyal.ps'.isValidEmail, isTrue);
      expect(' a.b+c@mail.co.uk '.isValidEmail, isTrue);
      expect('no-at-sign.com'.isValidEmail, isFalse);
      expect('a@b'.isValidEmail, isFalse);
      expect(''.isValidEmail, isFalse);
    });

    test('isValidPhone accepts Palestinian mobile formats', () {
      expect('0599123456'.isValidPhone, isTrue);
      expect('0569123456'.isValidPhone, isTrue);
      expect('059 912-3456'.isValidPhone, isTrue);
      expect('+970599123456'.isValidPhone, isTrue);
      expect('00972569123456'.isValidPhone, isTrue);
    });

    test('isValidPhone rejects other numbers', () {
      expect('0581234567'.isValidPhone, isFalse); // wrong prefix
      expect('059912345'.isValidPhone, isFalse); // too short
      expect('05991234567'.isValidPhone, isFalse); // too long
      expect('abc'.isValidPhone, isFalse);
    });

    test('initials', () {
      expect('Yousef Ahmad'.initials, 'YA');
      expect('admin'.initials, 'A');
      expect('يوسف أحمد'.initials, 'يأ');
      expect('   '.initials, '?');
    });
  });

  group('Validators', () {
    test('required', () {
      expect(Validators.required(null), isNotNull);
      expect(Validators.required('   '), isNotNull);
      expect(Validators.required('x'), isNull);
    });

    test('email / phone ignore empty values (combine with required)', () {
      expect(Validators.email(''), isNull);
      expect(Validators.phone(null), isNull);
      expect(Validators.email('bad'), isNotNull);
      expect(Validators.phone('123'), isNotNull);
    });

    test('password needs at least 8 characters', () {
      expect(Validators.password('1234567'), isNotNull);
      expect(Validators.password('12345678'), isNull);
    });

    test('matches compares with the other field at validation time', () {
      var other = 'secret12';
      final v = Validators.matches(() => other);
      expect(v('secret12'), isNull);
      other = 'changed';
      expect(v('secret12'), isNotNull);
    });

    test('numbers', () {
      expect(Validators.positiveInt('0'), isNotNull);
      expect(Validators.positiveInt('5'), isNull);
      expect(Validators.positiveInt('1.5'), isNotNull);
      expect(Validators.nonNegativeNumber('0'), isNull);
      expect(Validators.nonNegativeNumber('-1'), isNotNull);
      expect(Validators.nonNegativeNumber('2.5'), isNull);
    });

    test('compose returns the first error', () {
      final v = Validators.compose([Validators.required, Validators.email]);
      expect(v(''), Validators.required(''));
      expect(v('bad'), Validators.email('bad'));
      expect(v('ok@mail.com'), isNull);
    });
  });
}
