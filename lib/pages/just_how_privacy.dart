import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

class JustHowPrivacyPage extends StatelessComponent {
  const JustHowPrivacyPage({super.key});

  @override
  Component build(BuildContext context) {
    return main_(classes: 'page privacy-page', [
      header(classes: 'page-header', [
        a(classes: 'footer-link back-link', href: '/', [.text('rexios.dev')]),
        h1(classes: 'page-title', [.text('Just How Privacy Policy')]),
        p(classes: 'page-intro', [
          .text(
            'Just How is a paid iOS and Apple Watch app for logging momentary emotions and daily moods to Apple Health. '
            'It has no accounts, no analytics, no ads, and no developer servers. '
            'All of your data stays on your devices and in your Apple account.',
          ),
        ]),
      ]),
      const _PolicySection(
        title: 'Apple Health (State of Mind)',
        children: [
          .text(
            'Mood entries, including valence, emotion labels, life associations, optional journal notes, and optional '
            'coordinates, are saved directly to Apple Health on your device. Just How reads your State of Mind history '
            'only to show recent entries, display the Mood Wheel, and generate CSV exports.',
          ),
        ],
      ),
      const _PolicySection(
        title: 'Location (Optional)',
        children: [
          .text(
            'If you enable "Attach location" in Settings, coordinates are saved with new entries in Apple Health. '
            'When you view an entry with a location, Apple MapKit is used to look up the place name.',
          ),
        ],
      ),
      const _PolicySection(
        title: 'Apple Intelligence (Optional)',
        children: [
          .text('"Fill from journal" processes your notes on device with Apple Intelligence.'),
        ],
      ),
      const _PolicySection(
        title: 'iCloud',
        children: [
          .text('Reminder settings and app preferences sync between your iPhone and Apple Watch using iCloud.'),
        ],
      ),
      const _PolicySection(
        title: 'Data Sharing',
        children: [
          .text(
            'Just How never sells, shares, or uses your health or location data for advertising, marketing, or '
            'tracking.',
          ),
        ],
      ),
      const _PolicySection(
        title: 'Managing Your Data',
        children: [
          .text(
            'You can export your State of Mind history as a CSV file from Settings, or manage and delete entries '
            'anytime in the Apple Health app.',
          ),
        ],
      ),
      _PolicySection(
        title: 'Contact',
        children: [
          const .text('Questions about this policy? Email '),
          a(href: 'mailto:rexios@rexios.dev', const [.text('rexios@rexios.dev')]),
          const .text('.'),
        ],
      ),
      footer(classes: 'page-footer', [
        div(classes: 'footer-meta', [
          a(classes: 'footer-link', href: '/', [.text('rexios.dev')]),
          span(classes: 'footer-updated', [.text('Last updated Dec 28, 2026')]),
        ]),
      ]),
    ]);
  }
}

class _PolicySection extends StatelessComponent {
  const _PolicySection({required this.title, required this.children});

  final String title;
  final List<Component> children;

  @override
  Component build(BuildContext context) {
    return section(classes: 'privacy-section', [
      h2(classes: 'section-title', [.text(title)]),
      p(classes: 'privacy-copy', children),
    ]);
  }
}
