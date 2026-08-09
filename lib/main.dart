import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/network/api_exception.dart';
import 'core/routing/app_router.dart';
import 'core/storage/token_storage.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/providers/auth_provider.dart';

void main() {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  runApp(const ProviderScope(child: MojmaakApp()));
}

class MojmaakApp extends ConsumerStatefulWidget {
  const MojmaakApp({super.key});

  @override
  ConsumerState<MojmaakApp> createState() => _MojmaakAppState();
}

class _MojmaakAppState extends ConsumerState<MojmaakApp> {
  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  // Keeps the native splash on screen (see main()) while a stored token, if
  // any, is verified against the backend, so a returning user lands
  // directly on their home screen instead of being bounced through Welcome.
  Future<void> _restoreSession() async {
    final hasToken = await TokenStorage().getToken() != null;
    if (hasToken) {
      try {
        final user = await ref.read(authRepositoryProvider).getCurrentUser();
        ref.read(authControllerProvider.notifier).restoreSession(user);
        ref.read(appRouterProvider).go(postLoginRoute(user));
      } on ApiException {
        await TokenStorage().deleteToken();
      }
    }
    FlutterNativeSplash.remove();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: "Mojma'ak",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
    );
  }
}
