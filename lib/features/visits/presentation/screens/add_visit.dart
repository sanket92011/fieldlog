import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme.dart';
import '../../domain/entities/visit.dart';
import '../providers/log.dart';

class AddVisit extends ConsumerStatefulWidget {
  const AddVisit({super.key});
  @override
  ConsumerState<AddVisit> createState() => _AddVisitState();
}

class _AddVisitState extends ConsumerState<AddVisit> {
  final form = GlobalKey<FormState>();
  String shop = '', note = '';
  Outcome? outcome;
  bool saving = false;
  Future<void> save() async {
    if (saving || !form.currentState!.validate()) return;
    setState(() => saving = true);
    try {
      await ref.read(logProvider).save(shop, outcome!, note);
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() => saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save visit. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = Theme.of(context).textTheme.titleMedium;
    return PopScope(
      canPop: !saving,
      child: Scaffold(
        appBar: AppBar(title: const Text('Add Visit')),
        body: SafeArea(
          child: Form(
            key: form,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text('Shop name', style: title),
                const SizedBox(height: 8),
                TextFormField(
                  enabled: !saving,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    hintText: 'Enter shop name',
                    prefixIcon: Icon(Icons.storefront_outlined),
                  ),
                  onChanged: (s) => shop = s,
                  validator: (s) => s == null || s.trim().isEmpty
                      ? 'Enter a shop name'
                      : null,
                ),
                const SizedBox(height: 24),
                Text('Visit outcome', style: title),
                FormField<Outcome>(
                  validator: (o) => o == null ? 'Select an outcome' : null,
                  builder: (field) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final pair in [
                        Outcome.values.take(2),
                        Outcome.values.skip(2),
                      ])
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Row(
                            children: [
                              for (final o in pair) ...[
                                if (o != pair.first) const SizedBox(width: 10),
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: saving
                                        ? null
                                        : () {
                                            outcome = o;
                                            field.didChange(o);
                                            field.validate();
                                          },
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size(0, 60),
                                      padding: const EdgeInsets.all(6),
                                      backgroundColor: field.value == o
                                          ? blue
                                          : Colors.white,
                                      foregroundColor: field.value == o
                                          ? Colors.white
                                          : navy,
                                      side: const BorderSide(color: line),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    child: Text(
                                      o.label,
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      if (field.hasError)
                        Text(
                          field.errorText!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text('Notes (optional)', style: title),
                const SizedBox(height: 8),
                TextFormField(
                  enabled: !saving,
                  maxLines: 4,
                  onChanged: (s) => note = s,
                  decoration: const InputDecoration(
                    hintText: 'Add visit details…',
                  ),
                ),
                const SizedBox(height: 32),
                FilledButton(
                  onPressed: saving ? null : save,
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 54)),
                  child: saving
                      ? const CircularProgressIndicator()
                      : const Text('Save Visit'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
