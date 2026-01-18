import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../application/request/request_bloc.dart';
import '../../../application/request/request_event.dart';
import '../../../application/request/request_state.dart';
import '../../../core/di/injection.dart';
import '../../../data/models/request_models.dart';
import '../../request/screens/request_flow_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _deadlineTime;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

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
            context.read<RequestBloc>().add(LoadRequestRequested());
          } else if (state is RequestDeleted) {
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
        child: Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [colorScheme.primary, colorScheme.secondary],
              ),
            ),
            child: SafeArea(
              child: BlocBuilder<RequestBloc, RequestState>(
                builder: (context, state) {
                  if (state is RequestLoading) {
                    return Center(
                      child: CircularProgressIndicator(
                        color: colorScheme.onPrimary,
                      ),
                    );
                  }

                  Request? request;
                  if (state is RequestLoaded) {
                    request = state.request;
                  } else if (state is RequestCreated) {
                    request = state.request;
                  } else if (state is RequestUpdated) {
                    request = state.request;
                  }

                  if (request != null) {
                    return _buildRequestDetails(context, request);
                  }

                  return _buildHomeContent(context);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHomeContent(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox.expand(
      child: Stack(
        children: [
          // Main content
          Positioned.fill(
            child: Column(
              children: [
                const SizedBox(height: 40),
                // Header text
                Text(
                  'Klikni a pojď',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.tertiary,
                  ),
                ),
                Text(
                  'na',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.tertiary,
                  ),
                ),
                const SizedBox(height: 8),
                // "Piwko!" title
                Text(
                  'Piwko!',
                  style: TextStyle(
                    fontSize: 64,
                    fontWeight: FontWeight.w900,
                    color: colorScheme.tertiary,
                    fontFamily: 'Inter',
                    letterSpacing: -2,
                  ),
                ),
                // Deadline time display - subtle version
                if (_deadlineTime != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Deadline: $_deadlineTime',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: colorScheme.tertiary.withAlpha(153),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                // Central beer button - EVEN LARGER
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const RequestFlowScreen(),
                      ),
                    ).then((_) {
                      if (mounted) {
                        context.read<RequestBloc>().add(LoadRequestRequested());
                      }
                    });
                  },
                  child: Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colorScheme.primaryContainer,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(38),
                          blurRadius: 30,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Image.asset(
                        'assets/images/beer_icon.png',
                        width: 140,
                        height: 140,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
          // Left quote - bottom left, below the button
          Positioned(
            left: 16,
            top: screenHeight * 0.60,
            child: SizedBox(
              width: screenWidth * 0.45,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '"Któž su boží bojovníci, ti jenž piwko pijí!"',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontStyle: FontStyle.italic,
                      color: colorScheme.tertiary,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Jan Hus v bitvě u Sudoměře',
                    style: TextStyle(
                      fontSize: 11,
                      color: colorScheme.tertiary.withAlpha(178),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Right quote - below button on right side
          Positioned(
            right: 16,
            top: screenHeight * 0.52,
            child: SizedBox(
              width: screenWidth * 0.38,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '"Kdo pil zemřel, kdo nepil taky!"',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontStyle: FontStyle.italic,
                      color: colorScheme.tertiary,
                      height: 1.3,
                    ),
                    textAlign: TextAlign.right,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Napoleon Bonaparte',
                    style: TextStyle(
                      fontSize: 11,
                      color: colorScheme.tertiary.withAlpha(178),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Bottom right quote - just above navbar
          Positioned(
            right: 24,
            bottom: screenHeight * 0.10,
            child: SizedBox(
              width: screenWidth * 0.50,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '"Nejradši mám jedno orosené"',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontStyle: FontStyle.italic,
                      color: colorScheme.tertiary,
                      height: 1.3,
                    ),
                    textAlign: TextAlign.right,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Franta Pepa Jednička',
                    style: TextStyle(
                      fontSize: 11,
                      color: colorScheme.tertiary.withAlpha(178),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestDetails(BuildContext context, Request request) {
    final colorScheme = Theme.of(context).colorScheme;

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Text(
                'Váš Request',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.tertiary,
                ),
              ),
              const SizedBox(height: 8),
              if (_deadlineTime != null)
                Text(
                  'Deadline: $_deadlineTime',
                  style: TextStyle(
                    fontSize: 18,
                    color: colorScheme.tertiary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              const SizedBox(height: 24),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withAlpha(230),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(25),
                        blurRadius: 20,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailRow(
                        context,
                        '🍺 Počet piv',
                        '${request.numOfBeers}',
                      ),
                      const SizedBox(height: 16),
                      _buildDetailRow(
                        context,
                        '📍 Lokace',
                        request.location?.name ?? 'Neznámá',
                      ),
                      const SizedBox(height: 16),
                      _buildDetailRow(
                        context,
                        '👥 Počet lidí',
                        '${request.numOfPeople}',
                      ),
                      const SizedBox(height: 16),
                      _buildDetailRow(
                        context,
                        '⚧ Stejné pohlaví',
                        request.sameGender == true ? 'Ano' : 'Ne',
                      ),
                      const SizedBox(height: 16),
                      _buildDetailRow(
                        context,
                        '🗣️ Preferovaný jazyk',
                        request.idPreferredLanguage == 1 ? 'Čeština' : 'World',
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => RequestFlowScreen(
                                      existingRequest: request,
                                    ),
                                  ),
                                ).then((_) {
                                  context.read<RequestBloc>().add(
                                    LoadRequestRequested(),
                                  );
                                });
                              },
                              icon: const Icon(Icons.edit),
                              label: const Text('Upravit'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: colorScheme.tertiary,
                                side: BorderSide(color: colorScheme.tertiary),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _showDeleteConfirmation(context),
                              icon: const Icon(Icons.delete),
                              label: const Text('Smazat'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: colorScheme.error,
                                foregroundColor: colorScheme.onError,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 100), // Space for navbar
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: colorScheme.tertiary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: colorScheme.secondary,
          ),
        ),
      ],
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    final requestBloc = context.read<RequestBloc>();
    final colorScheme = Theme.of(context).colorScheme;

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
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
            ),
            child: const Text('Smazat'),
          ),
        ],
      ),
    );
  }
}
