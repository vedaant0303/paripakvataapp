class MoodTrigger {
  final String id;
  final String triggerName;
  final String category; // physical, emotional, social, hormonal
  final String? iconEmoji;
  final String? description;
  final DateTime createdAt;

  MoodTrigger({
    required this.id,
    required this.triggerName,
    required this.category,
    this.iconEmoji,
    this.description,
    required this.createdAt,
  });

  factory MoodTrigger.fromJson(Map<String, dynamic> json) {
    return MoodTrigger(
      id: json['id'] as String,
      triggerName: json['trigger_name'] as String,
      category: json['category'] as String,
      iconEmoji: json['icon_emoji'] as String?,
      description: json['description'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'trigger_name': triggerName,
      'category': category,
      'icon_emoji': iconEmoji,
      'description': description,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Helper getter
  String get displayName {
    return iconEmoji != null ? '$iconEmoji $triggerName' : triggerName;
  }
}

class MentalHealthResource {
  final String id;
  final String title;
  final String description;
  final String resourceType; // helpline, app, article, support_group
  final String contactInfo;
  final String? category; // Emergency Support, Maternal Support, etc.
  final String? imageUrl;
  final bool isActive;
  final int sortOrder;
  final List<String>? targetAudience; // all, pregnant, postpartum
  final List<String>? tags;
  final bool isEmergency;
  final DateTime createdAt;

  MentalHealthResource({
    required this.id,
    required this.title,
    required this.description,
    required this.resourceType,
    required this.contactInfo,
    this.category,
    this.imageUrl,
    this.isActive = true,
    this.sortOrder = 0,
    this.targetAudience,
    this.tags,
    this.isEmergency = false,
    required this.createdAt,
  });

  factory MentalHealthResource.fromJson(Map<String, dynamic> json) {
    return MentalHealthResource(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      resourceType: json['resource_type'] as String,
      contactInfo: json['contact_info'] as String,
      category: json['category'] as String?,
      imageUrl: json['image_url'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      sortOrder: json['sort_order'] as int? ?? 0,
      targetAudience: json['target_audience'] != null
          ? List<String>.from(json['target_audience'] as List)
          : null,
      tags:
          json['tags'] != null ? List<String>.from(json['tags'] as List) : null,
      isEmergency: json['is_emergency'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'resource_type': resourceType,
      'contact_info': contactInfo,
      'category': category,
      'image_url': imageUrl,
      'is_active': isActive,
      'sort_order': sortOrder,
      'target_audience': targetAudience,
      'tags': tags,
      'is_emergency': isEmergency,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Helper getters
  String get typeIcon {
    switch (resourceType) {
      case 'helpline':
        return '📞';
      case 'app':
        return '�';
      case 'article':
        return '�';
      case 'support_group':
        return '👥';
      default:
        return '�';
    }
  }

  String get typeDisplay {
    return resourceType
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  String get tagsDisplay {
    if (tags == null || tags!.isEmpty) return '';
    return tags!.map((t) => '#$t').join(' ');
  }

  bool get isForPregnancy {
    if (targetAudience == null) return false;
    return targetAudience!.contains('pregnant') ||
        targetAudience!.contains('all');
  }

  bool get isForPostpartum {
    if (targetAudience == null) return false;
    return targetAudience!.contains('postpartum') ||
        targetAudience!.contains('all');
  }
}
