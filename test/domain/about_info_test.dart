import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/domain/about_info.dart';

void main() {
  test('links are exactly the approved list, in order', () {
    expect(
      [for (final l in kAboutLinks) (l.label, l.uri.toString())],
      [
        ('Website', 'https://portfolio-eosin-theta-69.vercel.app'),
        ('Email', 'mailto:sergioacosta.dev@gmail.com'),
        ('GitHub', 'https://github.com/sergioacosta-dev'),
        ('LinkedIn', 'https://www.linkedin.com/in/sergio-acosta-47aa5036a'),
        ('Instagram', 'https://www.instagram.com/sergioacosta.dev'),
        ('Facebook', 'https://www.facebook.com/sergioacosta-dev'),
        ('Threads', 'https://www.threads.net/@sergioacosta.dev'),
        ('X', 'https://x.com/sergioacostadev'),
        ('YouTube', 'https://www.youtube.com/@sergioacosta-dev'),
      ],
    );
  });

  test('app name, author and role', () {
    expect([kAppName, kMadeBy, kRole],
        ['Workout', 'Sergio Acosta', 'Software Engineer']);
  });
}
