import 'package:supabase_flutter/supabase_flutter.dart';

class AuthErrorHandler {
  AuthErrorHandler._();

  static String getFriendlyErrorMessage(Object error) {
    var message = error.toString().toLowerCase();
    if (error is AuthException) {
      message = error.message.toLowerCase();
    }

    if (message.contains('invalid login credentials') ||
        message.contains('invalid credentials') ||
        message.contains('user not found') ||
        message.contains('email or password')) {
      return 'الإيميل أو الباسورد غلط، تأكد وجرب تاني';
    }
    if (message.contains('already registered') ||
        message.contains('already exists') ||
        message.contains('user already exists') ||
        message.contains('email already registered')) {
      return 'الإيميل ده مسجل عندنا قبل كده، جرب تدخل بيه';
    }
    if (message.contains('email not confirmed') ||
        message.contains('email confirmation')) {
      return 'أكد بريدك الإلكتروني من الرسالة اللي وصلتك وجرب تاني';
    }
    if (message.contains('network') ||
        message.contains('socketexception') ||
        message.contains('failed host lookup') ||
        message.contains('connection timed out') ||
        message.contains('timeout')) {
      return 'تأكد من اتصالك بالإنترنت وحاول تاني';
    }
    if (message.contains('rate limit') ||
        message.contains('too many requests')) {
      return 'محاولات كتير! استنى دقيقة وجرب تاني';
    }
    if (message.contains('too short') ||
        message.contains('at least') ||
        message.contains('minimum password length') ||
        message.contains('weak password')) {
      return 'كلمة المرور قصيرة جداً (محتاجة 8 خانات)';
    }

    return 'حدث خطأ، يرجى المحاولة مرة أخرى';
  }
}
