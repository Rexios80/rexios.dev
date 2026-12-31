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
            'It has no accounts, analytics, ads, or developer servers.',
          ),
        ]),
      ]),
      const _PolicySection(
        title: 'Apple Health (State of Mind)',
        children: [
          .text(
            'With your permission, Just How saves entries in Apple Health. Each entry includes a mood rating '
            '(valence) and any emotion labels, life associations, journal notes, or coordinates you add. '
            'Journal notes and optional coordinates are saved as State of Mind metadata and may be visible to '
            'other apps you grant read access to State of Mind. '
            'Just How reads your State of Mind history for recent entries, the Mood Wheel, the Mood Map, '
            'widget summaries, and CSV exports. '
            'You can also let Just How read sleep, time in daylight, and workouts through HealthKit to compare '
            'them with your moods on the Mood Wheel.',
          ),
        ],
      ),
      const _PolicySection(
        title: 'Location and Mood Map (Optional)',
        children: [
          .text(
            'If you enable "Attach location" in Settings and allow location access, Just How saves coordinates '
            'with new entries in Apple Health. Just How uses Apple MapKit to show saved locations on the Mood Map '
            'and look up place names. These requests may send location information to Apple.',
          ),
        ],
      ),
      const _PolicySection(
        title: 'Apple Intelligence (Optional)',
        children: [
          .text(
            '"Classify from Journal" and Siri Quick Log use Apple Intelligence to classify your mood from journal '
            'text on your device. You can also write notes without using classification.',
          ),
        ],
      ),
      const _PolicySection(
        title: 'Widgets and Apple Watch Complications',
        children: [
          .text(
            'Just How caches a summary on each device in a protected, backup-excluded cache file inside the '
            'app group container for widgets and Apple Watch complications. The file uses Complete File '
            'Protection (encrypted while the device is locked) and is excluded from device backups. It '
            'includes dates, mood ratings (valences), entry counts, and your latest mood, and contains no '
            'journal text or coordinates. After you delete entries or revoke access, the old summary may '
            'remain until Just How refreshes it from Apple Health.',
          ),
        ],
      ),
      const _PolicySection(
        title: 'iCloud',
        children: [
          .text(
            'Just How uses iCloud key-value storage only to sync reminder settings and other app preferences '
            'across your devices, including Apple Watch. Mood entries sync via iCloud only when iCloud is '
            'enabled for Apple Health.',
          ),
        ],
      ),
      const _PolicySection(
        title: 'Data Sharing',
        children: [
          .text(
            'Just How never sells your data. It never uses or shares your data for advertising, marketing, '
            'or tracking.',
          ),
        ],
      ),
      const _PolicySection(
        title: 'Managing Your Data',
        children: [
          .text(
            'You can revoke Health permissions in the Health app and location access in Settings under '
            'Privacy & Security > Location Services. Existing entries, including notes and coordinates, stay in '
            'Apple Health until you delete them under State of Mind. You can export your history as a CSV file '
            'from Settings in Just How. Delete exported files separately wherever you saved them.',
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
          span(classes: 'footer-updated', [.text('Last updated Dec 30, 2026')]),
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
