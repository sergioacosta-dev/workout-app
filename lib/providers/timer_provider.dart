import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum TimerPhase { idle, work, rest, done }

class DrillTimerState {
  final int workSec;
  final int restSec;
  final int rounds;
  final int currentRound;
  final int remaining;
  final bool isRunning;
  final TimerPhase phase;

  const DrillTimerState({
    this.workSec = 40,
    this.restSec = 20,
    this.rounds = 8,
    this.currentRound = 1,
    this.remaining = 40,
    this.isRunning = false,
    this.phase = TimerPhase.idle,
  });

  DrillTimerState copyWith({
    int? workSec, int? restSec, int? rounds, int? currentRound,
    int? remaining, bool? isRunning, TimerPhase? phase,
  }) =>
      DrillTimerState(
        workSec: workSec ?? this.workSec,
        restSec: restSec ?? this.restSec,
        rounds: rounds ?? this.rounds,
        currentRound: currentRound ?? this.currentRound,
        remaining: remaining ?? this.remaining,
        isRunning: isRunning ?? this.isRunning,
        phase: phase ?? this.phase,
      );
}

class DrillTimerNotifier extends Notifier<DrillTimerState> {
  Timer? _timer;

  @override
  DrillTimerState build() {
    ref.onDispose(() => _timer?.cancel());
    return const DrillTimerState();
  }

  void setWorkSec(int v) => state = state.copyWith(workSec: v, remaining: v);
  void setRestSec(int v) => state = state.copyWith(restSec: v);
  void setRounds(int v) => state = state.copyWith(rounds: v);

  void start() {
    state = state.copyWith(
      isRunning: true,
      phase: TimerPhase.work,
      remaining: state.workSec,
      currentRound: 1,
    );
    _tick();
  }

  void pause() {
    _timer?.cancel();
    state = state.copyWith(isRunning: false);
  }

  void resume() {
    state = state.copyWith(isRunning: true);
    _tick();
  }

  void reset() {
    _timer?.cancel();
    state = DrillTimerState(
      workSec: state.workSec,
      restSec: state.restSec,
      rounds: state.rounds,
    );
  }

  void _tick() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.remaining > 1) {
        state = state.copyWith(remaining: state.remaining - 1);
        return;
      }
      if (state.phase == TimerPhase.work) {
        if (state.currentRound >= state.rounds) {
          state = state.copyWith(phase: TimerPhase.done, isRunning: false);
          _timer?.cancel();
          return;
        }
        state = state.copyWith(phase: TimerPhase.rest, remaining: state.restSec);
      } else {
        state = state.copyWith(
          phase: TimerPhase.work,
          remaining: state.workSec,
          currentRound: state.currentRound + 1,
        );
      }
    });
  }

}

final drillTimerProvider =
    NotifierProvider<DrillTimerNotifier, DrillTimerState>(
        DrillTimerNotifier.new);
