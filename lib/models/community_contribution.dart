class CommunityContribution {
  final String id;
  final String imagePath;
  final String prediction;
  final double confidence;
  final String userFeedback; // 'correct', 'incorrect', 'unsure'
  final String? userComment;
  final DateTime timestamp;
  final String? location;
  final bool uploaded;

  CommunityContribution({
    required this.id,
    required this.imagePath,
    required this.prediction,
    required this.confidence,
    required this.userFeedback,
    this.userComment,
    required this.timestamp,
    this.location,
    this.uploaded = false,
  });

  // Para SQLite local
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'imagePath': imagePath,
      'prediction': prediction,
      'confidence': confidence,
      'userFeedback': userFeedback,
      'userComment': userComment,
      'timestamp': timestamp.toIso8601String(),
      'location': location,
      'uploaded': uploaded ? 1 : 0,
    };
  }

  // Para Supabase
  Map<String, dynamic> toSupabase() {
    return {
      'id': id,
      'prediction': prediction,
      'confidence': confidence,
      'user_feedback': userFeedback,
      'user_comment': userComment,
      'timestamp': timestamp.toIso8601String(),
      'location': location,
    };
  }

  factory CommunityContribution.fromMap(Map<String, dynamic> map) {
    return CommunityContribution(
      id: map['id'] as String,
      imagePath: map['imagePath'] as String,
      prediction: map['prediction'] as String,
      confidence: map['confidence'] as double,
      userFeedback: map['userFeedback'] as String,
      userComment: map['userComment'] as String?,
      timestamp: DateTime.parse(map['timestamp'] as String),
      location: map['location'] as String?,
      uploaded: (map['uploaded'] as int) == 1,
    );
  }
}
