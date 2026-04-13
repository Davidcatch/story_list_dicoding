import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/api/api_service.dart';
import 'data/db/auth_repository.dart';
import 'provider/auth_provider.dart';
import 'provider/story_provider.dart';
import 'provider/upload_provider.dart';
import 'routes/router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final apiService = ApiService();
  final authRepository = AuthRepository();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => AuthProvider(
            apiService: apiService,
            authRepository: authRepository,
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => StoryProvider(
            apiService: apiService,
            authRepository: authRepository,
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => UploadProvider(
            apiService: apiService,
            authRepository: authRepository,
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final router = MyRouter.createRouter(authProvider);

    return MaterialApp.router(
      title: 'Story App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
          ),
        ),
      ),
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
