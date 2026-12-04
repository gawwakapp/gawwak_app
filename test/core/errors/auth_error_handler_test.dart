import 'package:flutter_test/flutter_test.dart';
import 'package:gawwak_app/core/errors/auth_error_handler.dart';

void main() {
  group('AuthErrorHandler.getFriendlyErrorMessage', () {
    test('maps invalid credentials to a sign-in message', () {
      expect(
        AuthErrorHandler.getFriendlyErrorMessage(
          Exception('Invalid login credentials'),
        ),
        'الإيميل أو الباسورد غلط، تأكد وجرب تاني',
      );
    });

    test('maps Supabase password policy errors', () {
      expect(
        AuthErrorHandler.getFriendlyErrorMessage(
          Exception('Password should be at least 6 characters'),
        ),
        'كلمة المرور قصيرة جداً (محتاجة 8 خانات)',
      );
    });

    test('maps connection timeouts to a network message', () {
      expect(
        AuthErrorHandler.getFriendlyErrorMessage(
          Exception('Connection timed out'),
        ),
        'تأكد من اتصالك بالإنترنت وحاول تاني',
      );
    });

    test('uses the generic message for unknown errors', () {
      expect(
        AuthErrorHandler.getFriendlyErrorMessage(Exception('unexpected')),
        'حدث خطأ، يرجى المحاولة مرة أخرى',
      );
    });

    test('maps email or password API wording', () {
      expect(
        AuthErrorHandler.getFriendlyErrorMessage(
          Exception('Email or password is incorrect'),
        ),
        'الإيميل أو الباسورد غلط، تأكد وجرب تاني',
      );
    });

    test('maps duplicate registration errors', () {
      expect(
        AuthErrorHandler.getFriendlyErrorMessage(
          Exception('User already registered'),
        ),
        'الإيميل ده مسجل عندنا قبل كده، جرب تدخل بيه',
      );
    });
  });
}
