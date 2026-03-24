class PredictionHistory {
  final int? id;
  final String imagePath;
  final String prediction;
  final double confidence;
  final DateTime timestamp;

  PredictionHistory({
    this.id,
    required this.imagePath,
    required this.prediction,
    required this.confidence,
    required this.timestamp,
  });

  // Convert to Map for database insertion
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'imagePath': imagePath,
      'prediction': prediction,
      'confidence': confidence,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  // Create from Map when reading from database
  factory PredictionHistory.fromMap(Map<String, dynamic> map) {
    return PredictionHistory(
      id: map['id'] as int,
      imagePath: map['imagePath'] as String,
      prediction: map['prediction'] as String,
      confidence: map['confidence'] as double,
      timestamp: DateTime.parse(map['timestamp'] as String),
    );
  }
}
