import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

/// Spacing steps on a grid of 8, with 4 and 12 inside small parts.
class Gap {
  Gap._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  static const page = EdgeInsets.fromLTRB(lg, lg, lg, xxl);
  static const card = EdgeInsets.all(lg);
}

class Corner {
  Corner._();
  static const double chip = 20;
  static const double message = 12;
  static const double control = 14;
  static const double card = 20;
  static const double sheet = 24;
}

class Sizes {
  Sizes._();

  /// The smallest touch target.
  static const double touch = 48;
  static const double button = 52;
  static const double icon = 24;
  static const double iconSmall = 18;
  static const double iconLarge = 40;
}

class Motion {
  Motion._();
  static const quick = Duration(milliseconds: 200);
  static const page = Duration(milliseconds: 240);
}

/// What a color says, not which color it is.
enum Tone { neutral, info, success, warning, danger, lecture, section, lab }

/// The original palette of the app, from the logos of the university and the
/// faculty. The native splash uses [primaryBlue] too (values/colors.xml and
/// AppBackground on iOS).
class AppColors {
  AppColors._();

  static const primaryBlue = Color(0xFF1B4F9C);
  static const deepBlue = Color(0xFF0E3A73);
  static const lightBlue = Color(0xFF4A7FC1);
  static const accentRed = Color(0xFFB2222B);
  static const mint = Color(0xFFA9C9C4);

  /// Headers and the splash, from top to bottom.
  static const header = [deepBlue, primaryBlue];
  static const darkHeader = [Color(0xFF0A2447), Color(0xFF133A72)];

  /// The middle of [header]. Android 12 can show only one color on its splash.
  static const splash = Color(0xFF154588);

  static const success = Color(0xFF2E7D5B);
  static const warning = Color(0xFFC98A1E);
  static const error = Color(0xFFB3261E);

  static const lightBackground = Color(0xFFF6F8FC);
  static const lightSurface = Color(0xFFFFFFFF);

  static const darkBackground = Color(0xFF0B1220);
  static const darkSurface = Color(0xFF141B2D);
  static const darkSurfaceElevated = Color(0xFF1B2338);
}

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({required this.tones, required this.muted, required this.strength});

  final Map<Tone, Color> tones;

  /// Secondary text. Readable on cards and on the page background.
  final Color muted;

  /// How strong the soft background of a tone is.
  final double strength;

  /// The original colors. Green and orange are a little darker here than in
  /// [AppColors], because small text needs more contrast than an icon.
  static const light = AppPalette(
    muted: Color(0xFF6B6B6B),
    strength: 0.10,
    tones: {
      Tone.neutral: Color(0xFF616161),
      Tone.info: AppColors.primaryBlue,
      Tone.success: Color(0xFF2A7353),
      Tone.warning: Color(0xFF8A5A0B),
      Tone.danger: AppColors.error,
      Tone.lecture: AppColors.primaryBlue,
      Tone.section: Color(0xFF8A5A0B),
      Tone.lab: Color(0xFF2A7353),
    },
  );

  static const dark = AppPalette(
    muted: Color(0xFFBDBDBD),
    strength: 0.18,
    tones: {
      Tone.neutral: Color(0xFFBDBDBD),
      Tone.info: Color(0xFF9CC2F5),
      Tone.success: Color(0xFF82D8A8),
      Tone.warning: Color(0xFFFFC978),
      Tone.danger: Color(0xFFFFB3AC),
      Tone.lecture: Color(0xFF9CC2F5),
      Tone.section: Color(0xFFFFC978),
      Tone.lab: Color(0xFF82D8A8),
    },
  );

  Color of(Tone tone) => tones[tone]!;

  Color soft(Tone tone) => of(tone).withValues(alpha: strength);

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(AppPalette? other, double t) => t < 0.5 ? this : other ?? this;
}

extension ThemeRead on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}

class AppTheme {
  AppTheme._();

  static final light = _build(
    ColorScheme.fromSeed(
      seedColor: AppColors.primaryBlue,
      primary: AppColors.primaryBlue,
      secondary: AppColors.lightBlue,
      error: AppColors.error,
      surface: AppColors.lightSurface,
    ),
    background: AppColors.lightBackground,
    card: AppColors.lightSurface,
    title: AppColors.deepBlue,
    fieldBorder: Colors.grey.shade300,
    divider: Colors.grey.shade200,
    palette: AppPalette.light,
  );

  static final dark = _build(
    ColorScheme.fromSeed(
      seedColor: AppColors.lightBlue,
      brightness: Brightness.dark,
      primary: AppColors.lightBlue,
      onPrimary: Colors.white,
      secondary: AppColors.lightBlue,
      error: const Color(0xFFCF6679),
      onError: Colors.black,
      surface: AppColors.darkSurface,
    ),
    background: AppColors.darkBackground,
    card: AppColors.darkSurfaceElevated,
    title: Colors.white,
    fieldBorder: Colors.grey.shade800,
    divider: Colors.grey.shade800,
    palette: AppPalette.dark,
  );

  static const _regular = FontWeight.w400;
  static const _semi = FontWeight.w600;
  static const _bold = FontWeight.w700;

  /// Inter has no Arabic letters, so Arabic comes from Cairo in the same size.
  static const _font = 'Inter';
  static const _arabicFont = ['Cairo'];

  static TextStyle _style(double size, FontWeight weight, double height) => TextStyle(
    fontFamily: _font,
    fontFamilyFallback: _arabicFont,
    fontSize: size,
    fontWeight: weight,
    height: height,
    // Extra space breaks the joined letters of Arabic.
    letterSpacing: 0,
  );

  static ThemeData _build(
    ColorScheme colors, {
    required Color background,
    required Color card,
    required Color title,
    required Color fieldBorder,
    required Color divider,
    required AppPalette palette,
  }) {
    final text = TextTheme(
      displaySmall: _style(36, _bold, 1.25), // One big number, such as a seat or a GPA.
      headlineMedium: _style(28, _bold, 1.3),
      headlineSmall: _style(24, _bold, 1.35),
      titleLarge: _style(20, _bold, 1.35),
      titleMedium: _style(16, _bold, 1.5),
      titleSmall: _style(14, _bold, 1.45),
      bodyLarge: _style(16, _regular, 1.5),
      bodyMedium: _style(14, _regular, 1.45),
      bodySmall: _style(12, _regular, 1.4),
      labelLarge: _style(16, _semi, 1.4),
      labelMedium: _style(12, _semi, 1.4),
      labelSmall: _style(11, _semi, 1.45),
    ).apply(bodyColor: colors.onSurface, displayColor: colors.onSurface);

    // Blue text. The original light blue is too weak for it on dark cards.
    final link = palette.of(Tone.info);

    final control = RoundedRectangleBorder(borderRadius: BorderRadius.circular(Corner.control));
    const buttonSize = Size(Sizes.touch, Sizes.button);
    const buttonPadding = EdgeInsets.symmetric(horizontal: Gap.lg, vertical: Gap.sm);
    OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(Corner.control),
      borderSide: BorderSide(color: color, width: width),
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: _font,
      fontFamilyFallback: _arabicFont,
      brightness: colors.brightness,
      colorScheme: colors,
      scaffoldBackgroundColor: background,
      textTheme: text,
      extensions: [palette],
      materialTapTargetSize: MaterialTapTargetSize.padded,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: _SoftTransition(),
          // Keeps the swipe back of iOS.
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: title,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(color: title, fontWeight: _bold),
      ),
      cardTheme: CardThemeData(
        // One soft blue shadow for every card. On a dark page it is not visible,
        // and the lighter card is enough.
        elevation: 3,
        shadowColor: colors.brightness == Brightness.light
            ? AppColors.deepBlue.withValues(alpha: 0.22)
            : Colors.transparent,
        margin: EdgeInsets.zero,
        color: card,
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Corner.card)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: control,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: control,
          foregroundColor: link,
          side: BorderSide(color: colors.primary),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(Sizes.touch, Sizes.touch),
          foregroundColor: link,
          shape: control,
          textStyle: text.labelLarge?.copyWith(fontSize: 14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        contentPadding: const EdgeInsets.all(Gap.lg),
        labelStyle: text.bodyLarge?.copyWith(color: palette.muted),
        errorMaxLines: 3,
        helperMaxLines: 3,
        border: border(fieldBorder),
        enabledBorder: border(fieldBorder),
        focusedBorder: border(colors.primary, 2),
        errorBorder: border(colors.error),
        focusedErrorBorder: border(colors.error, 2),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: card,
        selectedColor: colors.primary,
        side: BorderSide(color: fieldBorder),
        shape: const StadiumBorder(),
        labelStyle: text.titleSmall?.copyWith(
          color: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected) ? colors.onPrimary : colors.onSurface,
          ),
        ),
      ),
      dividerTheme: DividerThemeData(color: divider, space: 1, thickness: 1),
      listTileTheme: ListTileThemeData(
        minTileHeight: 64,
        iconColor: colors.primary,
        titleTextStyle: text.titleSmall,
        subtitleTextStyle: text.bodySmall?.copyWith(color: palette.muted),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        indicatorColor: colors.primary.withValues(alpha: 0.12),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.labelSmall!.copyWith(
            color: states.contains(WidgetState.selected) ? link : palette.muted,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? link : palette.muted,
          ),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelStyle: text.titleSmall,
        unselectedLabelStyle: text.titleSmall,
        labelColor: link,
        unselectedLabelColor: palette.muted,
        dividerColor: divider,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Corner.message)),
        contentTextStyle: text.bodyMedium?.copyWith(color: colors.onInverseSurface),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyLarge,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Corner.sheet)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(Corner.sheet)),
        ),
      ),
    );
  }
}

/// A short fade with a small move from the side where the text ends.
class _SoftTransition extends PageTransitionsBuilder {
  const _SoftTransition();

  @override
  Duration get transitionDuration => Motion.page;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final eased = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: eased,
      child: SlideTransition(
        position: Tween(begin: const Offset(0.06, 0), end: Offset.zero).animate(eased),
        textDirection: Directionality.of(context),
        child: child,
      ),
    );
  }
}
