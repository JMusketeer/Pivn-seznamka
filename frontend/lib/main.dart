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
import 'application/request/request_bloc.dart';
import 'application/request/request_event.dart';
import 'application/request/request_state.dart';
import 'data/models/request_models.dart';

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

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _deadlineTime;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final bloc = Injection.requestBloc;
        bloc.add(LoadRequestRequested());
        bloc.add(LoadDeadlineRequested());
        return bloc;
      },
      child: BlocListener<RequestBloc, RequestState>(
        listener: (context, state) {
          if (state is DeadlineLoaded) {
            setState(() {
              _deadlineTime = state.deadline.time;
            });
          } else if (state is RequestCreated || state is RequestUpdated) {
            // Reload request after create/update
            context.read<RequestBloc>().add(LoadRequestRequested());
          } else if (state is RequestDeleted) {
            // Request was deleted, reload to show empty state
            context.read<RequestBloc>().add(LoadRequestRequested());
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Request byl úspěšně smazán.'),
                backgroundColor: Colors.green,
              ),
            );
          } else if (state is RequestError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, authState) {
            final user = authState is AuthAuthenticated ? authState.user : null;
            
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
              body: BlocBuilder<RequestBloc, RequestState>(
                builder: (context, state) {
                  if (state is RequestLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  // Get request from state
                  Request? request;

                  if (state is RequestLoaded) {
                    request = state.request;
                  } else if (state is RequestCreated) {
                    request = state.request;
                  } else if (state is RequestUpdated) {
                    request = state.request;
                  }

                  // If we have a request, show details
                  if (request != null) {
                    return _buildRequestDetails(context, request, _deadlineTime);
                  }

                  // Otherwise show the circular button to create request
                  return _buildCreateRequestButton(context, _deadlineTime);
                },
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildRequestDetails(BuildContext context, Request request, String? deadlineTime) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Váš Request',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (deadlineTime != null)
            Text(
              'Deadline: $deadlineTime',
              style: TextStyle(
                fontSize: 16,
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDetailRow('Počet piv', '${request.numOfBeers}'),
                  const SizedBox(height: 12),
                  _buildDetailRow('Lokace', request.location?.name ?? 'Neznámá'),
                  const SizedBox(height: 12),
                  _buildDetailRow('Počet lidí', '${request.numOfPeople}'),
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    'Stejné pohlaví',
                    request.sameGender == true ? 'Ano' : 'Ne',
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    'Preferovaný jazyk',
                    request.idPreferredLanguage == 1 ? 'Čeština' : 'World',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RequestFlowScreen(existingRequest: request),
                      ),
                    ).then((_) {
                      // Reload request when returning from flow screen
                      context.read<RequestBloc>().add(LoadRequestRequested());
                    });
                  },
                  icon: const Icon(Icons.edit),
                  label: const Text('Upravit'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showDeleteConfirmation(context),
                  icon: const Icon(Icons.delete),
                  label: const Text('Smazat'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                    foregroundColor: Theme.of(context).colorScheme.onError,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCreateRequestButton(BuildContext context, String? deadlineTime) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (deadlineTime != null) ...[
            Text(
              'Deadline: $deadlineTime',
              style: TextStyle(
                fontSize: 18,
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 24),
          ],
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const RequestFlowScreen(),
                ),
              ).then((_) {
                // Reload request when returning from flow screen
                context.read<RequestBloc>().add(LoadRequestRequested());
              });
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
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ],
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    final requestBloc = context.read<RequestBloc>();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Smazat Request'),
        content: const Text('Opravdu chcete smazat váš request?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Zrušit'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              requestBloc.add(DeleteRequestRequested());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            child: const Text('Smazat'),
          ),
        ],
      ),
    );
  }
}
