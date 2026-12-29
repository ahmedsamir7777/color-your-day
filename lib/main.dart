import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'home_screen.dart';
import 'models.dart';
import 'strings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  await state.load();
  runApp(ColorYourDayApp(state: state));
}

class ColorYourDayApp extends StatelessWidget {
  const ColorYourDayApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final s = S(state.lang);
        final brightness = state.dark ? Brightness.dark : Brightness.light;
        final scheme = ColorScheme.fromSeed(
          seedColor: state.accent,
          brightness: brightness,
        ).copyWith(primary: state.accent);
        return MaterialApp(
          title: s.appName,
          debugShowCheckedModeBanner: false,
          locale: Locale(state.lang),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: ThemeData(
            useMaterial3: true,
            fontFamilyFallback: const ['Noto Naskh Arabic', 'sans-serif'],
            colorScheme: scheme,
            brightness: brightness,
            scaffoldBackgroundColor:
                state.dark ? const Color(0xFF12161D) : Colors.white,
          ),
          home: Directionality(
            textDirection:
                state.lang == 'en' ? TextDirection.ltr : TextDirection.rtl,
            child: HomeScreen(state: state),
          ),
        );
      },
    );
  }
}
