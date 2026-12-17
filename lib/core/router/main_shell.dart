import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../constants/app_colors.dart';
import '../constants/nav_layout.dart';
import '../constants/app_typography.dart';
import '../constants/app_strings.dart';

class _NavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const _NavItem(this.label, this.icon, this.activeIcon);
}

/// التابات الحالية. الترتيب هنا لازم يطابق ترتيب الـ branches في الراوتر.
const _items = <_NavItem>[
  _NavItem('الرئيسية', PhosphorIconsRegular.house, PhosphorIconsFill.house),
  _NavItem(
    'الخريطة',
    PhosphorIconsRegular.compass,
    PhosphorIconsFill.compass,
  ),
  _NavItem(
    AppStrings.profileTab,
    PhosphorIconsRegular.user,
    PhosphorIconsFill.user,
  ),
];

/// أقصى عرض للتاب (ده اللي كان ثابت قبل ما نضيف التالت).
/// الشريط بيبقى بعرض التابات بس، فالخريطة بتفضل شغالة يمينه وشماله.
const double _maxTabWidth = 104;

/// أقل عرض للتاب، عشان الاسم يفضل مقروء على الشاشات الضيقة.
const double _minTabWidth = 72;

/// المسافة اللي بنسيبها على جنب الشريط في الحساب.
const double _barSideMargin = 24;

/// الإطار اللي حوالين الشاشات الرئيسية.
/// المحتوى بيترسم ورا الشريط على الشاشة كلها (extendBody)، والشريط كبسولة عايمة
/// مفيش وراها أي خلفية. الراوتر بس هو اللي بيعرف الشاشات، والإطار ده مبيستوردش أي فيتشر.
class MainShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    // عرض التاب بيتحسب من عرض الشاشة: على الشاشات الواسعة ١٠٤ زي الأول،
    // وعلى الضيقة بيصغر بدل ما الشريط يطلع بره الشاشة.
    final available = MediaQuery.sizeOf(context).width - _barSideMargin * 2;
    final tabWidth =
        (available / _items.length).clamp(_minTabWidth, _maxTabWidth).toDouble();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        // المحتوى بيكمل تحت الشريط، والـ MediaQuery.padding.bottom جوه الشاشات
        // بيزيد بارتفاع الشريط، فالـ SafeArea والقوايم بتسيب مكانه تلقائي.
        extendBody: true,
        backgroundColor: Colors.transparent,
        body: navigationShell,
        // الـ Padding مش بياخد ضغطات، فالضغط حوالين الكبسولة بيوصل للصفحة اللي ورا.
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(bottom: kFloatingNavBottomMargin),
            child: Center(
              heightFactor: 1,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: AppColors.borderSubtle, width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 22,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < _items.length; i++)
                      SizedBox(
                        width: tabWidth,
                        height: kFloatingNavHeight - 12,
                        child: _NavButton(
                          item: _items[i],
                          selected: navigationShell.currentIndex == i,
                          onTap: () => navigationShell.goBranch(
                            i,
                            // الضغط على التاب الحالي بيرجّعك لأول صفحة فيه.
                            initialLocation: i == navigationShell.currentIndex,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primaryDark : AppColors.textTertiary;

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.16)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PhosphorIcon(
                selected ? item.activeIcon : item.icon,
                size: 24,
                color: color,
              ),
              const SizedBox(height: 3),
              Text(
                item.label,
                style: selected
                    ? AppTypography.navLabelActive
                    : AppTypography.navLabel,
              ),
            ],
          ),
        ),
      ),
    );
  }
}


