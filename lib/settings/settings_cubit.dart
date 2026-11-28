import 'package:flutter_bloc/flutter_bloc.dart';

import 'app_settings.dart';
import 'settings_repository.dart';

/// Holds the [AppSettings] and saves every change.
class SettingsCubit extends Cubit<AppSettings> {
  /// Creates the cubit with the settings loaded from [_repository].
  SettingsCubit(this._repository) : super(_repository.load());

  final SettingsRepository _repository;

  /// Applies [change] to the current settings, emits and saves the result.
  Future<void> update(AppSettings Function(AppSettings) change) async {
    final next = change(state);
    if (next == state) return;
    emit(next);
    await _repository.save(next);
  }
}
