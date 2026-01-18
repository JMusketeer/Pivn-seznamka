import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../application/request/request_bloc.dart';
import '../../../application/request/request_event.dart';
import '../../../application/request/request_state.dart';
import '../../../core/di/injection.dart';
import '../../../data/models/request_models.dart';
import '../../request/screens/request_flow_screen.dart';
import '../../group/screens/group_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int? _deadlineHour;
  int? _deadlineMinute;
  Timer? _countdownTimer;
  String _countdownText = '';
  Request? _currentRequest;

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _startCountdownTimer() {
    _countdownTimer?.cancel();
    _updateCountdown();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateCountdown();
    });
  }

  void _updateCountdown() {
    if (_deadlineHour == null || _deadlineMinute == null) return;

    final now = DateTime.now();
    final deadline = DateTime(
      now.year,
      now.month,
      now.day,
      _deadlineHour!,
      _deadlineMinute!,
    );

    final difference = deadline.difference(now);

    if (difference.isNegative) {
      setState(() {
        _countdownText = 'Uzavřeno';
      });
    } else {
      final minutes = difference.inMinutes;
      final seconds = difference.inSeconds % 60;
      setState(() {
        _countdownText =
            '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
      });
    }
  }

  void _navigateBasedOnRequest(BuildContext context) {
    if (_currentRequest != null) {
      // Request exists - navigate to group screen
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => Injection.groupBloc,
            child: const GroupScreen(),
          ),
        ),
      );
    } else {
      // No request - navigate to request creation
      final bloc = context.read<RequestBloc>();
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const RequestFlowScreen()),
      ).then((_) {
        if (mounted) {
          bloc.add(LoadRequestRequested());
        }
      });
    }
  }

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
              _deadlineHour = state.deadline.hour;
              _deadlineMinute = state.deadline.minute;
            });
            _startCountdownTimer();
          } else if (state is RequestLoaded) {
            setState(() {
              _currentRequest = state.request;
            });
          } else if (state is RequestCreated) {
            setState(() {
              _currentRequest = state.request;
            });
          } else if (state is RequestUpdated) {
            setState(() {
              _currentRequest = state.request;
            });
          } else if (state is RequestDeleted) {
            setState(() {
              _currentRequest = null;
            });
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

                  // Update current request from state
                  if (state is RequestLoaded) {
                    _currentRequest = state.request;
                  }

                  if (_currentRequest != null) {
                    return _buildRequestDetails(context, _currentRequest!);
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
                const SizedBox(height: 16),
                // Central beer button
                GestureDetector(
                  onTap: () => _navigateBasedOnRequest(context),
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

    return Column(
      children: [
        // Header with title and user count
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Vytváření',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.tertiary,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    'skupiny',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.tertiary,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
              // User count badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withAlpha(200),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${request.numOfPeople ?? 0}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.tertiary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.people, size: 20, color: colorScheme.tertiary),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Request details card
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(25),
                    blurRadius: 20,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Beer count row
                  _buildDetailRowNew(
                    context,
                    leadingWidget: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${request.numOfBeers ?? 0}',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.tertiary,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Image.asset(
                          'assets/images/beer_icon.png',
                          width: 28,
                          height: 28,
                        ),
                      ],
                    ),
                    label: 'počet piv',
                  ),
                  _buildDivider(context),

                  // Location row
                  _buildDetailRowNew(
                    context,
                    leadingWidget: Icon(
                      Icons.location_city,
                      size: 32,
                      color: colorScheme.tertiary,
                    ),
                    label: 'na ${request.location?.name ?? 'Neznámá'}ě',
                  ),
                  _buildDivider(context),

                  // Language row
                  _buildDetailRowNew(
                    context,
                    leadingWidget: Text(
                      request.idPreferredLanguage == 1 ? 'CZ' : 'EN',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.tertiary,
                      ),
                    ),
                    label: request.idPreferredLanguage == 1
                        ? 'pouze česky'
                        : 'english only',
                  ),
                  _buildDivider(context),

                  // Gender row
                  _buildDetailRowNew(
                    context,
                    leadingWidget: Icon(
                      Icons.person,
                      size: 32,
                      color: colorScheme.tertiary,
                    ),
                    label: request.sameGender == true
                        ? 'pouze stejné pohlaví'
                        : 'smíšená skupina',
                  ),

                  const Spacer(),

                  // Action buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Home button
                      GestureDetector(
                        onTap: () {
                          // Navigate to edit request
                          final bloc = context.read<RequestBloc>();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  RequestFlowScreen(existingRequest: request),
                            ),
                          ).then((_) {
                            if (mounted) {
                              bloc.add(LoadRequestRequested());
                            }
                          });
                        },
                        child: Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colorScheme.secondary,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(30),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.home,
                            size: 32,
                            color: colorScheme.tertiary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 24),
                      // Delete/Exit button
                      GestureDetector(
                        onTap: () => _showDeleteConfirmation(context),
                        child: Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colorScheme.error,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(30),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.logout,
                            size: 32,
                            color: colorScheme.onError,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),

        // Countdown timer at bottom
        Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(24, 16, 24, 100),
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(25),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                'Uzavřeno za',
                style: TextStyle(
                  fontSize: 16,
                  color: colorScheme.tertiary.withAlpha(200),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _countdownText.isNotEmpty ? _countdownText : '--:--',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.tertiary,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRowNew(
    BuildContext context, {
    required Widget leadingWidget,
    required String label,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          SizedBox(width: 80, child: Center(child: leadingWidget)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 18, color: colorScheme.tertiary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(height: 1, color: colorScheme.tertiary.withAlpha(50));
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
