import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:rexios_dev/components/project_widgets.dart';
import 'package:rexios_dev/data/format.dart';
import 'package:rexios_dev/data/models.dart';

@client
class PackageDirectory extends StatefulComponent {
  const PackageDirectory({
    required this.packages,
    required this.publishers,
    this.initialLimit = 10,
    super.key,
  });

  final List<Map<String, Object?>> packages;
  final List<String> publishers;
  final int initialLimit;

  @override
  State<PackageDirectory> createState() => _PackageDirectoryState();
}

class _PackageDirectoryState extends State<PackageDirectory> {
  late final List<PackageInfo> _packages = [
    for (final json in component.packages) PackageInfo.fromJson(json),
  ];

  String? _selectedPublisher;
  bool _expanded = false;

  @override
  Component build(BuildContext context) {
    final counts = <String, int>{};
    for (final package in _packages) {
      counts[package.publisher] = (counts[package.publisher] ?? 0) + 1;
    }

    final filtered = _selectedPublisher == null
        ? _packages
        : [
            for (final package in _packages)
              if (package.publisher == _selectedPublisher) package,
          ];
    final showToggle = _selectedPublisher == null && filtered.length > component.initialLimit;
    final visible = showToggle && !_expanded ? filtered.take(component.initialLimit) : filtered;

    return .fragment([
      div(
        classes: 'filter-bar',
        attributes: {'role': 'group', 'aria-label': 'Filter packages by publisher'},
        [
          _filterChip(label: 'All (${_packages.length})', selected: _selectedPublisher == null, publisher: null),
          for (final publisher in component.publishers)
            if ((counts[publisher] ?? 0) > 0)
              _filterChip(
                label: '$publisher (${counts[publisher]})',
                selected: _selectedPublisher == publisher,
                publisher: publisher,
              ),
        ],
      ),
      div(classes: 'project-list', [
        for (final package in visible)
          ProjectCard(
            name: package.name,
            badge: package.version.isNotEmpty ? 'v${package.version}' : null,
            description: package.description,
            href: package.url,
            stats: [
              (label: 'LIKES', value: '${package.likes}'),
              (label: 'DOWNLOADS', value: formatLargeNum(package.downloads)),
              (label: 'STARS', value: '${package.stars}'),
            ],
          ),
      ]),
      if (showToggle)
        div(classes: 'show-more-row', [
          button(
            classes: 'show-more-btn',
            type: .button,
            onClick: () => setState(() => _expanded = !_expanded),
            [.text(_expanded ? 'Show top ${component.initialLimit}' : 'Show all ${filtered.length} packages')],
          ),
        ]),
    ]);
  }

  Component _filterChip({required String label, required bool selected, required String? publisher}) {
    return button(
      classes: selected ? 'filter-chip active' : 'filter-chip',
      type: .button,
      attributes: {'aria-pressed': '$selected'},
      onClick: () => setState(() {
        _selectedPublisher = publisher;
        _expanded = false;
      }),
      [.text(label)],
    );
  }
}
