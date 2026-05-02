import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/loading_widget.dart' as app;
import '../../../shared/widgets/error_widget.dart' as app;
import '../models/ticket_model.dart';
import '../models/queue_model.dart';
import '../services/queue_service.dart';
import '../../organizations/models/organization_model.dart';

/// Screen showing the live queue for an organization.
///
/// Allows users to join the queue and see current status.
class QueueScreen extends StatefulWidget {
  final OrganizationModel organization;

  const QueueScreen({super.key, required this.organization});

  @override
  State<QueueScreen> createState() => _QueueScreenState();
}

class _QueueScreenState extends State<QueueScreen> {
  late final QueueService _queueService;
  String? _userTicketId;
  bool _isJoining = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _queueService = context.read<QueueService>();
  }

  Future<void> _joinQueue() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() {
      _isJoining = true;
      _error = null;
    });

    try {
      final ticket = await _queueService.issueTicket(
        userId: user.uid,
        orgId: widget.organization.id,
      );
      setState(() => _userTicketId = ticket.id);
    } catch (e) {
      setState(() => _error = 'Failed to join queue: $e');
    } finally {
      if (mounted) setState(() => _isJoining = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.organization.name)),
      body: Column(
        children: [
          // Queue status header
          _buildQueueHeader(),

          // Live ticket list
          Expanded(child: _buildTicketList()),

          // Join / status footer
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildQueueHeader() {
    return StreamBuilder<QueueModel?>(
      stream: _queueService.getQueueStream(widget.organization.id),
      builder: (context, snapshot) {
        final queue = snapshot.data;
        final waiting = queue?.waitingCount ?? 0;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Column(
            children: [
              Text(
                'Now Serving #${queue?.currentNumber ?? 0}',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                '$waiting people waiting',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTicketList() {
    return StreamBuilder<List<TicketModel>>(
      stream: _queueService.getTicketsStream(widget.organization.id),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return app.ErrorWidget(
            message: 'Failed to load tickets.',
            onRetry: () => setState(() {}),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const app.LoadingWidget();
        }

        final tickets = snapshot.data ?? [];
        if (tickets.isEmpty) {
          return const Center(
            child: Text('No tickets yet. Be the first to join!'),
          );
        }

        return ListView.builder(
          itemCount: tickets.length,
          itemBuilder: (context, index) {
            final ticket = tickets[index];
            final isMine = ticket.id == _userTicketId;
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: _statusColor(ticket.status).withOpacity(0.2),
                child: Text('#${ticket.ticketNumber}'),
              ),
              title: Text(
                '#${ticket.ticketNumber}',
                style: TextStyle(
                  fontWeight: isMine ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              subtitle: Text(_statusLabel(ticket.status)),
              trailing: isMine ? const Chip(label: Text('You')) : null,
            );
          },
        );
      },
    );
  }

  Widget _buildFooter() {
    if (_userTicketId != null) {
      return StreamBuilder<List<TicketModel>>(
        stream: _queueService.getTicketsStream(widget.organization.id),
        builder: (context, snapshot) {
          final tickets = snapshot.data ?? [];
          final myTicket = tickets.where((t) => t.id == _userTicketId).firstOrNull;

          if (myTicket == null || myTicket.isServed || myTicket.isCancelled) {
            return const SizedBox.shrink();
          }

          return Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  'Your Ticket: #${myTicket.ticketNumber}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () {
                    _queueService.updateTicketStatus(
                      ticketId: myTicket.id,
                      newStatus: AppConstants.ticketStatusCancelled,
                    );
                    setState(() => _userTicketId = null);
                  },
                  child: const Text('Cancel My Ticket'),
                ),
              ],
            ),
          );
        },
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ElevatedButton.icon(
            onPressed: _isJoining ? null : _joinQueue,
            icon: _isJoining
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.add),
            label: Text(_isJoining ? 'Joining...' : 'Join Queue'),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'waiting':
        return Colors.orange;
      case 'present':
        return Colors.blue;
      case 'served':
        return Colors.green;
      case 'cancelled':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'waiting':
        return 'Waiting';
      case 'present':
        return 'Present';
      case 'served':
        return 'Served';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status;
    }
  }
}
