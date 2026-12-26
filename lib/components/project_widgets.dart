import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

typedef StatItem = ({String label, String value});
typedef ProjectLink = ({String label, String href});

class FeaturedProject extends StatelessComponent {
  const FeaturedProject({
    required this.title,
    required this.stack,
    required this.description,
    required this.imageSrc,
    required this.imageAlt,
    required this.imageWidth,
    required this.imageHeight,
    this.eagerImage = false,
    this.href,
    this.stats,
    this.links = const [],
    super.key,
  });

  final String title;
  final String stack;
  final String description;
  final String? href;
  final String imageSrc;
  final String imageAlt;
  final int imageWidth;
  final int imageHeight;
  final bool eagerImage;
  final List<StatItem>? stats;
  final List<ProjectLink> links;

  @override
  Component build(BuildContext context) {
    final stats = this.stats;
    final href = this.href;
    final image = img(
      classes: 'project-image',
      src: imageSrc,
      alt: imageAlt,
      width: imageWidth,
      height: imageHeight,
      loading: eagerImage ? null : .lazy,
      attributes: eagerImage ? const {'fetchpriority': 'high'} : const {'decoding': 'async'},
    );
    return section(classes: 'project-section featured', [
      div(classes: 'featured-media', [image]),
      div(classes: 'featured-body', [
        h2(classes: 'section-title', [
          if (href != null)
            a(
              classes: 'section-title-link',
              href: href,
              target: .blank,
              referrerPolicy: .noReferrer,
              attributes: {'rel': 'noopener noreferrer'},
              [.text(title)],
            )
          else
            .text(title),
        ]),
        p(classes: 'section-subtitle', [.text(stack)]),
        if (stats != null) Stats(items: stats),
        p(classes: 'project-copy', [.text(description)]),
        if (links.isNotEmpty)
          div(classes: 'project-links', [
            for (final link in links)
              a(
                classes: 'project-link',
                href: link.href,
                target: .blank,
                referrerPolicy: .noReferrer,
                attributes: {'rel': 'noopener noreferrer'},
                [.text(link.label)],
              ),
          ]),
      ]),
    ]);
  }
}

class SectionHeader extends StatelessComponent {
  const SectionHeader({required this.title, this.subtitle, this.links = const [], super.key});

  final String title;
  final String? subtitle;
  final List<ProjectLink> links;

  @override
  Component build(BuildContext context) {
    return div(classes: 'section-header', [
      div([
        h2(classes: 'section-title', [.text(title)]),
        if (subtitle case final subtitle?) p(classes: 'section-subtitle', [.text(subtitle)]),
      ]),
      if (links.isNotEmpty)
        div(classes: 'section-links', [
          for (final link in links)
            a(
              classes: 'section-link',
              href: link.href,
              target: .blank,
              referrerPolicy: .noReferrer,
              attributes: {'rel': 'noopener noreferrer'},
              [.text(link.label)],
            ),
        ]),
    ]);
  }
}

class Stats extends StatelessComponent {
  const Stats({required this.items, super.key});

  final List<StatItem> items;

  @override
  Component build(BuildContext context) {
    return div(classes: 'stats', [
      for (final item in items)
        div(classes: 'stat', [
          span(classes: 'stat-value', [.text(item.value)]),
          span(classes: 'stat-label', [.text(item.label)]),
        ]),
    ]);
  }
}

class ProjectCard extends StatelessComponent {
  const ProjectCard({
    required this.name,
    required this.description,
    required this.href,
    required this.stats,
    this.badge,
    super.key,
  });

  final String name;
  final String description;
  final String href;
  final List<StatItem> stats;
  final String? badge;

  @override
  Component build(BuildContext context) {
    return a(
      classes: 'project-card',
      href: href,
      target: .blank,
      referrerPolicy: .noReferrer,
      attributes: {'rel': 'noopener noreferrer'},
      [
        div(classes: 'project-card-header', [
          div(classes: 'project-name-group', [
            span(classes: 'project-name', [.text(name)]),
            if (badge case final badge?) span(classes: 'project-badge', [.text(badge)]),
          ]),
          Stats(items: stats),
        ]),
        p(classes: 'project-description', [.text(description)]),
      ],
    );
  }
}
