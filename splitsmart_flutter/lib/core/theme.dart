import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

/// SplitSmart Neo-Brutalist Editorial Design System
/// Matches the 12-page reference UI:
/// - Warm Cream background (#FAF6EE)
/// - Deep Forest Ink borders & hard shadows (#0B302E)
/// - Coral Red primary CTA (#F85A4B)
/// - Warm Gold accents (#E6C896)
class AppTheme {
  static const Color ink = Color(0xFF0B302E);
  static const Color navy = ink; // Alias for compatibility
  static const Color coral = Color(0xFFF85A4B);
  static const Color gold = Color(0xFFE6C896);
  static const Color goldDeep = Color(0xFFD5B073);
  static const Color cream = Color(0xFFFAF6EE);
  static const Color sandTint = Color(0xFFF2E8D5);
  static const Color cardBorder = ink;
  static const Color textDark = ink;
  static const Color textMuted = Color(0xFF5A6562);
  static const Color owedGreen = Color(0xFF0E7C52);
  static const Color oweRed = Color(0xFFC82333);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color bgOf(BuildContext context) =>
      isDark(context) ? const Color(0xFF0A1D1B) : cream;

  static Color cardOf(BuildContext context) =>
      isDark(context) ? const Color(0xFF132C2A) : Colors.white;

  static Color borderOf(BuildContext context) =>
      isDark(context) ? gold : ink;

  static Color textOf(BuildContext context) =>
      isDark(context) ? cream : ink;

  static Color mutedOf(BuildContext context) =>
      isDark(context) ? const Color(0xFFA9BAB6) : textMuted;

  static const List<Color> avatarTints = [
    Color(0xFFE6C896),
    Color(0xFFF2E8D5),
    Color(0xFFD0E0D4),
    Color(0xFFFFD6D1),
  ];

  static Color avatarColorFor(int seed) =>
      avatarTints[seed.abs() % avatarTints.length];

  static TextStyle displayTitle({
    double size = 32,
    Color color = ink,
  }) {
    return TextStyle(
      fontSize: size,
      fontWeight: FontWeight.w900,
      color: color,
      letterSpacing: -0.6,
      height: 1.05,
    );
  }

  static TextStyle serifTitle({
    double size = 28,
    Color color = ink,
    FontWeight weight = FontWeight.w900,
  }) =>
      displayTitle(size: size, color: color);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: ink,
      brightness: Brightness.light,
      primary: coral,
      secondary: gold,
      surface: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: cream,
      appBarTheme: const AppBarTheme(
        backgroundColor: cream,
        foregroundColor: ink,
        elevation: 0,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(2),
          borderSide: const BorderSide(color: ink, width: 1.8),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(2),
          borderSide: const BorderSide(color: ink, width: 1.8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(2),
          borderSide: const BorderSide(color: ink, width: 2.2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: coral,
          foregroundColor: ink,
          minimumSize: const Size(0, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(2),
            side: const BorderSide(color: ink, width: 2),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.4,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          backgroundColor: Colors.white,
          minimumSize: const Size(0, 52),
          side: const BorderSide(color: ink, width: 1.8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(2),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }

  static ThemeData dark() {
    const darkBg = Color(0xFF0A1D1B);
    const darkSurface = Color(0xFF132C2A);
    final scheme = ColorScheme.fromSeed(
      seedColor: gold,
      brightness: Brightness.dark,
      primary: coral,
      secondary: gold,
      surface: darkSurface,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: darkBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBg,
        foregroundColor: cream,
        elevation: 0,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(2),
          borderSide: const BorderSide(color: gold, width: 1.8),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(2),
          borderSide: const BorderSide(color: gold, width: 1.8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(2),
          borderSide: const BorderSide(color: coral, width: 2.2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
    );
  }
}

/// Hard-bordered Neo-Brutalist card with solid offset ink shadow.
class BrutalCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final double shadowOffset;

  const BrutalCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.onTap,
    this.color,
    this.shadowOffset = 3,
  });

  @override
  Widget build(BuildContext context) {
    final border = AppTheme.borderOf(context);
    final fill = color ?? AppTheme.cardOf(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      decoration: BoxDecoration(
        color: fill,
        border: Border.all(color: border, width: 1.8),
        boxShadow: [
          BoxShadow(
            color: border,
            offset: Offset(shadowOffset, shadowOffset),
            blurRadius: 0,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Compatibility alias
typedef SoftCard = BrutalCard;

/// Dual-tone action button matching the PDF:
/// Bold uppercase label on coral/white body + dark ink square on the right
/// containing `→`, `+`, or `✓`.
class BrutalActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final bool loading;

  const BrutalActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.backgroundColor = AppTheme.coral,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: AppTheme.ink, width: 2),
        boxShadow: const [
          BoxShadow(
            color: AppTheme.ink,
            offset: Offset(3, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: loading ? null : onPressed,
          child: Row(
            children: [
              Expanded(
                child: Center(
                  child: loading
                      ? Lottie.asset(
                          'assets/animations/loading.json',
                          width: 34,
                          height: 34,
                          fit: BoxFit.contain,
                        )
                      : Text(
                          label.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.6,
                            color: AppTheme.ink,
                          ),
                        ),
                ),
              ),
              Container(
                width: 54,
                height: double.infinity,
                color: AppTheme.ink,
                alignment: Alignment.center,
                child: Icon(icon, color: Colors.white, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Square bordered `←` back button matching pages 6, 8, 9, 10, 11, 12.
class HeaderBackButton extends StatelessWidget {
  const HeaderBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: GestureDetector(
        onTap: () => Navigator.of(context).maybePop(),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: AppTheme.ink, width: 1.8),
          ),
          alignment: Alignment.center,
          child: const Icon(
            Icons.arrow_back_rounded,
            size: 20,
            color: AppTheme.ink,
          ),
        ),
      ),
    );
  }
}

/// Two diagonal pixel squares shown at the top-right of every page header.
class HeaderSquares extends StatelessWidget {
  final Color secondColor;
  const HeaderSquares({super.key, this.secondColor = AppTheme.gold});

  @override
  Widget build(BuildContext context) {
    final primary = AppTheme.borderOf(context);
    return SizedBox(
      width: 32,
      height: 32,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            child: Container(width: 16, height: 16, color: primary),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(width: 16, height: 16, color: secondColor),
          ),
        ],
      ),
    );
  }
}

/// Square bordered initial badge matching pages 4, 5, 7, 8, 12.
class MemberAvatar extends StatelessWidget {
  final String name;
  final int colorSeed;
  final double radius;
  final bool roundedSquare;

  const MemberAvatar({
    super.key,
    required this.name,
    required this.colorSeed,
    this.radius = 20,
    this.roundedSquare = true,
  });

  @override
  Widget build(BuildContext context) {
    final letter = name.isNotEmpty ? name[0].toUpperCase() : '?';
    final size = radius * 2;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppTheme.gold,
        border: Border.all(color: AppTheme.ink, width: 1.6),
      ),
      child: Text(
        letter,
        style: TextStyle(
          fontSize: radius * 0.82,
          fontWeight: FontWeight.w900,
          color: AppTheme.ink,
        ),
      ),
    );
  }
}

/// Global Lottie loading indicator used across all SplitSmart screens.
class AppLottieLoader extends StatelessWidget {
  final double size;
  final String? label;

  const AppLottieLoader({super.key, this.size = 90, this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Lottie.asset(
          'assets/animations/loading.json',
          width: size,
          height: size,
          fit: BoxFit.contain,
        ),
        if (label != null) ...[
          const SizedBox(height: 8),
          Text(
            label!,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
              color: AppTheme.ink,
            ),
          ),
        ],
      ],
    );
  }
}

/// Shared bottom navigation bar matching PDF Pages 4, 5, 6, 7.
class AppBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const labels = ['GROUPS', 'CHATS', 'ACTIVITY', 'SCAN', 'PROFILE'];
    final dark = AppTheme.isDark(context);
    final bg = AppTheme.cardOf(context);
    final border = AppTheme.borderOf(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      height: 56,
      decoration: BoxDecoration(
        color: bg,
        border: Border(top: BorderSide(color: border, width: 2)),
      ),
      child: Row(
        children: List.generate(labels.length, (i) {
          final active = i == currentIndex;
          return Expanded(
            child: GestureDetector(
              onTap: () => onTap(i),
              child: Container(
                height: double.infinity,
                color: active ? AppTheme.gold : bg,
                alignment: Alignment.center,
                child: Text(
                  labels[i],
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.3,
                    color: active
                        ? AppTheme.ink
                        : (dark ? AppTheme.cream : AppTheme.ink),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Animated Neo-Brutalist Dark / Light Mode toggle switch with rotating Sun & Moon.
class AnimatedThemeToggle extends StatelessWidget {
  final bool isDark;
  final ValueChanged<bool> onChanged;

  const AnimatedThemeToggle({
    super.key,
    required this.isDark,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!isDark),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        width: 80,
        height: 40,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.ink : AppTheme.gold,
          border: Border.all(
            color: isDark ? AppTheme.gold : AppTheme.ink,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark ? AppTheme.gold : AppTheme.ink,
              offset: const Offset(2, 2),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            AnimatedAlign(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutBack,
              alignment: isDark ? Alignment.centerRight : Alignment.centerLeft,
              child: AnimatedRotation(
                turns: isDark ? 0.5 : 0.0,
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOutBack,
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.coral : Colors.white,
                    border: Border.all(color: AppTheme.ink, width: 1.6),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    isDark ? Icons.nightlight_round : Icons.wb_sunny_rounded,
                    size: 17,
                    color: AppTheme.ink,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Warm Gold top banner used on Auth screens (pages 2 & 3).
class CurvedGoldHeader extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const CurvedGoldHeader({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 20),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppTheme.gold,
        border: Border(bottom: BorderSide(color: AppTheme.ink, width: 2)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
