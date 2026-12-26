import 'dart:convert';

import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';
import 'package:rexios_dev/app.dart';

import 'main.server.options.dart';
import 'styles.dart';

const _siteUrl = 'https://rexios.dev';
const _siteTitle = 'Rexios';
const _siteDescription = "Hi! I'm Rexios, a Dart & Flutter engineer and open-source maintainer.";
const _ogImageUrl = '$_siteUrl/images/og.png';
const _iconImageUrl = '$_siteUrl/icons/Icon-512.png';

final _personJsonLd = jsonEncode({
  '@context': 'https://schema.org',
  '@type': 'Person',
  'name': 'Aaron DeLory',
  'alternateName': 'Rexios',
  'url': _siteUrl,
  'image': _iconImageUrl,
  'jobTitle': 'Software Engineer',
  'sameAs': [
    'https://github.com/Rexios80',
    'https://www.linkedin.com/in/aaron-delory',
    'https://x.com/rexios',
    'https://pub.dev/publishers/rexios.dev/packages',
  ],
});

void main() {
  if (styles.isEmpty) {
    throw StateError('Missing styles');
  }

  Jaspr.initializeApp(options: defaultServerOptions);

  runApp(
    Document(
      title: _siteTitle,
      lang: 'en',
      meta: const {
        'description': _siteDescription,
        'theme-color': '#FF9800',
        'twitter:card': 'summary_large_image',
        'twitter:site': '@rexios',
        'twitter:creator': '@rexios',
        'twitter:title': _siteTitle,
        'twitter:description': _siteDescription,
        'twitter:image': _ogImageUrl,
      },
      head: [
        link(rel: 'canonical', href: _siteUrl),
        link(rel: 'preconnect', href: 'https://fonts.googleapis.com'),
        link(rel: 'preconnect', href: 'https://fonts.gstatic.com', attributes: const {'crossorigin': ''}),
        link(rel: 'stylesheet', href: 'https://fonts.googleapis.com/css2?family=Roboto:wght@400;700&display=swap'),
        link(rel: 'icon', href: 'favicon.png', type: 'image/png'),
        link(rel: 'apple-touch-icon', href: 'icons/Icon-192.png'),
        link(rel: 'manifest', href: 'manifest.json'),
        meta(attributes: const {'property': 'og:type'}, content: 'website'),
        meta(attributes: const {'property': 'og:site_name'}, content: _siteTitle),
        meta(attributes: const {'property': 'og:url'}, content: _siteUrl),
        meta(attributes: const {'property': 'og:title'}, content: _siteTitle),
        meta(attributes: const {'property': 'og:description'}, content: _siteDescription),
        meta(attributes: const {'property': 'og:image'}, content: _ogImageUrl),
        meta(attributes: const {'property': 'og:image:width'}, content: '1200'),
        meta(attributes: const {'property': 'og:image:height'}, content: '630'),
        meta(attributes: const {'property': 'og:image:alt'}, content: _siteDescription),
        meta(name: 'apple-mobile-web-app-capable', content: 'yes'),
        meta(name: 'apple-mobile-web-app-status-bar-style', content: 'black'),
        meta(name: 'apple-mobile-web-app-title', content: _siteTitle),
        script(attributes: const {'type': 'application/ld+json'}, content: _personJsonLd),
        script(src: 'https://www.googletagmanager.com/gtag/js?id=G-DWC3HXPP1K', async: true),
        script(
          content: '''
window.dataLayer = window.dataLayer || [];
function gtag(){dataLayer.push(arguments);}
gtag('js', new Date());
gtag('config', 'G-DWC3HXPP1K');
''',
        ),
      ],
      body: const App(),
    ),
  );
}
