import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/router.dart';

void main() {
  test('loading profile never redirects', () {
    const loading = AsyncLoading<bool>();
    expect(onboardingRedirect(hasProfile: loading, location: '/'), isNull);
    expect(onboardingRedirect(hasProfile: loading, location: '/onboarding'), isNull);
  });

  test('errored profile never redirects', () {
    final error = AsyncError<bool>(Exception('x'), StackTrace.empty);
    expect(onboardingRedirect(hasProfile: error, location: '/'), isNull);
  });

  test('no profile redirects to onboarding', () {
    const none = AsyncData(false);
    expect(onboardingRedirect(hasProfile: none, location: '/'), '/onboarding');
    expect(onboardingRedirect(hasProfile: none, location: '/onboarding'), isNull);
  });

  test('existing profile on onboarding goes home', () {
    const has = AsyncData(true);
    expect(onboardingRedirect(hasProfile: has, location: '/onboarding'), '/');
    expect(onboardingRedirect(hasProfile: has, location: '/'), isNull);
    expect(onboardingRedirect(hasProfile: has, location: '/profile'), isNull);
  });
}
