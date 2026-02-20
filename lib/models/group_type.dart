enum GroupType {
  ecommerce,
  movies,
  jobs,
  videos,
  liveEvents,
  general,
}

extension GroupTypeExtension on GroupType {
  String get displayName {
    switch (this) {
      case GroupType.ecommerce:
        return 'E-commerce';
      case GroupType.movies:
        return 'Movies & Series';
      case GroupType.jobs:
        return 'Job Listings';
      case GroupType.videos:
        return 'Videos';
      case GroupType.liveEvents:
        return 'Live Events';
      case GroupType.general:
        return 'General';
    }
  }

  String get icon {
    switch (this) {
      case GroupType.ecommerce:
        return '🛒';
      case GroupType.movies:
        return '🎬';
      case GroupType.jobs:
        return '💼';
      case GroupType.videos:
        return '🎥';
      case GroupType.liveEvents:
        return '🔴';
      case GroupType.general:
        return '💬';
    }
  }
}
