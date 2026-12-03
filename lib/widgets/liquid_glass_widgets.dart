// lib/widgets/liquid_glass_widgets.dart
// iOS 27 Liquid Glass components powered by liquid_glass_renderer (^1.0.0-dev.3)
// - Uses ONE LiquidGlassLayer per floating cluster (1 backdrop copy/frame for 60fps on Android).
// - Automatically falls back to FakeGlass on Web or devices without Impeller/Flutter GPU.
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart';
import 'package:showcaseview/showcaseview.dart';

/// عنصر واحد داخل شريط التنقل الزجاجي العائم
class LiquidGlassNavItem {
  final String label;
  final IconData? icon;
  final IconData? selectedIcon;
  final Widget Function(BuildContext context, bool selected, Color color)?
      customIconBuilder;

  const LiquidGlassNavItem({
    required this.label,
    this.icon,
    this.selectedIcon,
    this.customIconBuilder,
  });
}

/// شريط التنقل السفلي الزجاجي العائم (iOS 27 Liquid Glass) مدموج مع زر المساعد الذكي
/// داخل طبقة LiquidGlassLayer واحدة + LiquidGlassBlendGroup ليلتحما معاً كقطرتي ماء
/// مع استهلاك نسخة واحدة فقط من الخلفية (Backdrop) في كل فريم للحفاظ على 60fps.
class LiquidGlassBottomBarWithOrb extends StatelessWidget {
  final List<LiquidGlassNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;
  final VoidCallback onOrbPressed;
  final GlobalKey? navTourKey;
  final GlobalKey? orbTourKey;

  const LiquidGlassBottomBarWithOrb({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onItemSelected,
    required this.onOrbPressed,
    this.navTourKey,
    this.orbTourKey,
  });

  static const Color _brandPurple = Color(0xFF5E35B1);
  static const Color _brandPurpleDark = Color(0xFFB39DDB);

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final activeColor = isDark ? _brandPurpleDark : _brandPurple;
    final inactiveColor =
        isDark ? Colors.white.withValues(alpha: 0.72) : Colors.black87;

    final List<BoxShadow> glassShadows = [
      BoxShadow(
        color: Colors.black.withValues(alpha: isDark ? 0.34 : 0.14),
        offset: const Offset(0, 8),
        blurRadius: 22,
      ),
    ];

    final navBarGlass = LiquidGlass.grouped(
      shape: const LiquidRoundedSuperellipse(borderRadius: 28),
      shadows: glassShadows,
      child: Material(
        type: MaterialType.transparency,
        child: SizedBox(
          height: 62,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
            child: Row(
              children: List<Widget>.generate(items.length, (i) {
                final item = items[i];
                final isSelected = i == selectedIndex;
                final color = isSelected ? activeColor : inactiveColor;
                return Expanded(
                  child: _LiquidNavTab(
                    item: item,
                    isSelected: isSelected,
                    color: color,
                    isDark: isDark,
                    onTap: () {
                      if (!kIsWeb) HapticFeedback.selectionClick();
                      onItemSelected(i);
                    },
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );

    final orbAppearance = isDark
        ? const LiquidGlassAppearance(
            tint: Color(0x787C4DFF),
            colorModel: LiquidGlassColorModel.direct(
              saturation: 1.35,
              transmissionGamma: 0.9,
              vibrancy: 0.16,
            ),
          )
        : const LiquidGlassAppearance.ios27RegularLight(
            tint: _brandPurple,
          );

    final aiOrbGlass = LiquidGlass.grouped(
      shape: const LiquidOval(),
      appearance: orbAppearance,
      shadows: glassShadows,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () {
            if (!kIsWeb) HapticFeedback.lightImpact();
            onOrbPressed();
          },
          child: SizedBox.square(
            dimension: 58,
            child: Tooltip(
              message: 'مساعد سنهور الذكي',
              child: Center(
                child: const Icon(
                  Icons.auto_awesome,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final Widget wrappedNav = navTourKey != null
        ? Showcase(
            key: navTourKey!,
            title: 'التنقل الزجاجي السريع',
            description:
                'تنقّل بسلاسة بين الرئيسية والمفضلة والعروض والفئات وسوق سنهور والإعلانات.',
            child: navBarGlass,
          )
        : navBarGlass;

    final Widget wrappedOrb = orbTourKey != null
        ? Showcase(
            key: orbTourKey!,
            title: 'مساعد سنهور الذكي',
            description:
                'اسأله عن أي محل أو عرض أو اطلب منه يفتحلك أي شاشة تلقائياً!',
            child: aiOrbGlass,
          )
        : aiOrbGlass;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      child: LiquidGlassLayer(
        settings: LiquidGlassSettings.ios27Regular(brightness: brightness),
        defaultAppearance:
            LiquidGlassAppearance.ios27Regular(brightness: brightness),
        child: LiquidGlassBlendGroup(
          blend: 20,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: wrappedNav),
              const SizedBox(width: 8),
              wrappedOrb,
            ],
          ),
        ),
      ),
    );
  }
}

class _LiquidNavTab extends StatelessWidget {
  final LiquidGlassNavItem item;
  final bool isSelected;
  final Color color;
  final bool isDark;
  final VoidCallback onTap;

  const _LiquidNavTab({
    required this.item,
    required this.isSelected,
    required this.color,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Widget iconWidget = item.customIconBuilder != null
        ? item.customIconBuilder!(context, isSelected, color)
        : Icon(
            isSelected ? (item.selectedIcon ?? item.icon) : item.icon,
            size: 21,
            color: color,
          );

    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: isSelected
              ? (isDark
                  ? const Color(0xFF7C4DFF).withValues(alpha: 0.24)
                  : const Color(0xFF5E35B1).withValues(alpha: 0.14))
              : Colors.transparent,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              scale: isSelected ? 1.08 : 1.0,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutBack,
              child: iconWidget,
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                item.label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                  height: 1.1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// زر دائري زجاجي عائم (مناسب لأزرار الرجوع والمفضلة والإبلاغ فوق صور الغلاف)
class LiquidGlassCircleButton extends StatelessWidget {
  final Widget icon;
  final VoidCallback onPressed;
  final String? tooltip;
  final double size;

  const LiquidGlassCircleButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = 42,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final button = LiquidGlassLayer(
      settings: LiquidGlassSettings.ios27Regular(brightness: brightness),
      defaultAppearance:
          LiquidGlassAppearance.ios27Regular(brightness: brightness),
      child: LiquidGlass(
        shape: const LiquidOval(),
        shadows: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.20),
            offset: const Offset(0, 4),
            blurRadius: 12,
          ),
        ],
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () {
              if (!kIsWeb) HapticFeedback.selectionClick();
              onPressed();
            },
            child: SizedBox.square(
              dimension: size,
              child: Center(child: icon),
            ),
          ),
        ),
      ),
    );

    if (tooltip != null && tooltip!.isNotEmpty) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}

/// زر إجراء زجاجي عائم على شكل كبسولة (مثلاً: "أضف تقييم")
class LiquidGlassActionPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const LiquidGlassActionPill({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final appearance = isDark
        ? const LiquidGlassAppearance(
            tint: Color(0x787C4DFF),
            colorModel: LiquidGlassColorModel.direct(
              saturation: 1.35,
              transmissionGamma: 0.9,
              vibrancy: 0.16,
            ),
          )
        : const LiquidGlassAppearance.ios27RegularLight(
            tint: Color(0xFF5E35B1),
          );

    return LiquidGlassLayer(
      settings: LiquidGlassSettings.ios27Regular(brightness: brightness),
      defaultAppearance: appearance,
      child: LiquidGlass(
        shape: const LiquidRoundedSuperellipse(borderRadius: 26),
        shadows: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.34 : 0.18),
            offset: const Offset(0, 6),
            blurRadius: 18,
          ),
        ],
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(26),
            onTap: () {
              if (!kIsWeb) HapticFeedback.lightImpact();
              onPressed();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
