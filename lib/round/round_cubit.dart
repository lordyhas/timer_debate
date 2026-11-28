import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/speech_spec.dart';

/// Immutable state of a sequence of speeches.
class RoundState extends Equatable {
  /// Creates a round state.
  const RoundState({
    required this.speeches,
    this.index = 0,
    this.done = const {},
  });

  /// Speeches in speaking order. Never empty.
  final List<SpeechSpec> speeches;

  /// Index of the current speech.
  final int index;

  /// Indexes of the speeches that were timed and left.
  final Set<int> done;

  /// The current speech.
  SpeechSpec get current => speeches[index];

  /// Whether there is a speech after the current one.
  bool get hasNext => index < speeches.length - 1;

  /// Whether there is a speech before the current one.
  bool get hasPrevious => index > 0;

  /// Whether this sequence has a single speech (free mode).
  bool get isSingle => speeches.length == 1;

  /// Returns a copy with the given fields replaced.
  RoundState copyWith({int? index, Set<int>? done}) {
    return RoundState(
      speeches: speeches,
      index: index ?? this.index,
      done: done ?? this.done,
    );
  }

  @override
  List<Object?> get props => [speeches, index, done];
}

/// Moves through the speeches of a round.
///
/// It does not start the timer by itself: the page loads the new speech in the
/// timer and the judge starts it when the speaker is ready.
class RoundCubit extends Cubit<RoundState> {
  /// Creates a round over [speeches], which must not be empty.
  RoundCubit(List<SpeechSpec> speeches)
    : assert(speeches.isNotEmpty, 'a round needs at least one speech'),
      super(RoundState(speeches: List.unmodifiable(speeches)));

  /// Goes to the speech at [index].
  ///
  /// When [markCurrentDone] is true, the speech being left is marked as done.
  void goTo(int index, {bool markCurrentDone = false}) {
    if (index < 0 || index >= state.speeches.length || index == state.index) {
      return;
    }
    emit(
      state.copyWith(
        index: index,
        done: markCurrentDone ? {...state.done, state.index} : state.done,
      ),
    );
  }

  /// Goes to the next speech, if any.
  void next({bool markCurrentDone = true}) =>
      goTo(state.index + 1, markCurrentDone: markCurrentDone);

  /// Goes to the previous speech, if any.
  void previous({bool markCurrentDone = false}) =>
      goTo(state.index - 1, markCurrentDone: markCurrentDone);
}
