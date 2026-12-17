enum Outcome {
  interested('Interested'),
  declined('Not interested'),
  followUp('Follow-up'),
  closed('Closed');

  const Outcome(this.label);
  final String label;
}

class Visit {
  const Visit(
    this.id,
    this.shop,
    this.outcome,
    this.note,
    this.created, {
    this.synced = false,
    this.failures = 0,
    this.error,
  });
  final String id, shop;
  final Outcome outcome;
  final String? note, error;
  final DateTime created;
  final bool synced;
  final int failures;
}
