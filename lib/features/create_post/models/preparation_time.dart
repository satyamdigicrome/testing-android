/// How long a seller needs to get an order ready: none, the same day, or a
/// number of days.
class PreparationTime {
  const PreparationTime(this.days);

  /// Null for none and 0 for the same day.
  final int? days;

  static const none = PreparationTime(null);
  static const maxDays = 365;

  /// The times offered beside typing a number of days.
  static const choices = [
    none,
    PreparationTime(1),
    PreparationTime(3),
    PreparationTime(5),
    PreparationTime(7),
    PreparationTime(10),
    PreparationTime(14),
    PreparationTime(30),
  ];

  static final _label = RegExp(r'^(\d{1,3}) days?$');

  /// Reads back a [label]; null for any other text.
  static PreparationTime? fromLabel(Object? label) {
    if (label is! String) return null;
    if (label == none.label) return none;
    if (label == 'Same day') return const PreparationTime(0);
    final days = int.tryParse(_label.firstMatch(label)?.group(1) ?? '');
    return days == null || days > maxDays ? null : PreparationTime(days);
  }

  /// The text the server keeps.
  String get label => switch (days) {
    null => 'No preparation time',
    0 => 'Same day',
    final days => '$days days',
  };

  @override
  bool operator ==(Object other) =>
      other is PreparationTime && other.days == days;

  @override
  int get hashCode => days.hashCode;
}
