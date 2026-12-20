import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_app/core/result/result.dart';

/// Base class for controllers that run one-off commands (save, delete…).
///
/// Its state is `AsyncValue<void>`: widgets watch it for `isLoading` to
/// disable buttons, and each command returns its [Result] so the caller
/// decides how to react (pop the screen, show a snackbar…).
abstract class ActionController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  @protected
  Future<Result<T>> run<T>(Future<Result<T>> Function() action) async {
    state = const AsyncLoading();
    final result = await action();
    if (ref.mounted) {
      state = switch (result) {
        Ok() => const AsyncData<void>(null),
        Err(:final failure) => AsyncError(failure, StackTrace.current),
      };
    }
    return result;
  }
}
