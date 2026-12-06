import 'package:flutter/material.dart';

import 'app_colors.dart';

/// أحجام وأنماط الخط في مكان واحد.
/// الأرقام دي هي نفس الأرقام اللي كانت مكتوبة جوه الشاشات بالظبط،
/// فالشكل مش بيتغير — بس بقى في مكان واحد بدل أرقام مكررة.
/// نوع الخط نفسه (Cairo) جاي من app_theme عن طريق GoogleFonts، ومش موجود هنا.
class AppTypography {
  AppTypography._();

  // ===== المقاسات =====
  static const double sizeDisplay = 26;
  static const double sizePageTitle = 22;
  static const double sizeTitle = 18;
  static const double sizeHeading = 16;
  static const double sizeField = 15;
  static const double sizeBody = 14;
  static const double sizeBodySmall = 13;
  static const double sizeCaption = 12.5;
  static const double sizeMicro = 11.5;
  static const double sizeError = 12;

  // ===== أنماط مستخدمة فعلاً (في app_theme والودجتس المشتركة) =====
  static const appBarTitle = TextStyle(
    fontSize: sizeTitle,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );

  static const buttonLabel = TextStyle(
    fontSize: sizeHeading,
    fontWeight: FontWeight.w800,
  );

  static const fieldLabel = TextStyle(
    fontSize: sizeBodySmall,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const fieldText = TextStyle(
    fontSize: sizeField,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static const fieldHint = TextStyle(
    fontSize: sizeBody,
    fontWeight: FontWeight.w500,
    color: AppColors.textTertiary,
  );

  static const fieldError = TextStyle(
    fontSize: sizeError,
    fontWeight: FontWeight.w600,
    color: AppColors.danger,
  );

  static const navLabel = TextStyle(
    fontSize: sizeMicro,
    fontWeight: FontWeight.w600,
    color: AppColors.textTertiary,
  );

  static const navLabelActive = TextStyle(
    fontSize: sizeMicro,
    fontWeight: FontWeight.w800,
    color: AppColors.primaryDark,
  );

  // ===== أنماط الشاشات =====
  // المقاسات دي مكتوبة هنا عشان تبقى مرجع، ولسه الشاشات بتستخدم أرقامها زي ما هي.
  static const display = TextStyle(
    fontSize: sizeDisplay,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
  );

  static const pageTitle = TextStyle(
    fontSize: sizePageTitle,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
  );

  static const sectionTitle = TextStyle(
    fontSize: sizeTitle,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
  );

  static const cardTitle = TextStyle(
    fontSize: sizeBody,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const bodyMuted = TextStyle(
    fontSize: sizeBody,
    color: AppColors.textSecondary,
  );

  static const caption = TextStyle(
    fontSize: sizeCaption,
    fontWeight: FontWeight.w700,
    color: AppColors.textSecondary,
  );
}
