import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:http/http.dart' as http;
import 'package:rexios_dev/data/models.dart';

const _pubApiRoot = 'https://pub.dev/api';

const pubPublishers = ['rexios.dev', 'iodesignteam.com', 'vrchat.community'];
const _githubOrgs = ['IO-Design-Team'];
const _featuredRepo = 'Rexios80/hds_overlay';
const _featuredPackage = 'hive_ce';
const _githubUser = 'Rexios80';
const _linkedinHandle = 'aaron-delory';
const _linkedinUrl = 'https://www.linkedin.com/in/$_linkedinHandle';
const _xUser = 'rexios';
const _discordInvite = 'v5yAdrucdG';
const _repoLimit = 6;
const _maxConcurrent = 8;

class PortfolioData {
  const PortfolioData({
    required this.hds,
    required this.hiveCe,
    required this.repositories,
    required this.packages,
    required this.totalPackages,
    required this.totalMonthlyDownloads,
    required this.profiles,
  });

  final RepoInfo hds;
  final PackageInfo hiveCe;
  final List<RepoInfo> repositories;
  final List<PackageInfo> packages;
  final int totalPackages;
  final int totalMonthlyDownloads;
  final ProfileStats profiles;
}

PortfolioData? _cache;
DateTime? _cacheTime;

Future<PortfolioData> loadPortfolio() async {
  final cached = _cache;
  final cachedAt = _cacheTime;
  if (cached != null && cachedAt != null && DateTime.now().difference(cachedAt) < const Duration(minutes: 2)) {
    return cached;
  }

  final client = http.Client();
  try {
    final repoLists = await _fetchRepoLists(client);
    final (hds, packageSummary, repositories, profiles) = await (
      _fetchHds(client),
      _fetchPackages(client, repoLists.starsByRepo),
      _fetchRepoDetails(client, repoLists.candidates),
      _fetchProfiles(client),
    ).wait;
    final data = PortfolioData(
      hds: hds,
      hiveCe: packageSummary.hiveCe,
      repositories: repositories,
      packages: packageSummary.packages,
      totalPackages: packageSummary.totalPackages,
      totalMonthlyDownloads: packageSummary.totalMonthlyDownloads,
      profiles: profiles,
    );
    _cache = data;
    _cacheTime = DateTime.now();
    return data;
  } finally {
    client.close();
  }
}

Future<dynamic> _getJson(http.Client client, Uri uri) async {
  final headers = {'User-Agent': 'rexios.dev', 'Accept': 'application/json'};
  final token = switch (uri.host) {
    'api.github.com' => _env('GITHUB_TOKEN'),
    'api.x.com' => _env('X_BEARER_TOKEN'),
    _ => null,
  };
  if (token != null) headers['Authorization'] = 'Bearer $token';
  final response = await client.get(uri, headers: headers).timeout(const Duration(seconds: 20));
  if (response.statusCode != 200) throw Exception('HTTP ${response.statusCode} for $uri');
  return jsonDecode(response.body);
}

String? _env(String name) {
  final value = Platform.environment[name]?.trim();
  if (value != null && value.isNotEmpty) return value;
  final file = File('.env');
  if (!file.existsSync()) return null;
  for (final line in file.readAsLinesSync()) {
    if (!line.startsWith('$name=')) continue;
    final parsed = line.substring(name.length + 1).trim();
    if (parsed.isNotEmpty) return parsed;
  }
  return null;
}

Map<String, dynamic> _asMap(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return value.cast<String, dynamic>();
  throw FormatException('Expected a JSON object');
}

Future<ProfileStats> _fetchProfiles(http.Client client) async {
  final (github, linkedin, x, discord, sponsors) = await (
    _fetchGitHubProfile(client),
    _fetchLinkedInProfile(client),
    _fetchXProfile(client),
    _fetchDiscordProfile(client),
    _fetchSponsorProfile(client),
  ).wait;
  return ProfileStats(github: github, linkedin: linkedin, x: x, discord: discord, sponsors: sponsors);
}

Future<GitHubProfile> _fetchGitHubProfile(http.Client client) async {
  final json = _asMap(await _getJson(client, Uri.https('api.github.com', '/users/$_githubUser')));
  return GitHubProfile.fromGitHub(json);
}

Future<LinkedInProfile> _fetchLinkedInProfile(http.Client client) async {
  final token = _env('MONID_API_KEY');
  if (token == null) return LinkedInProfile.fallback;
  try {
    final response = await client
        .post(
          Uri.https('api.monid.ai', '/v1/run'),
          headers: {
            'User-Agent': 'rexios.dev',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'provider': 'sft',
            'endpoint': '/free/linkedin/enrich',
            'input': {
              'body': {'url': _linkedinUrl},
            },
          }),
        )
        .timeout(const Duration(seconds: 30));
    if (response.statusCode != 200) return LinkedInProfile.fallback;
    final json = _asMap(jsonDecode(response.body));
    if (json['status'] != 'COMPLETED') return LinkedInProfile.fallback;
    return LinkedInProfile.fromMonid(
      _asMap(json['output']),
      handle: _linkedinHandle,
      fallbackHref: _linkedinUrl,
    );
  } catch (_) {
    return LinkedInProfile.fallback;
  }
}

Future<XProfile> _fetchXProfile(http.Client client) async {
  final json = _asMap(
    await _getJson(
      client,
      Uri.https('api.x.com', '/2/users/by/username/$_xUser', {
        'user.fields': 'public_metrics,description,profile_image_url,location,created_at',
      }),
    ),
  );
  return XProfile.fromApi(json);
}

Future<DiscordProfile> _fetchDiscordProfile(http.Client client) async {
  final json = _asMap(
    await _getJson(client, Uri.https('discord.com', '/api/v10/invites/$_discordInvite', {'with_counts': 'true'})),
  );
  return DiscordProfile.fromInvite(json, href: 'https://discord.gg/$_discordInvite');
}

Future<SponsorProfile> _fetchSponsorProfile(http.Client client) async {
  const href = 'https://github.com/sponsors/$_githubUser';
  try {
    final (recurringHtml, oneTimeHtml) = await (
      _getHtml(client, Uri.https('github.com', '/sponsors/$_githubUser')),
      _getHtml(client, Uri.https('github.com', '/sponsors/$_githubUser', {'frequency': 'one-time'})),
    ).wait;

    final bio = _parseSponsorsBio(recurringHtml);
    final currentSponsors = _parseSponsorCounter(recurringHtml, 'Current sponsors');
    final pastSponsors = _parseSponsorCounter(recurringHtml, 'Past sponsors');
    final tiers = [
      ..._parseSponsorTiers(recurringHtml, isOneTime: false),
      ..._parseSponsorTiers(oneTimeHtml, isOneTime: true),
    ];

    return SponsorProfile(
      href: href,
      bio: bio,
      currentSponsors: currentSponsors,
      pastSponsors: pastSponsors,
      tiers: tiers,
    );
  } catch (_) {
    return SponsorProfile.fallback;
  }
}

Future<String> _getHtml(http.Client client, Uri uri) async {
  final response = await client
      .get(uri, headers: {'User-Agent': 'rexios.dev', 'Accept': 'text/html'})
      .timeout(const Duration(seconds: 20));
  if (response.statusCode != 200) throw Exception('HTTP ${response.statusCode} for $uri');
  return response.body;
}

String? _parseSponsorsBio(String html) {
  final bodyMatch = RegExp(r'<div class="markdown-body">([\s\S]*?)</div>').firstMatch(html);
  if (bodyMatch != null) {
    final paragraphs = [
      for (final p in RegExp(r'<p>([\s\S]*?)</p>').allMatches(bodyMatch.group(1)!)) _stripHtml(p.group(1)!),
    ].where((text) => text.isNotEmpty).toList();
    if (paragraphs.isNotEmpty) return paragraphs.join('\n\n');
    final plain = _stripHtml(bodyMatch.group(1)!);
    if (plain.isNotEmpty) return plain;
  }

  final ogMatch = RegExp(r'<meta\s+property="og:description"\s+content="([^"]+)"').firstMatch(html);
  if (ogMatch != null) {
    final text = _decodeHtmlEntities(ogMatch.group(1)!).trim();
    if (text.isNotEmpty) return text;
  }
  return null;
}

int? _parseSponsorCounter(String html, String heading) {
  final pattern = RegExp(
    '${RegExp.escape(heading)}\\s*<span[^>]*class="Counter[^"]*"[^>]*>([^<]*)</span>',
  );
  final match = pattern.firstMatch(html);
  if (match == null) return null;

  final spanHtml = match.group(0)!;
  final titleMatch = RegExp(r'\btitle="([\d,]+)"').firstMatch(spanHtml);
  final raw = (titleMatch?.group(1) ?? match.group(1) ?? '').replaceAll(',', '').trim();
  return int.tryParse(raw);
}

List<SponsorTier> _parseSponsorTiers(String html, {required bool isOneTime}) {
  final tiers = <SponsorTier>[];
  final pattern = RegExp(
    r'<h4 class="d-inline-block"[^>]*>([\s\S]*?)</h4>[\s\S]*?<div class="markdown-body comment-body[^"]*">([\s\S]*?)</div>',
  );
  for (final match in pattern.allMatches(html)) {
    final heading = _stripHtml(match.group(1)!);
    final priceMatch = RegExp(r'\$([\d,]+)').firstMatch(heading);
    if (priceMatch == null) continue;
    final priceRaw = priceMatch.group(1)!;
    final price = int.tryParse(priceRaw.replaceAll(',', ''));
    if (price == null) continue;

    final bodyHtml = match.group(2)!;
    final bullets = [
      for (final li in RegExp(r'<li>([\s\S]*?)</li>').allMatches(bodyHtml)) _stripHtml(li.group(1)!),
    ].where((text) => text.isNotEmpty).toList();
    final description = bullets.isNotEmpty ? bullets.join(' · ') : _stripHtml(bodyHtml);

    tiers.add(
      SponsorTier(
        name: isOneTime ? '\$$priceRaw one-time' : '\$$priceRaw/mo',
        priceInDollars: price,
        isOneTime: isOneTime,
        description: description.isEmpty ? null : description,
      ),
    );
  }
  return tiers;
}

String _stripHtml(String html) {
  final withoutTags = html.replaceAll(RegExp(r'<[^>]+>'), ' ');
  return _decodeHtmlEntities(withoutTags).replaceAll(RegExp(r'\s+'), ' ').trim();
}

String _decodeHtmlEntities(String input) {
  return input
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&apos;', "'")
      .replaceAll('&#39;', "'")
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&ndash;', '–')
      .replaceAll('&mdash;', '—');
}

Future<RepoInfo> _fetchHds(http.Client client) async {
  final json = _asMap(await _getJson(client, Uri.https('api.github.com', '/repos/$_featuredRepo')));
  return RepoInfo.fromGitHub(json);
}

typedef _RepoLists = ({
  List<String> candidates,
  Map<String, int> starsByRepo,
});

Future<_RepoLists> _fetchRepoLists(http.Client client) async {
  final endpoints = [
    '/users/$_githubUser/repos',
    for (final org in _githubOrgs) '/orgs/$org/repos',
  ];
  final seen = <String>{};
  final starsByRepo = <String, int>{};
  final candidates = <({String fullName, int stars})>[];

  for (final endpoint in endpoints) {
    for (var page = 1; page <= 10; page++) {
      final decoded = await _getJson(
        client,
        Uri.https('api.github.com', endpoint, {'per_page': '100', 'page': '$page'}),
      );
      if (decoded is! List || decoded.isEmpty) break;
      for (final item in decoded) {
        final json = _asMap(item);
        final fullName = json['full_name'] as String?;
        final stars = (json['stargazers_count'] as num?)?.toInt() ?? 0;
        if (fullName != null && fullName.isNotEmpty) {
          starsByRepo[fullName.toLowerCase()] = stars;
        }
        if (!_includeRepo(json) || fullName == null || !seen.add(fullName)) continue;
        candidates.add((fullName: fullName, stars: stars));
      }
      if (decoded.length < 100) break;
    }
  }

  candidates.sort((a, b) => b.stars.compareTo(a.stars));
  return (
    candidates: [for (final candidate in candidates.take(_repoLimit)) candidate.fullName],
    starsByRepo: starsByRepo,
  );
}

Future<List<RepoInfo>> _fetchRepoDetails(http.Client client, List<String> fullNames) async {
  // The list endpoint omits subscribers_count, so watcher counts come from each repo.
  final detailed = await Future.wait(
    fullNames.map((fullName) async {
      final json = _asMap(await _getJson(client, Uri.https('api.github.com', '/repos/$fullName')));
      return RepoInfo.fromGitHub(json);
    }),
  );
  detailed.sort((a, b) => b.stars.compareTo(a.stars));
  return detailed;
}

bool _includeRepo(Map<String, dynamic> json) {
  if (json['full_name'] == _featuredRepo) return false;
  if (json['fork'] == true || json['archived'] == true) return false;
  final name = json['name'] as String? ?? '';
  if (name.isEmpty || name.endsWith('_test') || _isHiveCePackage(name)) return false;
  final description = json['description'] as String? ?? '';
  if (description.isEmpty || description.contains('rexios.dev:ignore')) return false;
  final homepage = json['homepage'] as String? ?? '';
  if (homepage.contains('pub.dev')) return false;
  return true;
}

class _Score {
  const _Score({required this.likes, required this.downloads});

  final int likes;
  final int downloads;
}

typedef _PackageSummary = ({
  PackageInfo hiveCe,
  List<PackageInfo> packages,
  int totalPackages,
  int totalMonthlyDownloads,
});

Future<_PackageSummary> _fetchPackages(http.Client client, Map<String, int> starsByRepo) async {
  final entries = <({String name, String publisher})>[];
  final seen = <String>{};
  for (final publisher in pubPublishers) {
    for (final name in await _publisherPackages(client, publisher)) {
      if (seen.add(name)) entries.add((name: name, publisher: publisher));
    }
  }
  if (seen.add(_featuredPackage)) entries.add((name: _featuredPackage, publisher: 'iodesignteam.com'));

  final scores = await _pool(_maxConcurrent, [
    for (final entry in entries) () => _fetchScore(client, entry.name).timeout(const Duration(seconds: 10)),
  ]);

  var totalMonthlyDownloads = 0;
  ({String publisher, _Score score})? hiveCeEntry;
  final ranked = <({String name, String publisher, _Score score})>[];
  for (var i = 0; i < entries.length; i++) {
    final entry = entries[i];
    final score = scores[i];
    totalMonthlyDownloads += score.downloads;
    if (entry.name == _featuredPackage) {
      hiveCeEntry = (publisher: entry.publisher, score: score);
    }
    if (!_isExcludedPackage(entry.name)) {
      ranked.add((name: entry.name, publisher: entry.publisher, score: score));
    }
  }
  ranked.sort((a, b) => b.score.downloads.compareTo(a.score.downloads));

  final starRequests = <String, Future<int>>{
    for (final entry in starsByRepo.entries) entry.key: Future.value(entry.value),
  };
  final (hiveCe, packages) = await (
    _fetchPackage(client, _featuredPackage, hiveCeEntry!.publisher, hiveCeEntry.score, starRequests).timeout(
      const Duration(seconds: 10),
    ),
    _pool(_maxConcurrent, [
      for (final entry in ranked)
        () => _fetchPackage(client, entry.name, entry.publisher, entry.score, starRequests).timeout(
          const Duration(seconds: 10),
        ),
    ]),
  ).wait;
  packages.sort((a, b) => b.downloads.compareTo(a.downloads));
  return (
    hiveCe: hiveCe,
    packages: packages,
    totalPackages: entries.length,
    totalMonthlyDownloads: totalMonthlyDownloads,
  );
}

bool _isHiveCePackage(String name) => name == _featuredPackage || name.startsWith('${_featuredPackage}_');

bool _isExcludedPackage(String name) => _isHiveCePackage(name) || name.endsWith('_platform_interface');

Future<List<String>> _publisherPackages(http.Client client, String publisher) async {
  final names = <String>[];
  for (var page = 1; page <= 10; page++) {
    final json = _asMap(
      await _getJson(
        client,
        Uri.parse('$_pubApiRoot/search').replace(
          queryParameters: {'q': 'publisher:$publisher', 'page': '$page', 'sort': 'top'},
        ),
      ),
    );
    final packages = json['packages'];
    if (packages is! List || packages.isEmpty) break;
    for (final item in packages) {
      final name = _asMap(item)['package'];
      if (name is String && name.isNotEmpty) names.add(name);
    }
    if (json['next'] == null || packages.length < 10) break;
  }
  return names;
}

Future<_Score> _fetchScore(http.Client client, String name) async {
  final json = _asMap(await _getJson(client, Uri.parse('$_pubApiRoot/packages/$name/score')));
  final likes = json['likeCount'];
  final downloads = json['downloadCount30Days'];
  if (likes is! num || downloads is! num) {
    throw FormatException('Incomplete score for $name');
  }
  return _Score(likes: likes.toInt(), downloads: downloads.toInt());
}

Future<PackageInfo> _fetchPackage(
  http.Client client,
  String name,
  String publisher,
  _Score score,
  Map<String, Future<int>> starRequests,
) async {
  final json = _asMap(await _getJson(client, Uri.parse('$_pubApiRoot/packages/$name')));
  final pubspec = _asMap(_asMap(json['latest'])['pubspec']);
  final repoUrl = pubspec['repository'] as String? ?? pubspec['homepage'] as String?;
  return PackageInfo(
    name: name,
    description: pubspec['description'] as String? ?? '',
    url: 'https://pub.dev/packages/$name',
    version: pubspec['version'] as String? ?? '',
    publisher: publisher,
    likes: score.likes,
    downloads: score.downloads,
    stars: await _starsFor(client, repoUrl, starRequests),
  );
}

Future<int> _starsFor(http.Client client, String? repoUrl, Map<String, Future<int>> starRequests) {
  const prefix = 'https://github.com/';
  if (repoUrl == null || !repoUrl.startsWith(prefix)) return Future.value(0);
  final parts = repoUrl.substring(prefix.length).split('/');
  if (parts.length < 2 || parts[0].isEmpty || parts[1].isEmpty) return Future.value(0);
  final owner = parts[0];
  final rawRepo = parts[1];
  final repo = rawRepo.endsWith('.git') ? rawRepo.substring(0, rawRepo.length - 4) : rawRepo;
  if (repo.isEmpty) return Future.value(0);
  final key = '$owner/$repo'.toLowerCase();
  return starRequests.putIfAbsent(key, () async {
    try {
      final json = _asMap(await _getJson(client, Uri.https('api.github.com', '/repos/$owner/$repo')));
      return RepoInfo.fromGitHub(json).stars;
    } catch (_) {
      return 0;
    }
  });
}

Future<List<T>> _pool<T>(int maxConcurrent, List<Future<T> Function()> jobs) async {
  if (jobs.isEmpty) return [];
  final results = List<T?>.filled(jobs.length, null);
  var nextIndex = 0;

  Future<void> worker() async {
    while (true) {
      final index = nextIndex;
      if (index >= jobs.length) return;
      nextIndex++;
      results[index] = await jobs[index]();
    }
  }

  final workers = math.min(maxConcurrent, jobs.length);
  await Future.wait([for (var i = 0; i < workers; i++) worker()]);
  return [for (final result in results) result!];
}
