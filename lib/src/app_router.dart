import 'dart:async';
import '/src/src.dart';

class RouterNotifier extends ChangeNotifier {
  StreamSubscription<User?>? _authSub;

  RouterNotifier() {
    _authSub = FirebaseAuth.instance.authStateChanges().listen((_) {
      notifyListeners();
    });
  }

  bool get isAuthenticated => FirebaseAuth.instance.currentUser != null;

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();
final routerNotifierProvider = Provider<RouterNotifier>((ref) {
  final notifier = RouterNotifier();
  ref.onDispose(() => notifier.dispose());
  return notifier;
});

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(routerNotifierProvider);

  return GoRouter(
    initialLocation: RouterConstants.splash,
    navigatorKey: rootNavigatorKey,
    debugLogDiagnostics: true,
    refreshListenable: notifier,
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) {
          final user = FirebaseAuth.instance.currentUser;
          if (user == null) {
            return const SplashView();
          }
          return MyApp();
        },
      ),
      GoRoute(
        path: RouterConstants.splash,
        builder: (context, state) => const SplashView(),
      ),
      GoRoute(
        path: RouterConstants.auth,
        builder: (context, state) => const AuthendicationView(),
      ),
      GoRoute(
        path: RouterConstants.userEdit,
        // name: 'user-edit',
        builder: (context, state) => const EditUserView(),
      ),
      GoRoute(
        path: RouterConstants.addExpense,
        // name: 'add-expense',
        builder: (context, state) {
          return AddExpenseView();
        },
      ),
      GoRoute(
        path: RouterConstants.chatView,
        // name: 'add-expense',
        builder: (context, state) {
          final user = state.extra as UserModel;
          return ChatterScreen(receivedUser: user);
        },
      ),
    ],
    redirect: (context, state) {
      final isAuth = FirebaseAuth.instance.currentUser != null;
      final isAuthPage = state.fullPath == RouterConstants.auth;
      final isSplash = state.fullPath == RouterConstants.splash;
      if (isSplash) {
        if (isAuth) return '/';
        return RouterConstants.auth;
      }

      if (!isAuth && !isAuthPage) return RouterConstants.auth;
      if (isAuth && isAuthPage) return '/';
      return null;
    },
  );
});

//splach Screen
class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: AppShimmer(itemCount: 3),
    );
  }
}
