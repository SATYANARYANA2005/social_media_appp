import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:device_preview/device_preview.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'app_constant.dart';
import 'auth_service.dart';
import 'post_service.dart';
import 'splash_screen.dart';
import 'theme_provider.dart';

void main() {
  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthService()),
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => PostService()),
        ],
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    // Light Theme
    final lightTheme = ThemeData(
      brightness: Brightness.light,
      primaryColor: AppConstant.PRIMARY_COLOR,
      scaffoldBackgroundColor: AppConstant.BACKGROUND_COLOR,
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppConstant.PRIMARY_COLOR,
        brightness: Brightness.light,
        primary: AppConstant.PRIMARY_COLOR,
        secondary: AppConstant.SECONDARY_COLOR,
        background: AppConstant.BACKGROUND_COLOR,
        surface: AppConstant.SURFACE_COLOR,
        error: AppConstant.ERROR_COLOR,
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.light().textTheme).copyWith(
        displayLarge: GoogleFonts.poppins(fontSize: AppConstant.FONT_DISPLAY, fontWeight: FontWeight.w800, color: AppConstant.TEXT_PRIMARY),
        headlineLarge: GoogleFonts.poppins(fontSize: AppConstant.FONT_HEADLINE, fontWeight: FontWeight.bold, color: AppConstant.TEXT_PRIMARY),
        titleLarge: GoogleFonts.inter(fontSize: AppConstant.FONT_TITLE, fontWeight: FontWeight.w600, color: AppConstant.TEXT_PRIMARY),
        titleMedium: GoogleFonts.inter(fontSize: AppConstant.FONT_SUBTITLE, fontWeight: FontWeight.w500),
        bodyLarge: GoogleFonts.inter(fontSize: AppConstant.FONT_BODY, height: 1.5),
        bodyMedium: GoogleFonts.inter(fontSize: AppConstant.FONT_BODY),
        bodySmall: GoogleFonts.inter(fontSize: AppConstant.FONT_CAPTION),
      ),
      cardTheme: CardThemeData(
        elevation: AppConstant.ELEVATION,
        color: AppConstant.SURFACE_COLOR,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_LARGE),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS)),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: AppConstant.FONT_SUBTITLE),
        ),
      ),
    );

    // Dark Theme
    final darkTheme = ThemeData(
      brightness: Brightness.dark,
      primaryColor: AppConstant.PRIMARY_COLOR,
      scaffoldBackgroundColor: const Color(0xFF121212),
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppConstant.PRIMARY_COLOR,
        brightness: Brightness.dark,
        primary: AppConstant.PRIMARY_COLOR,
        secondary: AppConstant.SECONDARY_COLOR,
        background: const Color(0xFF121212),
        surface: const Color(0xFF1E1E1E),
        error: AppConstant.ERROR_COLOR,
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
        displayLarge: GoogleFonts.poppins(fontSize: AppConstant.FONT_DISPLAY, fontWeight: FontWeight.w800),
        headlineLarge: GoogleFonts.poppins(fontSize: AppConstant.FONT_HEADLINE, fontWeight: FontWeight.bold),
        titleLarge: GoogleFonts.inter(fontSize: AppConstant.FONT_TITLE, fontWeight: FontWeight.w600),
        titleMedium: GoogleFonts.inter(fontSize: AppConstant.FONT_SUBTITLE, fontWeight: FontWeight.w500),
        bodyLarge: GoogleFonts.inter(fontSize: AppConstant.FONT_BODY, height: 1.5),
        bodyMedium: GoogleFonts.inter(fontSize: AppConstant.FONT_BODY),
        bodySmall: GoogleFonts.inter(fontSize: AppConstant.FONT_CAPTION),
      ),
      cardTheme: CardThemeData(
        elevation: AppConstant.ELEVATION,
        color: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_LARGE),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS)),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: AppConstant.FONT_SUBTITLE),
        ),
      ),
    );
    
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      useInheritedMediaQuery: true,
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      title: AppConstant.APP_NAME,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: const SplashScreen(),
    );
  }
}