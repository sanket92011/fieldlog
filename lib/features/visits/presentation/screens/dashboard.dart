import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme.dart';
import '../providers/log.dart';
import '../widgets/visit_card.dart';
import 'add_visit.dart';

class Dashboard extends ConsumerStatefulWidget {
  const Dashboard({super.key});
  @override
  ConsumerState<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends ConsumerState<Dashboard> {
  int filter = 0;
  late final lifecycle = AppLifecycleListener(
    onResume: () => ref.read(logProvider).refresh(),
  );
  @override
  void initState() {
    super.initState();
    lifecycle;
  }

  @override
  void dispose() {
    lifecycle.dispose();
    super.dispose();
  }

  Future<void> add() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddVisit()),
    );
    if (mounted && saved == true) {
      setState(() => filter = 0);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Visit saved on this device'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final log = ref.watch(logProvider);
    if (!log.ready) {
      return Scaffold(
        body: Center(
          child: log.issue == null
              ? const CircularProgressIndicator()
              : Text(log.issue!),
        ),
      );
    }
    final online = log.network.online;
    final total = log.today.length;
    final synced = log.today.where((v) => v.synced).length;
    final rows = log.today
        .where((v) => filter == 0 || v.synced == (filter == 2))
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.fact_check_rounded, color: blue),
            SizedBox(width: 8),
            Text('FieldLog', style: TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: log.toggle,
            style: TextButton.styleFrom(
              foregroundColor: online ? green : amber,
            ),
            icon: Icon(online ? Icons.wifi : Icons.wifi_off, size: 19),
            label: Text(online ? 'Online' : 'Offline'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: add,
        icon: const Icon(Icons.add),
        label: const Text('Add Visit'),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: log.refresh,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 24, 18, 112),
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              const Text(
                "Today's Visits",
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 29,
                  letterSpacing: -.9,
                ),
              ),
              Text(
                DateFormat.yMMMMEEEEd().format(DateTime.now()),
                style: const TextStyle(color: Color(0xff53677d)),
              ),
              if (!online)
                const Padding(
                  padding: EdgeInsets.only(top: 16),
                  child: Text(
                    'Offline · Visits will sync when you reconnect.',
                    style: TextStyle(color: amber),
                  ),
                ),
              if (log.issue != null)
                Text(log.issue!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Row(
                    children: [
                      for (final (label, count, color) in [
                        ('Total', total, navy),
                        ('Pending', total - synced, amber),
                        ('Synced', synced, green),
                      ]) ...[
                        if (label != 'Total')
                          const SizedBox(
                            height: 42,
                            child: VerticalDivider(width: 1, color: line),
                          ),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                '$count',
                                style: TextStyle(
                                  color: color,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 26,
                                ),
                              ),
                              Text(label),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${log.waiting} pending across all dates',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: !online || log.sync.bulk || log.waiting == 0
                        ? null
                        : () => log.run(),
                    icon: const Icon(Icons.sync),
                    label: Text(log.sync.bulk ? 'Syncing…' : 'Sync All'),
                  ),
                ],
              ),
              SegmentedButton<int>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 0, label: Text('All')),
                  ButtonSegment(value: 1, label: Text('Pending')),
                  ButtonSegment(value: 2, label: Text('Synced')),
                ],
                selected: {filter},
                onSelectionChanged: (s) => setState(() => filter = s.first),
              ),
              const SizedBox(height: 16),
              if (rows.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 46),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.storefront_outlined,
                        size: 50,
                        color: blue,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        total == 0
                            ? 'No visits yet'
                            : filter == 1
                            ? 'All caught up'
                            : 'No synced visits yet',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      if (total == 0)
                        const Text('Tap Add Visit to record your first stop.'),
                    ],
                  ),
                ),
              for (final v in rows)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: VisitCard(
                    v,
                    log.sync.active.contains(v.id),
                    online ? () => log.run(v.id) : null,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
