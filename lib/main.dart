import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'providers/auth_provider.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/splash_screen.dart';
import 'services/connectivity_service.dart';
import 'theme/app_theme.dart';

void main() {
  // Initialize connectivity service untuk background auto-sync
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  final _routerRefresh = _RouterRefreshNotifier();
  late final GoRouter _router;
  bool _splashCompleted = false;
  final _connectivityService = ConnectivityService.instance;

  @override
  void initState() {
    super.initState();
    
    // Start connectivity listener untuk auto-sync
    _connectivityService.startListening();
    
    // Setup callback untuk notifikasi sync success
    _connectivityService.onSyncSuccess = (syncedCount) {
      if (mounted && syncedCount > 0) {
        // Bisa ditampilkan sebagai toast/notification global jika diinginkan
        if (kDebugMode) {
          debugPrint('🎉 Background sync berhasil: $syncedCount data');
        }
      }
    };
    
    _router = GoRouter(
      initialLocation: '/splash',
      refreshListenable: _routerRefresh,
      redirect: (context, state) {
        final authState = ref.read(authProvider);
        final location = state.uri.toString();

        if (!_splashCompleted || authState.isLoading) {
          return location == '/splash' ? null : '/splash';
        }

        final isLoggedIn = authState.user != null;
        if (!isLoggedIn && location != '/login') return '/login';
        if (isLoggedIn && (location == '/login' || location == '/splash')) {
          return '/';
        }

        return null;
      },
      routes: [
        GoRoute(
          path: '/splash',
          builder: (context, state) => SplashScreen(
            onCompleted: () {
              if (!mounted || _splashCompleted) return;
              _splashCompleted = true;
              _routerRefresh.notify();
            },
          ),
        ),
        GoRoute(
          path: '/login',
          pageBuilder: (context, state) => CustomTransitionPage(
            key: state.pageKey,
            transitionDuration: const Duration(milliseconds: 350),
            child: const LoginScreen(),
            transitionsBuilder: (context, animation, _, child) =>
                FadeTransition(opacity: animation, child: child),
          ),
        ),
        GoRoute(
          path: '/',
          pageBuilder: (context, state) => CustomTransitionPage(
            key: state.pageKey,
            transitionDuration: const Duration(milliseconds: 350),
            child: const HomeScreen(),
            transitionsBuilder: (context, animation, _, child) =>
                FadeTransition(opacity: animation, child: child),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _connectivityService.stopListening();
    _router.dispose();
    _routerRefresh.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authProvider, (_, _) {
      _routerRefresh.notify();
    });

    return MaterialApp.router(
      title: 'Smart Breeding Domba',
      theme: AppTheme.theme,
      routerConfig: _router,
    );
  }
}

class _RouterRefreshNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}
