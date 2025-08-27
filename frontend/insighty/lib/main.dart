import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'controllers/auth_controller.dart';
import 'controllers/feedback_controller.dart';
import 'controllers/profile_controller.dart';
import 'controllers/analytics_controller.dart';
import 'controllers/search_controller.dart' as app_search;
import 'services/storage_service.dart';
import 'views/auth/splash_screen.dart';
import 'views/auth/login_screen.dart';
import 'views/home/main_navigation.dart';
import 'utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase with platform-specific options
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyD2ii-AXhCuhIwjTYZQfxlZLsXEu8kwY3k",
      appId: "1:502330410824:web:de2028b08abbd38b9b557d",
      messagingSenderId: "502330410824",
      projectId: "rentelease-77e8b",
      authDomain: "rentelease-77e8b.firebaseapp.com",
      storageBucket: "rentelease-77e8b.firebasestorage.app",
    ),
  );
  
  // Initialize local storage
  await StorageService.init();
  
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(create: (_) => FeedbackController()),
        ChangeNotifierProvider(create: (_) => ProfileController()),
        ChangeNotifierProvider(create: (_) => AnalyticsController()),
        ChangeNotifierProvider(create: (_) => app_search.SearchController()),
      ],
      child: MaterialApp(
        title: 'Feedback & Review App',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: SplashScreen(),
        debugShowCheckedModeBanner: false,
        routes: {
          '/login': (context) => LoginScreen(),
          '/home': (context) => DefaultTabController(
            length: 5, // Number of tabs in MainNavigation
            child: MainNavigation(),
          ),
        },
      ),
    );
  }
}
