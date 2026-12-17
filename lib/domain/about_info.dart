const kAppName = 'Workout';
const kMadeBy = 'Sergio Acosta';
const kRole = 'Software Engineer';

class AboutLink {
  const AboutLink(this.label, this.url);

  final String label;
  final String url;

  Uri get uri => Uri.parse(url);
}

/// Website, email, then the social accounts, in the order About shows them.
const kEmail = 'sergioacosta.dev@gmail.com';

const kAboutLinks = [
  AboutLink('Website', 'https://portfolio-eosin-theta-69.vercel.app'),
  AboutLink('Email', 'mailto:$kEmail'),
  AboutLink('GitHub', 'https://github.com/sergioacosta-dev'),
  AboutLink('LinkedIn', 'https://www.linkedin.com/in/sergio-acosta-47aa5036a'),
  AboutLink('Instagram', 'https://www.instagram.com/sergioacosta.dev'),
  AboutLink('Facebook', 'https://www.facebook.com/sergioacosta-dev'),
  AboutLink('Threads', 'https://www.threads.net/@sergioacosta.dev'),
  AboutLink('X', 'https://x.com/sergioacostadev'),
  AboutLink('YouTube', 'https://www.youtube.com/@sergioacosta-dev'),
];

enum Feedback {
  bug('Report a bug', 'bug report', 'What happened:\n\nWhat I expected:\n\nSteps to reproduce:\n'),
  feature('Suggest a feature', 'feature idea', 'Your idea:\n\nWhy it would help:\n');

  const Feedback(this.label, this.subject, this.prompts);

  final String label;
  final String subject;
  final String prompts;

  /// A pre-filled email. Built by hand because `Uri(queryParameters:)` writes
  /// spaces as `+`, which mail apps show literally.
  Uri mail({required String version, required String platform}) {
    final body = '$prompts\n---\nApp version: $version\nPlatform: $platform\n';
    return Uri.parse(
      'mailto:$kEmail'
      '?subject=${Uri.encodeComponent('$kAppName $subject')}'
      '&body=${Uri.encodeComponent(body)}',
    );
  }
}

const kSafetyNote =
    'This app suggests exercises and is not medical advice. Train at your own '
    'risk. Stop if something hurts, and check with a doctor if you have a '
    'health condition.';
