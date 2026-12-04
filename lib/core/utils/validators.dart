class AppValidators {
  AppValidators._();

  // فحص الاسم
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال اسمك بالكامل';
    }
    if (value.trim().length < 2) {
      return 'الاسم يجب أن يكون 2 أحرف على الأقل';
    }
    return null;
  }

  // فحص البريد الإلكتروني
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال البريد الإلكتروني';
    }
    // Regex قياسي لفحص صيغة الإيميل الصحيحة
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(value.trim())) {
      return 'صيغة البريد الإلكتروني غير صحيحة';
    }
    return null;
  }

  // 1. فحص الباسورد عند "إنشاء حساب جديد" (Strict)
  static String? validateSignUpPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال كلمة المرور';
    }
    if (value.length < 8) {
      return 'كلمة المرور لازم تكون 8 خانات على الأقل';
    }
    if (!RegExp(r'^(?=.*[a-zA-Z])(?=.*[0-9]).+$').hasMatch(value)) {
      return 'يجب أن تحتوي كلمة المرور على حروف وأرقام';
    }
    return null;
  }

  // 2. فحص الباسورد عند "تسجيل الدخول" (Simple)
  static String? validateLoginPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال كلمة المرور';
    }
    // في الدخول ميهمناش الفورمات، بنسيب السيرفر هو اللي يقرر
    return null;
  }
}
