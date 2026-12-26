import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:rexios_dev/components/package_directory.dart';
import 'package:rexios_dev/components/project_widgets.dart';
import 'package:rexios_dev/data/format.dart';
import 'package:rexios_dev/data/models.dart';
import 'package:rexios_dev/data/portfolio_api.dart';

class LiveProjects extends StatelessComponent {
  const LiveProjects({
    required this.repository,
    required this.repositories,
    required this.packages,
    required this.totalPackages,
    required this.totalMonthlyDownloads,
    required this.publicRepos,
    super.key,
  });

  final RepoInfo repository;
  final List<RepoInfo> repositories;
  final List<PackageInfo> packages;
  final int totalPackages;
  final int totalMonthlyDownloads;
  final int publicRepos;

  @override
  Component build(BuildContext context) {
    return .fragment([
      FeaturedProject(
        title: 'Health Data Server',
        stack: 'Flutter/Cloudflare/SwiftUI',
        description:
            'An application for collecting health data from a smart watch. This data can either be routed to a Twitch stream overlay through the cloud using Cloudflare or collected locally for anything you could want.',
        href: 'https://github.com/Rexios80/hds_overlay',
        imageSrc: 'images/hds.gif',
        imageAlt: 'Health Data Server',
        imageWidth: 800,
        imageHeight: 539,
        stats: [
          (label: 'STARS', value: '${repository.stars}'),
          (label: 'FORKS', value: '${repository.forks}'),
          (label: 'WATCHERS', value: '${repository.watchers}'),
        ],
        links: const [
          (label: 'GitHub', href: 'https://github.com/Rexios80/hds_overlay'),
          (label: 'Web App', href: 'https://hds.dev'),
          (label: 'App Store', href: 'https://apps.apple.com/app/id1496042074'),
          (label: 'Google Play', href: 'https://play.google.com/store/apps/details?id=dev.rexios.hds_flutter'),
        ],
      ),
      section(classes: 'project-section', [
        SectionHeader(
          title: 'Dart/Flutter Packages',
          subtitle: '$totalPackages packages · ${formatLargeNum(totalMonthlyDownloads)} monthly downloads',
        ),
        PackageDirectory(
          packages: [for (final package in packages) package.toJson()],
          publishers: pubPublishers,
        ),
      ]),
      section(classes: 'project-section', [
        SectionHeader(
          title: 'Top GitHub Projects',
          subtitle: '$publicRepos public repositories',
          links: const [(label: 'View all on GitHub', href: 'https://github.com/Rexios80?tab=repositories')],
        ),
        _repositoryList(),
      ]),
    ]);
  }

  Component _repositoryList() {
    return div(classes: 'project-list', [
      for (final repository in repositories)
        ProjectCard(
          name: repository.name,
          badge: repository.language,
          description: repository.description,
          href: repository.htmlUrl,
          stats: [
            (label: 'STARS', value: '${repository.stars}'),
            (label: 'FORKS', value: '${repository.forks}'),
            (label: 'WATCHERS', value: '${repository.watchers}'),
          ],
        ),
    ]);
  }
}
