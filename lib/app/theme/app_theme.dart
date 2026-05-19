import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppTheme {
  AppTheme._();

  static const Map<String, Color> accentColors = {
    'purple': Color(0xFF6750A4),
    'blue': Color(0xFF1565C0),
    'teal': Color(0xFF00796B),
    'rose': Color(0xFFC62856),
    'amber': Color(0xFFE65100),
    'indigo': Color(0xFF283593),
    'green': Color(0xFF2E7D32),
    'cyan': Color(0xFF00838F),
  };

  static const String _defaultAccent = 'purple';

  static final Rx<ThemeMode> _themeMode = ThemeMode.system.obs;
  static final RxString _accentColor = _defaultAccent.obs;

  static ThemeMode get currentThemeMode => _themeMode.value;
  static String get currentAccentColor => _accentColor.value;

  static Color get seedColor =>
      accentColors[_accentColor.value] ?? accentColors[_defaultAccent]!;

  static void setThemeMode(ThemeMode mode) {
    _themeMode.value = mode;
    Get.changeThemeMode(mode);
  }

  static void setAccentColor(String colorName) {
    if (!accentColors.containsKey(colorName)) return;
    _accentColor.value = colorName;
    Get.forceAppUpdate();
  }

  static ThemeData get lightTheme => _buildTheme(Brightness.light);
  static ThemeData get darkTheme => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );

    final isDark = brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: isDark ? 0 : 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isDark
                ? colorScheme.outlineVariant.withAlpha(40)
                : colorScheme.outlineVariant.withAlpha(77),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        color: isDark ? colorScheme.surfaceContainerLow : null,
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: isDark ? 0 : 3,
        backgroundColor: isDark ? colorScheme.surface : null,
        indicatorColor: colorScheme.secondaryContainer,
        surfaceTintColor: Colors.transparent,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: isDark ? colorScheme.surfaceContainerLow : null,
        indicatorColor: colorScheme.secondaryContainer,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? colorScheme.surfaceContainerHighest.withAlpha(80)
            : colorScheme.surfaceContainerHighest.withAlpha(128),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
