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
import 'presentation/request/screens/request_flow_screen.dart';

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
            // Znovu otevření aplikace - zobrazit HomeScreen
            return const HomeScreen();
          }
        } else {
          return const RegisterScreen();
        }
      },
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final user = state is AuthAuthenticated ? state.user : null;
        
        return Scaffold(
          appBar: AppBar(
            title: const Text('Piwko App'),
            actions: [
              IconButton(
                icon: const Icon(Icons.person),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: context.read<AuthBloc>(),
                        child: BlocProvider(
                          create: (context) => Injection.userBloc
                            ..add(LoadCurrentUserRequested())
                            ..add(LoadGendersRequested()),
                          child: const ProfileScreen(),
                        ),
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () {
                  context.read<AuthBloc>().add(LogoutRequested());
                },
              ),
            ],
          ),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const RequestFlowScreen(),
                      ),
                    );
                  },
                  child: Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Theme.of(context).colorScheme.primary,
                      boxShadow: [
                        BoxShadow(
                          color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Icon(
                        Icons.add,
                        size: 80,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
