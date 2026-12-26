// dart format off
// ignore_for_file: type=lint

// GENERATED FILE, DO NOT MODIFY
// Generated with jaspr_builder

import 'package:jaspr/client.dart';

import 'package:rexios_dev/components/contact_bar.dart'
    deferred as _contact_bar;
import 'package:rexios_dev/components/package_directory.dart'
    deferred as _package_directory;

/// Default [ClientOptions] for use with your Jaspr project.
///
/// Use this to initialize Jaspr **before** calling [runApp].
///
/// Example:
/// ```dart
/// import 'main.client.options.dart';
///
/// void main() {
///   Jaspr.initializeApp(
///     options: defaultClientOptions,
///   );
///
///   runApp(...);
/// }
/// ```
ClientOptions get defaultClientOptions => ClientOptions(
  clients: {
    'contact_bar': ClientLoader(
      (p) => _contact_bar.DiscordCard(
        href: p.get<String>('href'),
        name: p.get<String>('name'),
        online: p.get<int>('online'),
        members: p.get<int>('members'),
        iconUrl: p.get<String?>('iconUrl'),
        description: p.get<String?>('description'),
        channelName: p.get<String?>('channelName'),
      ),
      loader: _contact_bar.loadLibrary,
    ),
    'package_directory': ClientLoader(
      (p) => _package_directory.PackageDirectory(
        packages: p.get<List<Object?>>('packages').cast<Map<String, Object?>>(),
        publishers: p.get<List<Object?>>('publishers').cast<String>(),
        initialLimit: p.get<int>('initialLimit'),
      ),
      loader: _package_directory.loadLibrary,
    ),
  },
);
