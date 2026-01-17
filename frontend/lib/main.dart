import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'theme/app_theme.dart';
import 'core/di/injection.dart';
import 'application/auth/auth_bloc.dart';
import 'application/auth/auth_event.dart';
import 'application/auth/auth_state.dart';
import 'application/user/user_event.dart';
import 'presentation/auth/screens/register_screen.dart';
import 'presentation/user/screens/profile_screen.dart';
import 'presentation/main_navigation_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => Injection.authBloc..add(CheckAuthStatusRequested()),
      child: MaterialApp(
        title: 'Piwko App',
        // Apply custom light theme
        theme: AppTheme.light(),
        // Apply custom dark theme
        darkTheme: AppTheme.dark(),
        // Use dark or light theme based on system setting.
        themeMode: ThemeMode.system,
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthAuthenticated) {
          // Pokud je to první přihlášení, zobrazit ProfileScreen pro kontrolu a aktualizaci údajů
          // Pokud je to znovu otevření aplikace, zobrazit HomeScreen
          if (state.isFirstLogin) {
            return BlocProvider.value(
              value: context.read<AuthBloc>(),
              child: BlocProvider(
                create: (context) => Injection.userBloc
                  ..add(LoadCurrentUserRequested())
                  ..add(LoadGendersRequested()),
                child: const ProfileScreen(isFirstLogin: true),
              ),
            );
          } else {
            // Znovu otevření aplikace - zobrazit MainNavigationScreen s HomeScreen
            return const MainNavigationScreen();
          }
        } else {
          return const RegisterScreen();
        }
      },
    );
  }
}
