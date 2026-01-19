import 'package:flutter/material.dart';
import '../../../data/models/group_models.dart';
import '../../../data/models/report_models.dart';
import '../../../core/di/injection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../application/report/report_bloc.dart';
import '../../../application/report/report_event.dart';
import '../../../application/report/report_state.dart';

class GroupDetailScreen extends StatelessWidget {
  final GroupHistoryItem groupItem;

  const GroupDetailScreen({super.key, required this.groupItem});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colorScheme.primary,           // Start color
            colorScheme.secondary,  // End color (change this to fit your design)
          ],
        ),
      ),
      child: BlocProvider(
        create: (context) => Injection.reportBloc..add(LoadReportReasonsRequested()),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Text(groupItem.name),
            centerTitle: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
          body: _GroupDetailBody(groupItem: groupItem),
        ),
      ),
    );
  }
}

class _GroupDetailBody extends StatefulWidget {
  final GroupHistoryItem groupItem;

  const _GroupDetailBody({required this.groupItem});

  @override
  State<_GroupDetailBody> createState() => _GroupDetailBodyState();
}

class _GroupDetailBodyState extends State<_GroupDetailBody> {
  Group? _groupDetail;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadGroupDetail();
  }

  Future<void> _loadGroupDetail() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      // Fetch group detail from repository
      final groupDetail = await Injection.groupRepository.getGroupDetail(widget.groupItem.id);

      setState(() {
        _groupDetail = groupDetail;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load group details: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (_isLoading) {
      return Center(
        child: CircularProgressIndicator(color: colorScheme.primary),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: colorScheme.error),
              const SizedBox(height: 16),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadGroupDetail,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_groupDetail == null) {
      return const Center(child: Text('No group details available'));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Group info card
        _buildGroupInfoCard(colorScheme),
        const SizedBox(height: 16),
        // Members list
        Text(
          'Members',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ..._groupDetail!.requests.map((request) => _MemberCard(
          member: request,
          groupId: widget.groupItem.id,
        )),
      ],
    );
  }

  Widget _buildGroupInfoCard(ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.location_on, color: colorScheme.onPrimaryContainer),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _groupDetail!.location.name,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.people, size: 20, color: colorScheme.onPrimaryContainer.withOpacity(0.7)),
              const SizedBox(width: 8),
              Text(
                '${_groupDetail!.requests.length} members',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onPrimaryContainer.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  final GroupRequest member;
  final int groupId;

  const _MemberCard({
    required this.member,
    required this.groupId,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: colorScheme.primary,
          child: Text(
            member.user.name[0].toUpperCase(),
            style: TextStyle(
              color: colorScheme.onPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          '${member.user.name} ${member.user.surname}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (member.user.faculty != null)
              Text(member.user.faculty!),
            if (member.user.favBeer != null)
              Text('Favorite: ${member.user.favBeer}'),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.flag_outlined),
          onPressed: () => _showReportDialog(context, member.user.email),
          tooltip: 'Report user',
        ),
      ),
    );
  }

  void _showReportDialog(BuildContext context, String userEmail) {
    showDialog(
      context: context,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<ReportBloc>(),
        child: _ReportDialog(
          userEmail: userEmail,
          groupId: groupId,
        ),
      ),
    );
  }
}

class _ReportDialog extends StatefulWidget {
  final String userEmail;
  final int groupId;

  const _ReportDialog({
    required this.userEmail,
    required this.groupId,
  });

  @override
  State<_ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<_ReportDialog> {
  final Set<int> _selectedReasonIds = {};

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BlocConsumer<ReportBloc, ReportState>(
      listener: (context, state) {
        if (state is ReportSubmitted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Reports submitted successfully')),
          );
        } else if (state is ReportSubmitError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${state.message}')),
          );
        }
      },
      builder: (context, state) {
        if (state is ReportReasonsLoading) {
          return const AlertDialog(
            content: Center(child: CircularProgressIndicator()),
          );
        }

        if (state is ReportReasonsError) {
          return AlertDialog(
            title: const Text('Error'),
            content: Text(state.message),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          );
        }

        if (state is ReportDataLoaded || state is ReportSubmitting || state is ReportSubmitError) {
          final reasons = state is ReportDataLoaded
              ? state.reasons
              : state is ReportSubmitting
                  ? state.reasons
                  : (state as ReportSubmitError).reasons;

          final myReports = state is ReportDataLoaded
              ? state.myReports
              : state is ReportSubmitting
                  ? state.myReports
                  : (state as ReportSubmitError).myReports;

          // Find already submitted reports for this user and group
          final submittedReasonIds = myReports
              .where((r) => r.reportedUser == widget.userEmail && r.idGroup == widget.groupId)
              .map((r) => r.idReportList)
              .toSet();

          final isSubmitting = state is ReportSubmitting;

          return AlertDialog(
            title: const Text('Report User'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Select reasons for reporting this user:'),
                  const SizedBox(height: 16),
                  ...reasons.map((reason) {
                    final isAlreadySubmitted = submittedReasonIds.contains(reason.id);
                    final isSelected = _selectedReasonIds.contains(reason.id);

                    return CheckboxListTile(
                      title: Text(reason.name),
                      subtitle: isAlreadySubmitted
                          ? Text(
                              'Already reported',
                              style: TextStyle(
                                color: colorScheme.primary,
                                fontSize: 12,
                              ),
                            )
                          : null,
                      value: isSelected || isAlreadySubmitted,
                      enabled: !isAlreadySubmitted && !isSubmitting,
                      onChanged: (value) {
                        setState(() {
                          if (value == true) {
                            _selectedReasonIds.add(reason.id);
                          } else {
                            _selectedReasonIds.remove(reason.id);
                          }
                        });
                      },
                    );
                  }),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSubmitting ? null : () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: _selectedReasonIds.isEmpty || isSubmitting
                    ? null
                    : () {
                        final requests = _selectedReasonIds.map((reasonId) =>
                          CreateReportRequest(
                            reportedUser: widget.userEmail,
                            idReportList: reasonId,
                            idGroup: widget.groupId,
                          ),
                        ).toList();

                        context.read<ReportBloc>().add(
                          SubmitReportsRequested(requests),
                        );
                      },
                child: isSubmitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text('Submit (${_selectedReasonIds.length})'),
              ),
            ],
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}
