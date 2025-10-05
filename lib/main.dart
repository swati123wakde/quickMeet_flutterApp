import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/user_model.dart';
import 'providers/auth_provider.dart';
import 'providers/user_provider.dart';
import 'constants/theme.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/user_list_screen.dart';
import 'screens/video_call_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
      ],
      child: MaterialApp(
        title: 'QuickMeet',
        theme: AppTheme.darkTheme,
        initialRoute: '/',
        routes: {
          '/': (context) => AppLoader(),
          '/login': (context) => LoginScreen(),
          '/users': (context) => UserListScreen(),
          '/video-call': (context) {
            final user = ModalRoute.of(context)!.settings.arguments as User;
            return VideoCallScreen(user: user);
          },
        },
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class AppLoader extends StatefulWidget {
  @override
  _AppLoaderState createState() => _AppLoaderState();
}

class _AppLoaderState extends State<AppLoader> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // Add a minimum delay of 3 seconds for splash screen
    await Future.delayed(Duration(seconds: 5));

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.autoLogin();

    if (mounted) {
      if (authProvider.isLoggedIn) {
        Navigator.pushReplacementNamed(context, '/users');
      } else {
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SplashScreen();
  }
}