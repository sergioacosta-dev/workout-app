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
const kAboutLinks = [
  AboutLink('Website', 'https://portfolio-eosin-theta-69.vercel.app'),
  AboutLink('Email', 'mailto:sergioacosta.dev@gmail.com'),
  AboutLink('GitHub', 'https://github.com/sergioacosta-dev'),
  AboutLink('LinkedIn', 'https://www.linkedin.com/in/sergio-acosta-47aa5036a'),
  AboutLink('Instagram', 'https://www.instagram.com/sergioacosta.dev'),
  AboutLink('Facebook', 'https://www.facebook.com/sergioacosta-dev'),
  AboutLink('Threads', 'https://www.threads.net/@sergioacosta.dev'),
  AboutLink('X', 'https://x.com/sergioacostadev'),
  AboutLink('YouTube', 'https://www.youtube.com/@sergioacosta-dev'),
];
