class RepoInfo {
  const RepoInfo({
    required this.name,
    required this.description,
    required this.htmlUrl,
    required this.watchers,
    required this.stars,
    required this.forks,
    this.language,
  });

  final String name;
  final String description;
  final String htmlUrl;
  final int watchers;
  final int stars;
  final int forks;
  final String? language;

  factory RepoInfo.fromGitHub(Map<String, dynamic> json) {
    final rawDescription = json['description'] as String? ?? '';
    return RepoInfo(
      name: json['name'] as String? ?? '',
      description: rawDescription.replaceAll(RegExp(r'[\u200E\u200F\u202A-\u202E]'), '').trim(),
      htmlUrl: json['html_url'] as String? ?? '',
      watchers: _requireInt(json['subscribers_count'], 'subscribers_count'),
      stars: _requireInt(json['stargazers_count'], 'stargazers_count'),
      forks: _requireInt(json['forks_count'], 'forks_count'),
      language: _optionalString(json['language']),
    );
  }
}

class PackageInfo {
  const PackageInfo({
    required this.name,
    required this.description,
    required this.url,
    required this.version,
    required this.publisher,
    required this.likes,
    required this.downloads,
    required this.stars,
  });

  final String name;
  final String description;
  final String url;
  final String version;
  final String publisher;
  final int likes;
  final int downloads;
  final int stars;

  Map<String, Object?> toJson() => {
    'name': name,
    'description': description,
    'url': url,
    'version': version,
    'publisher': publisher,
    'likes': likes,
    'downloads': downloads,
    'stars': stars,
  };

  factory PackageInfo.fromJson(Map<String, Object?> json) => PackageInfo(
    name: json['name'] as String,
    description: json['description'] as String,
    url: json['url'] as String,
    version: json['version'] as String,
    publisher: json['publisher'] as String,
    likes: _requireInt(json['likes'], 'likes'),
    downloads: _requireInt(json['downloads'], 'downloads'),
    stars: _requireInt(json['stars'], 'stars'),
  );
}

class ProfileStats {
  const ProfileStats({
    required this.github,
    required this.linkedin,
    required this.x,
    required this.discord,
    required this.sponsors,
  });

  final GitHubProfile github;
  final LinkedInProfile linkedin;
  final XProfile x;
  final DiscordProfile discord;
  final SponsorProfile sponsors;
}

class SponsorTier {
  const SponsorTier({
    required this.name,
    required this.priceInDollars,
    required this.isOneTime,
    this.description,
  });

  final String name;
  final int priceInDollars;
  final bool isOneTime;
  final String? description;
}

class SponsorProfile {
  const SponsorProfile({
    required this.href,
    this.bio,
    this.currentSponsors,
    this.pastSponsors,
    this.tiers = const [],
  });

  static const fallback = SponsorProfile(href: 'https://github.com/sponsors/Rexios80');

  final String href;
  final String? bio;
  final int? currentSponsors;
  final int? pastSponsors;
  final List<SponsorTier> tiers;

  int? get lowestMonthlyPrice {
    int? lowest;
    for (final tier in tiers) {
      if (tier.isOneTime) continue;
      if (lowest == null || tier.priceInDollars < lowest) {
        lowest = tier.priceInDollars;
      }
    }
    return lowest;
  }
}

class GitHubProfile {
  const GitHubProfile({
    required this.login,
    required this.followers,
    this.name,
    this.avatarUrl,
    this.bio,
    this.company,
    this.publicRepos = 0,
    this.following = 0,
    this.createdAt,
  });

  final String login;
  final int followers;
  final String? name;
  final String? avatarUrl;
  final String? bio;
  final String? company;
  final int publicRepos;
  final int following;
  final DateTime? createdAt;

  String get href => 'https://github.com/$login';

  factory GitHubProfile.fromGitHub(Map<String, dynamic> json) {
    return GitHubProfile(
      login: _requireString(json['login'], 'login'),
      followers: _requireInt(json['followers'], 'followers'),
      name: _optionalString(json['name']),
      avatarUrl: _optionalString(json['avatar_url']),
      bio: _optionalString(json['bio']),
      company: _optionalString(json['company']),
      publicRepos: _optionalInt(json['public_repos']) ?? 0,
      following: _optionalInt(json['following']) ?? 0,
      createdAt: _optionalDateTime(json['created_at']),
    );
  }
}

class LinkedInExperience {
  const LinkedInExperience({required this.title, this.company, this.startDate, this.endDate});

  final String title;
  final String? company;
  final String? startDate;
  final String? endDate;

  String? get dateRange {
    final start = startDate == null ? null : _formatLinkedInDate(startDate!);
    final end = endDate == null ? null : _formatLinkedInDate(endDate!);
    if (start == null && end == null) return null;
    if (start != null && end != null) return '$start – $end';
    if (start != null) return '$start – Present';
    return end;
  }
}

String _formatLinkedInDate(String raw) {
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  final parts = raw.split('-');
  if (parts.length >= 2) {
    final year = parts[0];
    final month = int.tryParse(parts[1]);
    if (month != null && month >= 1 && month <= 12) {
      return '${months[month - 1]} $year';
    }
  }
  return raw;
}

class LinkedInProfile {
  const LinkedInProfile({
    required this.handle,
    required this.href,
    this.name,
    this.headline,
    this.location,
    this.followers,
    this.avatarUrl,
    this.experience = const [],
  });

  static const fallback = LinkedInProfile(
    handle: 'aaron-delory',
    href: 'https://www.linkedin.com/in/aaron-delory',
    headline: 'Flutter Enthusiast',
  );

  final String handle;
  final String href;
  final String? name;
  final String? headline;
  final String? location;
  final int? followers;
  final String? avatarUrl;
  final List<LinkedInExperience> experience;

  factory LinkedInProfile.fromMonid(
    Map<String, dynamic> json, {
    required String handle,
    required String fallbackHref,
  }) {
    final experience = <LinkedInExperience>[];
    final rawExperience = json['experience'];
    if (rawExperience is List) {
      for (final item in rawExperience) {
        if (item is! Map) continue;
        final title = _optionalString(item['title']);
        if (title == null) continue;
        experience.add(
          LinkedInExperience(
            title: title,
            company: _optionalString(item['company']),
            startDate: _optionalString(item['startDate']),
            endDate: _optionalString(item['endDate']),
          ),
        );
      }
    }

    return LinkedInProfile(
      handle: handle,
      href: _optionalString(json['linkedinUrl']) ?? fallbackHref,
      name: _optionalString(json['name']),
      headline: _optionalString(json['headline']),
      location: _optionalString(json['location']),
      followers: _optionalInt(json['followers']),
      avatarUrl: _optionalString(json['avatarUrl']),
      experience: experience,
    );
  }
}

class XProfile {
  const XProfile({
    required this.screenName,
    required this.followers,
    this.name,
    this.avatarUrl,
    this.bio,
    this.location,
    this.following,
    this.posts,
    this.createdAt,
  });

  final String screenName;
  final int followers;
  final String? name;
  final String? avatarUrl;
  final String? bio;
  final String? location;
  final int? following;
  final int? posts;
  final DateTime? createdAt;

  String get href => 'https://x.com/$screenName';

  factory XProfile.fromApi(Map<String, dynamic> json) {
    final data = (json['data'] as Map).cast<String, dynamic>();
    final metrics = (data['public_metrics'] as Map).cast<String, dynamic>();
    return XProfile(
      screenName: _requireString(data['username'], 'username'),
      followers: _requireInt(metrics['followers_count'], 'followers_count'),
      name: _optionalString(data['name']),
      avatarUrl: _optionalString(data['profile_image_url'])?.replaceFirst('_normal.', '_200x200.'),
      bio: _optionalString(data['description']),
      location: _optionalString(data['location']),
      following: _optionalInt(metrics['following_count']),
      posts: _optionalInt(metrics['tweet_count']),
      createdAt: _optionalDateTime(data['created_at']),
    );
  }
}

class DiscordProfile {
  const DiscordProfile({
    required this.name,
    required this.online,
    required this.members,
    required this.href,
    this.iconUrl,
    this.description,
    this.channelName,
  });

  final String name;
  final int online;
  final int members;
  final String href;
  final String? iconUrl;
  final String? description;
  final String? channelName;

  factory DiscordProfile.fromInvite(Map<String, dynamic> json, {required String href}) {
    final guild = json['guild'];
    final guildMap = guild is Map ? guild : null;
    final name = guildMap?['name'];
    final guildId = _optionalString(guildMap?['id']);
    final icon = _optionalString(guildMap?['icon']);
    final iconUrl = guildId != null && icon != null
        ? 'https://cdn.discordapp.com/icons/$guildId/$icon.${icon.startsWith('a_') ? 'gif' : 'png'}?size=128'
        : null;

    final channel = json['channel'];
    final channelName = channel is Map ? _optionalString(channel['name']) : null;

    return DiscordProfile(
      name: _requireString(name, 'guild.name'),
      online: _requireInt(json['approximate_presence_count'], 'approximate_presence_count'),
      members: _requireInt(json['approximate_member_count'], 'approximate_member_count'),
      href: href,
      iconUrl: iconUrl,
      description: _optionalString(guildMap?['description']),
      channelName: channelName,
    );
  }
}

int _requireInt(Object? value, String field) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  throw FormatException('Expected a number for $field');
}

String _requireString(Object? value, String field) {
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('Expected text for $field');
}

String? _optionalString(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

int? _optionalInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return null;
}

DateTime? _optionalDateTime(Object? value) {
  final text = _optionalString(value);
  return text == null ? null : DateTime.tryParse(text);
}
