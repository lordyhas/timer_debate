import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import '../models/round_format.dart';

/// User preferences, persisted between launches.
class AppSettings extends Equatable {
  /// Creates settings; the defaults are the ones used on first launch.
  const AppSettings({
    this.graceSeconds = 15,
    this.vibration = true,
    this.warnThirtySeconds = true,
    this.warnTenSeconds = true,
    this.themeMode = ThemeMode.system,
    this.localeCode = defaultLocaleCode,
    this.keepScreenOn = true,
    this.lastFormat = const RoundFormat(),
  });

  /// Shortest allowed grace period, in seconds.
  static const minGraceSeconds = 0;

  /// Longest allowed grace period, in seconds.
  static const maxGraceSeconds = 30;

  /// Language used until the user picks another one: French, since LiDUC
  /// debates are mostly held in French.
  static const defaultLocaleCode = 'fr';

  /// Grace period after the speaking time, in seconds (15 by default, as in
  /// the original web timer).
  final int graceSeconds;

  /// Whether alerts vibrate the device (Android and iOS).
  final bool vibration;

  /// Whether to alert when 30 seconds are left.
  final bool warnThirtySeconds;

  /// Whether to alert when 10 seconds are left.
  final bool warnTenSeconds;

  /// Light, dark, or follow the system.
  final ThemeMode themeMode;

  /// Language code (`fr`, `en`), or null to follow the device.
  /// French by default ([defaultLocaleCode]), whatever the device language.
  final String? localeCode;

  /// Whether to keep the screen on while a speech is running.
  final bool keepScreenOn;

  /// Format of the last round set up, offered again next time.
  final RoundFormat lastFormat;

  /// Grace period as a [Duration].
  Duration get grace => Duration(seconds: graceSeconds);

  /// Chosen locale, or null to follow the device.
  Locale? get locale => localeCode == null ? null : Locale(localeCode!);

  /// Returns a copy with the given fields replaced.
  ///
  /// [localeCode] uses a function so it can be reset to null (device
  /// language): pass `() => null`.
  AppSettings copyWith({
    int? graceSeconds,
    bool? vibration,
    bool? warnThirtySeconds,
    bool? warnTenSeconds,
    ThemeMode? themeMode,
    String? Function()? localeCode,
    bool? keepScreenOn,
    RoundFormat? lastFormat,
  }) {
    return AppSettings(
      graceSeconds: graceSeconds ?? this.graceSeconds,
      vibration: vibration ?? this.vibration,
      warnThirtySeconds: warnThirtySeconds ?? this.warnThirtySeconds,
      warnTenSeconds: warnTenSeconds ?? this.warnTenSeconds,
      themeMode: themeMode ?? this.themeMode,
      localeCode: localeCode != null ? localeCode() : this.localeCode,
      keepScreenOn: keepScreenOn ?? this.keepScreenOn,
      lastFormat: lastFormat ?? this.lastFormat,
    );
  }

  @override
  List<Object?> get props => [
    graceSeconds,
    vibration,
    warnThirtySeconds,
    warnTenSeconds,
    themeMode,
    localeCode,
    keepScreenOn,
    lastFormat,
  ];
}
