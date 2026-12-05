import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Indirection over `DateTime.now` so timer tests can move time deliberately.
typedef Clock = DateTime Function();

final Provider<Clock> clockProvider = Provider<Clock>((ref) => DateTime.now);
