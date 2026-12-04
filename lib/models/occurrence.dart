import 'package:latlong2/latlong.dart';
class OccurrenceComment {
  final String id;
  final String author;
  final String role;
  final String text;
  final String time;
  int likes;
  bool isLiked;

  OccurrenceComment({
    required this.id,
    required this.author,
    required this.role,
    required this.text,
    required this.time,
    this.likes = 0,
    this.isLiked = false,
  });
}

class TimelineStep {
  final String title;
  final String time;
  final String subtitle;
  final bool isCompleted;
  final bool isCurrent;

  TimelineStep({
    required this.title,
    required this.time,
    required this.subtitle,
    this.isCompleted = false,
    this.isCurrent = false,
  });
}

class Occurrence {
  final String id;
  final String protocol;
  final String title;
  final String description;
  final String category;
  final String address;
  final double mapX; // 0.0 to 1.0 (relative canvas position for interactive map)
  final double mapY; // 0.0 to 1.0
  final String timeAgo;
  final String status; // 'Em análise', 'Em andamento', 'Resolvido'
  int supportsCount;
  bool isSupportedByMe;
  final String authorName;
  final bool isAnonymous;
  final int photoCount;
  final String? imageType; // 'pothole', 'lighting', 'trash', 'water'
  final String estimatedResolution;
  final List<TimelineStep> timeline;
  final List<OccurrenceComment> comments;
  final double? latitude;
  final double? longitude;

  Occurrence({
    this.latitude,
    this.longitude,
    required this.id,
    required this.protocol,
    required this.title,
    required this.description,
    required this.category,
    required this.address,
    required this.mapX,
    required this.mapY,
    required this.timeAgo,
    required this.status,
    required this.supportsCount,
    this.isSupportedByMe = false,
    required this.authorName,
    this.isAnonymous = false,
    this.photoCount = 1,
    this.imageType,
    this.estimatedResolution = 'Até 48 horas úteis',
    required this.timeline,
    required this.comments,
  });

  /// Posição geográfica: real se disponível; senão aproximada a partir do mapX/mapY (dados de exemplo)
  /// em torno de [ref] (~2 km de lado).
  LatLng positionAround(LatLng ref) {
    if (latitude != null && longitude != null) return LatLng(latitude!, longitude!);
    return LatLng(ref.latitude + (0.5 - mapY) * 0.02, ref.longitude + (mapX - 0.5) * 0.02);
  }

  Occurrence copyWith({
    int? supportsCount,
    bool? isSupportedByMe,
    List<OccurrenceComment>? comments,
    String? status,
  }) {
    return Occurrence(
      latitude: latitude,
      longitude: longitude,
      id: id,
      protocol: protocol,
      title: title,
      description: description,
      category: category,
      address: address,
      mapX: mapX,
      mapY: mapY,
      timeAgo: timeAgo,
      status: status ?? this.status,
      supportsCount: supportsCount ?? this.supportsCount,
      isSupportedByMe: isSupportedByMe ?? this.isSupportedByMe,
      authorName: authorName,
      isAnonymous: isAnonymous,
      photoCount: photoCount,
      imageType: imageType,
      estimatedResolution: estimatedResolution,
      timeline: timeline,
      comments: comments ?? this.comments,
    );
  }
}
