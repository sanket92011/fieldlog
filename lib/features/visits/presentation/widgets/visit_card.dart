import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme.dart';
import '../../domain/entities/visit.dart';

class VisitCard extends StatelessWidget {
  const VisitCard(this.visit, this.busy, this.retry, {super.key});
  final Visit visit;
  final bool busy;
  final VoidCallback? retry;
  @override
  Widget build(BuildContext context) {
    final v = visit;
    final color = v.synced ? green : amber;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    v.shop,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .09),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    busy
                        ? 'Syncing…'
                        : v.synced
                        ? '✓ Synced'
                        : 'Pending',
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${v.outcome.label}   ·   ${DateFormat.jm().format(v.created)}',
              style: const TextStyle(color: Color(0xff50647b)),
            ),
            if (v.note != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(v.note!),
              ),
            if (!v.synced)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      v.error == null
                          ? 'Saved on device'
                          : '${v.error} · ${v.failures} failed',
                      style: const TextStyle(color: amber, fontSize: 13),
                    ),
                  ),
                  if (busy)
                    const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    TextButton.icon(
                      onPressed: retry,
                      icon: const Icon(Icons.refresh),
                      label: Text(v.error == null ? 'Sync' : 'Retry'),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
