import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

/// Produces unique ids. Injected so tests can use predictable values.
typedef IdGenerator = String Function();

/// Returns the current time. Injected so tests can freeze time.
typedef Clock = DateTime Function();

final idGeneratorProvider = Provider<IdGenerator>((ref) {
  const uuid = Uuid();
  return uuid.v4;
});

final clockProvider = Provider<Clock>((ref) => DateTime.now);
