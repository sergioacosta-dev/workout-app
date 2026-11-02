import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_app/providers/timer_provider.dart';

void main() {
  test('drill timer initial state', () {
    final container = ProviderContainer();
    final state = container.read(drillTimerProvider);
    expect(state.workSec, 40);
    expect(state.restSec, 20);
    expect(state.rounds, 8);
    expect(state.isRunning, false);
    expect(state.phase, TimerPhase.idle);
  });

  test('updates work seconds', () {
    final container = ProviderContainer();
    container.read(drillTimerProvider.notifier).setWorkSec(60);
    expect(container.read(drillTimerProvider).workSec, 60);
  });

  test('updates rest seconds', () {
    final container = ProviderContainer();
    container.read(drillTimerProvider.notifier).setRestSec(30);
    expect(container.read(drillTimerProvider).restSec, 30);
  });

  test('updates rounds', () {
    final container = ProviderContainer();
    container.read(drillTimerProvider.notifier).setRounds(5);
    expect(container.read(drillTimerProvider).rounds, 5);
  });
}
