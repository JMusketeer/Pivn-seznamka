import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../application/request/request_bloc.dart';
import '../../../application/request/request_event.dart';
import '../../../application/request/request_state.dart';
import '../../../application/group/group_bloc.dart';
import '../../../application/group/group_event.dart';
import '../../../application/group/group_state.dart';
import '../../../application/pub/pub_bloc.dart';
import '../../../application/pub/pub_event.dart';
import '../../../application/pub/pub_state.dart';
import '../../../core/di/injection.dart';
import '../../../data/models/request_models.dart';
import '../../../data/models/group_models.dart';
import '../../../data/models/pub_models.dart';
import '../../request/screens/request_flow_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _deadlineTime;
  bool _isAfterDeadline = false;
  bool _isAfterPubVotingDeadline = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) {
            final bloc = Injection.requestBloc;
            bloc.add(LoadRequestRequested());
            bloc.add(LoadDeadlineRequested());
            return bloc;
          },
        ),
        BlocProvider(
          create: (context) =>
              Injection.groupBloc..add(LoadCurrentGroupRequested()),
        ),
        BlocProvider(
          create: (context) => Injection.pubBloc..add(LoadPubsRequested()),
        ),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<RequestBloc, RequestState>(
            listener: (context, state) {
              if (state is DeadlineLoaded) {
                setState(() {
                  _deadlineTime = state.deadline.time;
                  // Check if current time is after deadline
                  final now = DateTime.now();
                  final deadlineHour = state.deadline.hour;
                  final deadlineMinute = state.deadline.minute;
                  _isAfterDeadline =
                      now.hour > deadlineHour ||
                      (now.hour == deadlineHour &&
                          now.minute >= deadlineMinute);

                  // Check if current time is after pub voting deadline (17:30)
                  const pubVotingDeadlineHour = 17;
                  const pubVotingDeadlineMinute = 30;
                  _isAfterPubVotingDeadline =
                      now.hour > pubVotingDeadlineHour ||
                      (now.hour == pubVotingDeadlineHour &&
                          now.minute >= pubVotingDeadlineMinute);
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
          ),
        ],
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
              child: _isAfterDeadline
                  ? _buildGroupView(context)
                  : _buildRequestView(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRequestView(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BlocBuilder<RequestBloc, RequestState>(
      builder: (context, state) {
        if (state is RequestLoading) {
          return Center(
            child: CircularProgressIndicator(color: colorScheme.onPrimary),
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
    );
  }

  Widget _buildGroupView(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BlocBuilder<GroupBloc, GroupState>(
      builder: (context, state) {
        if (state is GroupLoading) {
          return Center(
            child: CircularProgressIndicator(color: colorScheme.onPrimary),
          );
        }

        if (state is GroupError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: colorScheme.error),
                  const SizedBox(height: 16),
                  Text(
                    'Chyba',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.tertiary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.message,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: colorScheme.tertiary),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      context.read<GroupBloc>().add(
                        LoadCurrentGroupRequested(),
                      );
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Zkusit znovu'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.primaryContainer,
                      foregroundColor: colorScheme.tertiary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (state is GroupNotFound) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    state.reason == 'NOT_REGISTERED'
                        ? Icons.event_busy
                        : Icons.group_off,
                    size: 64,
                    color: colorScheme.tertiary.withAlpha(179),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    state.reason == 'NOT_REGISTERED'
                        ? 'Nezaregistrovali jste se včas'
                        : 'Žádná skupina',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.tertiary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.message,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: colorScheme.tertiary),
                  ),
                  if (state.reason != 'NOT_REGISTERED') ...[
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () {
                        context.read<GroupBloc>().add(
                          LoadCurrentGroupRequested(),
                        );
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Obnovit'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorScheme.primaryContainer,
                        foregroundColor: colorScheme.tertiary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }

        if (state is GroupLoaded) {
          return _buildGroupContent(context, state.group);
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildGroupContent(BuildContext context, Group group) {
    final colorScheme = Theme.of(context).colorScheme;

    return RefreshIndicator(
      onRefresh: () async {
        context.read<GroupBloc>().add(LoadCurrentGroupRequested());
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Text(
              'Vaše skupina',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: colorScheme.tertiary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Lokace: ${group.location.name}',
              style: TextStyle(
                fontSize: 18,
                color: colorScheme.tertiary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 24),

            // Members section
            Container(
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
                  Row(
                    children: [
                      Icon(
                        Icons.people,
                        color: colorScheme.secondary,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Členové (${group.requests.length})',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.tertiary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ...group.requests.map(
                    (request) => _buildMemberCard(context, request.user),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            // Pub voting section
            BlocConsumer<PubBloc, PubState>(
              listener: (context, state) {
                if (state is PubAdded) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Hospoda byla úspěšně přidána'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } else if (state is PubVoted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Hlas byl úspěšně přidán'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } else if (state is PubError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              builder: (context, pubState) {
                return Container(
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.local_bar,
                                color: colorScheme.secondary,
                                size: 24,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _isAfterPubVotingDeadline
                                    ? 'Vybraná hospoda'
                                    : 'Hlasování o hospodě',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.tertiary,
                                ),
                              ),
                            ],
                          ),
                          if (!_isAfterPubVotingDeadline)
                            IconButton(
                              onPressed: () => _showAddPubDialog(context),
                              icon: Icon(
                                Icons.add_circle,
                                color: colorScheme.secondary,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (pubState is PubLoading)
                        const Center(child: CircularProgressIndicator())
                      else if (pubState is PubsLoaded) ...[
                        if (pubState.pubs.isEmpty)
                          Text(
                            'Zatím nebyly přidány žádné hospody',
                            style: TextStyle(
                              color: colorScheme.tertiary.withAlpha(179),
                            ),
                          )
                        else if (_isAfterPubVotingDeadline)
                          _buildWinningPubCard(context, pubState.pubs.first)
                        else
                          ...pubState.pubs.map(
                            (pub) => _buildVotablePubCard(
                              context,
                              pub,
                              pubState.myVote,
                            ),
                          ),
                      ],
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 100), // Space for navbar
          ],
        ),
      ),
    );
  }

  Widget _buildMemberCard(BuildContext context, GroupUser user) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface.withAlpha(128),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: colorScheme.secondary,
            child: Text(
              '${user.name[0]}${user.surname[0]}'.toUpperCase(),
              style: TextStyle(
                color: colorScheme.onSecondary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${user.name} ${user.surname}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.tertiary,
                  ),
                ),
                if (user.faculty != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    user.faculty!,
                    style: TextStyle(
                      fontSize: 14,
                      color: colorScheme.tertiary.withAlpha(179),
                    ),
                  ),
                ],
                if (user.favBeer != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.sports_bar,
                        size: 14,
                        color: colorScheme.secondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        user.favBeer!,
                        style: TextStyle(
                          fontSize: 14,
                          color: colorScheme.secondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPubCard(BuildContext context, Pub pub) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface.withAlpha(128),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            pub.name,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: colorScheme.tertiary,
            ),
          ),
          if (pub.address != null) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.location_on,
                  size: 14,
                  color: colorScheme.tertiary.withAlpha(179),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    pub.address!,
                    style: TextStyle(
                      fontSize: 14,
                      color: colorScheme.tertiary.withAlpha(179),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildWinningPubCard(BuildContext context, PubItem pub) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.secondary.withAlpha(77),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.secondary, width: 3),
      ),
      child: Column(
        children: [
          Icon(Icons.emoji_events, size: 48, color: colorScheme.secondary),
          const SizedBox(height: 12),
          Text(
            pub.name,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: colorScheme.tertiary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.thumb_up, size: 18, color: colorScheme.secondary),
              const SizedBox(width: 6),
              Text(
                '${pub.votes} hlasů',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.secondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVotablePubCard(
    BuildContext context,
    PubItem pub,
    MyVoteResponse? myVote,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasVoted = myVote?.hasVoted ?? false;
    final votedForThis = hasVoted && myVote?.vote?.idPub == pub.id;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: votedForThis
            ? colorScheme.secondary.withAlpha(51)
            : colorScheme.surface.withAlpha(128),
        borderRadius: BorderRadius.circular(12),
        border: votedForThis
            ? Border.all(color: colorScheme.secondary, width: 2)
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pub.name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.tertiary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.thumb_up,
                      size: 14,
                      color: colorScheme.secondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${pub.votes} hlasů',
                      style: TextStyle(
                        fontSize: 14,
                        color: colorScheme.tertiary.withAlpha(179),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (votedForThis)
            Icon(Icons.check_circle, color: colorScheme.secondary, size: 28)
          else if (!hasVoted)
            ElevatedButton(
              onPressed: () {
                context.read<PubBloc>().add(VotePubRequested(idPub: pub.id));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.secondary,
                foregroundColor: colorScheme.onSecondary,
              ),
              child: const Text('Hlasovat'),
            )
          else
            OutlinedButton(
              onPressed: () {
                context.read<PubBloc>().add(ChangeVoteRequested(idPub: pub.id));
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: colorScheme.secondary,
                side: BorderSide(color: colorScheme.secondary),
              ),
              child: const Text('Změnit'),
            ),
        ],
      ),
    );
  }

  void _showAddPubDialog(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Přidat hospodu'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Název hospody',
            hintText: 'Zadejte název hospody',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Zrušit'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Navigator.of(dialogContext).pop();
                context.read<PubBloc>().add(
                  AddPubRequested(name: controller.text.trim()),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.secondary,
              foregroundColor: colorScheme.onSecondary,
            ),
            child: const Text('Přidat'),
          ),
        ],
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
                        _formatBeerAmount(request.numOfBeers),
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
                        _formatPeopleCount(request.numOfPeople),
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

  String _formatBeerAmount(int? amount) {
    if (amount == null) return '?';
    switch (amount) {
      case 1:
        return '1-2';
      case 2:
        return '3-5';
      case 3:
        return '6+';
      default:
        return '$amount';
    }
  }

  String _formatPeopleCount(int? count) {
    if (count == null) return '?';
    switch (count) {
      case 1:
        return '2-3';
      case 2:
        return '4-5';
      case 3:
        return '6';
      default:
        return '$count';
    }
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
