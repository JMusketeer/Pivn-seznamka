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
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFFBB117), // Primary yellow-orange
                  Color(0xFFF0640D), // Secondary deeper orange
                ],
              ),
            ),
            child: SafeArea(
              child: BlocBuilder<RequestBloc, RequestState>(
                builder: (context, state) {
                  if (state is RequestLoading) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white),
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

    return SizedBox.expand(
      child: Stack(
        children: [
          // Main content
          Positioned.fill(
            child: Column(
              children: [
                const SizedBox(height: 40),
                // Header text
                const Text(
                  'Klikni a pojď',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2B1D1A),
                  ),
                ),
                const Text(
                  'na',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2B1D1A),
                  ),
                ),
                const SizedBox(height: 8),
                // "Piwko!" title
                const Text(
                  'Piwko!',
                  style: TextStyle(
                    fontSize: 64,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF2B1D1A),
                    fontFamily: 'Inter',
                    letterSpacing: -2,
                  ),
                ),
                // Deadline time display
                if (_deadlineTime != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(77),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Deadline: $_deadlineTime',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2B1D1A),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                // Central beer button - ENLARGED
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
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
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
                        width: 120,
                        height: 120,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
          // Left quote - positioned lower, at left edge (matching Figma)
          Positioned(
            left: 16,
            top: screenHeight * 0.56,
            child: SizedBox(
              width: screenWidth * 0.48,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '"Któž su boží bojovníci, ti jenž piwko pijí!"',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontStyle: FontStyle.italic,
                      color: Color(0xFF2B1D1A),
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Jan Hus v bitvě u Sudoměře',
                    style: TextStyle(
                      fontSize: 11,
                      color: const Color(0xFF2B1D1A).withAlpha(178),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Right top quote - positioned next to button on right (matching Figma)
          Positioned(
            right: 16,
            top: screenHeight * 0.46,
            child: SizedBox(
              width: screenWidth * 0.40,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    '"Kdo pil zemřel, kdo nepil taky!"',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontStyle: FontStyle.italic,
                      color: Color(0xFF2B1D1A),
                      height: 1.3,
                    ),
                    textAlign: TextAlign.right,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Napoleon Bonaparte',
                    style: TextStyle(
                      fontSize: 11,
                      color: const Color(0xFF2B1D1A).withAlpha(178),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Right bottom quote - positioned lower right (matching Figma)
          Positioned(
            right: 24,
            bottom: screenHeight * 0.16,
            child: SizedBox(
              width: screenWidth * 0.48,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    '"Nejradši mám jedno orosené"',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontStyle: FontStyle.italic,
                      color: Color(0xFF2B1D1A),
                      height: 1.3,
                    ),
                    textAlign: TextAlign.right,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Franta Pepa Jednička',
                    style: TextStyle(
                      fontSize: 11,
                      color: const Color(0xFF2B1D1A).withAlpha(178),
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
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const Text(
                'Váš Request',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2B1D1A),
                ),
              ),
              const SizedBox(height: 8),
              if (_deadlineTime != null)
                Text(
                  'Deadline: $_deadlineTime',
                  style: const TextStyle(
                    fontSize: 18,
                    color: Color(0xFF2B1D1A),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              const SizedBox(height: 24),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailRow('🍺 Počet piv', '${request.numOfBeers}'),
                      const SizedBox(height: 16),
                      _buildDetailRow(
                        '📍 Lokace',
                        request.location?.name ?? 'Neznámá',
                      ),
                      const SizedBox(height: 16),
                      _buildDetailRow(
                        '👥 Počet lidí',
                        '${request.numOfPeople}',
                      ),
                      const SizedBox(height: 16),
                      _buildDetailRow(
                        '⚧ Stejné pohlaví',
                        request.sameGender == true ? 'Ano' : 'Ne',
                      ),
                      const SizedBox(height: 16),
                      _buildDetailRow(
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
                                foregroundColor: const Color(0xFF2B1D1A),
                                side: const BorderSide(
                                  color: Color(0xFF2B1D1A),
                                ),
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
                                backgroundColor: const Color(0xFFB40000),
                                foregroundColor: Colors.white,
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

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Color(0xFF2B1D1A),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFFF0640D),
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
              backgroundColor: const Color(0xFFB40000),
              foregroundColor: Colors.white,
            ),
            child: const Text('Smazat'),
          ),
        ],
      ),
    );
  }
}
