import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';
import 'package:rexios_dev/components/contact_bar.dart';
import 'package:rexios_dev/components/live_projects.dart';
import 'package:rexios_dev/components/madad_section.dart';
import 'package:rexios_dev/components/project_widgets.dart';
import 'package:rexios_dev/data/format.dart';
import 'package:rexios_dev/data/models.dart';
import 'package:rexios_dev/data/portfolio_api.dart';

class App extends AsyncStatelessComponent {
  const App({super.key});

  @override
  Future<Component> build(BuildContext context) async {
    final data = await loadPortfolio();
    final experience = data.profiles.linkedin.experience;
    return .fragment([
      main_(classes: 'page', [
        header(classes: 'page-header', [
          h1(classes: 'page-title', [.text("Hi! I'm Rexios.")]),
          p(classes: 'page-intro', [
            .text('Dart & Flutter engineer and open-source maintainer.'),
          ]),
          ContactBar(profiles: data.profiles),
        ]),
        FeaturedProject(
          title: 'Hive CE',
          stack: data.hiveCe.version.isNotEmpty ? 'Dart/Flutter · v${data.hiveCe.version}' : 'Dart/Flutter',
          description:
              'A lightweight key-value database written in pure Dart, and the community continuation of the very popular Hive package. On top of Hive v2 it adds isolate support, Flutter web WASM, a DevTools inspector, automatic type adapter generation, and more.',
          href: data.hiveCe.url,
          imageSrc: 'images/hive_ce.webp',
          imageAlt: 'hive_ce listed among the top Flutter packages on pub.dev',
          imageWidth: 894,
          imageHeight: 336,
          eagerImage: true,
          stats: [
            (label: 'LIKES', value: '${data.hiveCe.likes}'),
            (label: 'DOWNLOADS', value: formatLargeNum(data.hiveCe.downloads)),
            (label: 'STARS', value: '${data.hiveCe.stars}'),
          ],
          links: [
            (label: 'pub.dev', href: data.hiveCe.url),
            const (label: 'GitHub', href: 'https://github.com/IO-Design-Team/hive_ce'),
            const (label: 'Docs', href: 'https://docs.hive.isar.community'),
            const (label: 'Sponsor', href: 'https://github.com/sponsors/Rexios80'),
          ],
        ),
        const MadadSection(),
        LiveProjects(
          repository: data.hds,
          repositories: data.repositories,
          packages: data.packages,
          totalPackages: data.totalPackages,
          totalMonthlyDownloads: data.totalMonthlyDownloads,
          publicRepos: data.profiles.github.publicRepos,
        ),
        if (experience.isNotEmpty)
          _ExperienceSection(experience: experience, linkedinHref: data.profiles.linkedin.href),
        footer(classes: 'page-footer', [
          div(classes: 'footer-meta', [
            a(
              classes: 'footer-link',
              href: 'https://github.com/Rexios80/rexios.dev',
              target: .blank,
              referrerPolicy: .noReferrer,
              attributes: {'rel': 'noopener noreferrer'},
              [.text('Source on GitHub')],
            ),
            span(classes: 'footer-updated', [.text('Updated ${_formatUpdatedDate(DateTime.now().toUtc())}')]),
          ]),
          a(
            classes: 'built-with',
            href: 'https://jaspr.site',
            target: .blank,
            referrerPolicy: .noReferrer,
            attributes: {'rel': 'noopener noreferrer'},
            [const JasprBadge.light()],
          ),
        ]),
      ]),
    ]);
  }
}

class _ExperienceSection extends StatelessComponent {
  const _ExperienceSection({required this.experience, required this.linkedinHref});

  final List<LinkedInExperience> experience;
  final String linkedinHref;

  @override
  Component build(BuildContext context) {
    return section(classes: 'project-section', [
      SectionHeader(
        title: 'Experience',
        links: [(label: 'View on LinkedIn', href: linkedinHref)],
      ),
      div(classes: 'experience-list', [
        for (final role in experience)
          div(classes: 'experience-card', [
            span(classes: 'experience-title', [
              .text(role.company != null ? '${role.title} · ${role.company}' : role.title),
            ]),
            if (role.dateRange case final dates?) span(classes: 'experience-dates', [.text(dates)]),
          ]),
      ]),
    ]);
  }
}

String _formatUpdatedDate(DateTime date) {
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}
