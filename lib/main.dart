import 'package:aullet/viewmodels/auth_viewmodel.dart';
import 'package:aullet/viewmodels/category_viewmodel.dart';
import 'package:aullet/viewmodels/expense_viewmodel.dart';
import 'package:aullet/viewmodels/profile_viewmodel.dart';
import 'package:aullet/viewmodels/statistics_viewmodel.dart';
import 'package:aullet/views/auth/login_view.dart';
import 'package:aullet/views/auth/signup_view.dart';
import 'package:aullet/views/home_view.dart';
import 'package:aullet/views/profile/profile_page.dart';
import 'package:aullet/views/statistics/statistics_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  //* caricamento del file .env (registrato come asset in pubspec.yaml)
  await dotenv.load(fileName: 'assets/.env');

  //* variabili per url del db e chiave
  final supabaseUrl = dotenv.env['SUPABASE_URL'];
  final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'];

  //* Se una chiave non è definita, lancia un'eccezione descrittiva
  if (supabaseUrl == null ||
      supabaseAnonKey == null ||
      supabaseUrl.contains('tuo-progetto')) {
    throw Exception(
      'errore nel file assets/.env : manca SUPABASE_URL o SUPABASE_ANON_KEY!',
    );
  }

  // publishableKey accetta sia la nuova "publishable key" (sb_publishable_...)
  // sia la vecchia "anon key" (eyJ...), in sostituzione del deprecato anonKey
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseAnonKey);

  //* formati data/valuta in italiano (intl)
  await initializeDateFormatting('it_IT');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => ProfileViewModel()),
        ChangeNotifierProvider(create: (_) => CategoryViewModel()),
        ChangeNotifierProvider(create: (_) => ExpenseViewModel()),
        ChangeNotifierProvider(create: (_) => StatisticsViewModel()),
      ],
      child: Consumer<AuthViewModel>(
        builder: (context, authVM, _) {
          return MaterialApp(
            title: 'Aullet',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              colorSchemeSeed: Colors.deepPurple,
            ),
            locale: const Locale('it', 'IT'),
            supportedLocales: const [Locale('it', 'IT'), Locale('en')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: authVM.isLoggedIn ? const HomeView() : const LoginPage(),
            //! gestione delle rotte
            routes: {
              '/login': (_) => const LoginPage(),
              '/signup': (_) => const SignUpPage(),
              '/home': (_) => const HomeView(),
              '/profile': (_) => const ProfilePage(),
              '/statistics': (_) => const StatisticsPage(),
            },
          );
        },
      ),
    );
  }
}
