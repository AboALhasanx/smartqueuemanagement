import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/organization_model.dart';
import '../services/organization_service.dart';
import '../../../shared/widgets/loading_widget.dart' as app;

/// Lists all active organizations with real-time updates.
class OrganizationsScreen extends StatelessWidget {
  const OrganizationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = context.read<OrganizationService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Organizations')),
      body: StreamBuilder<List<OrganizationModel>>(
        stream: service.getOrganizationsStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Failed to load organizations: ${snapshot.error}',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const app.LoadingWidget();
          }

          final orgs = snapshot.data ?? [];

          if (orgs.isEmpty) {
            return const Center(
              child: Text(
                'No organizations available yet.\nCheck back later!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            itemCount: orgs.length,
            itemBuilder: (context, index) {
              final org = orgs[index];
              return _OrganizationCard(org: org);
            },
          );
        },
      ),
    );
  }
}

class _OrganizationCard extends StatelessWidget {
  final OrganizationModel org;

  const _OrganizationCard({required this.org});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: Text(
            org.name.isNotEmpty ? org.name[0].toUpperCase() : '?',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
          ),
        ),
        title: Text(org.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          '${org.serviceType}  •  ~${org.avgServiceTime} min avg',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          // Navigate to queue screen for this organization
          Navigator.of(context).pushNamed(
            '/queue',
            arguments: org,
          );
        },
      ),
    );
  }
}
