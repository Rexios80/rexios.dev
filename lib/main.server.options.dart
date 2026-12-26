// dart format off
// ignore_for_file: type=lint

// GENERATED FILE, DO NOT MODIFY
// Generated with jaspr_builder

import 'package:jaspr/server.dart';
import 'package:rexios_dev/components/contact_bar.dart' as _contact_bar;
import 'package:rexios_dev/components/package_directory.dart'
    as _package_directory;
import 'package:rexios_dev/styles.dart' as _styles;

/// Default [ServerOptions] for use with your Jaspr project.
///
/// Use this to initialize Jaspr **before** calling [runApp].
///
/// Example:
/// ```dart
/// import 'main.server.options.dart';
///
/// void main() {
///   Jaspr.initializeApp(
///     options: defaultServerOptions,
///   );
///
///   runApp(...);
/// }
/// ```
ServerOptions get defaultServerOptions => ServerOptions(
  clientId: 'main.client.dart.js',
  clients: {
    _contact_bar.DiscordCard: ClientTarget<_contact_bar.DiscordCard>(
      'contact_bar',
      params: __contact_barDiscordCard,
    ),
    _package_directory.PackageDirectory:
        ClientTarget<_package_directory.PackageDirectory>(
          'package_directory',
          params: __package_directoryPackageDirectory,
        ),
  },
  styles: () => [..._styles.styles],
);

Map<String, Object?> __contact_barDiscordCard(_contact_bar.DiscordCard c) => {
  'href': c.href,
  'name': c.name,
  'online': c.online,
  'members': c.members,
  'iconUrl': c.iconUrl,
  'description': c.description,
  'channelName': c.channelName,
};
Map<String, Object?> __package_directoryPackageDirectory(
  _package_directory.PackageDirectory c,
) => {
  'packages': c.packages,
  'publishers': c.publishers,
  'initialLimit': c.initialLimit,
};
