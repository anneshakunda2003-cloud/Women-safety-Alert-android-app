class HelpRequest {
  final String id;
  final String description;
  final String userId;
  final String? helperId;
  final String status;
  final DateTime createdAt;
  final double? latitude;
  final double? longitude;
  final double? helperLatitude; // <-- add this
  final double? helperLongitude; // <-- add this

  HelpRequest({
    required this.id,
    required this.description,
    required this.userId,
    this.helperId,
    required this.status,
    required this.createdAt,
    this.latitude,
    this.longitude,
    this.helperLatitude, // <-- add this
    this.helperLongitude, // <-- add this
  });

  factory HelpRequest.fromJson(Map<String, dynamic> json) {
    return HelpRequest(
      id: json['_id'],
      description: json['description'],
      // userId: json['userId'], // ✅ always string now
      // helperId: json['helperId'],
      userId: (json['userId'] is Map && json['userId']['\$oid'] != null)
          ? json['userId']['\$oid']
          : json['userId']?.toString() ?? '',
      helperId: (json['helperId'] is Map && json['helperId']['\$oid'] != null)
          ? json['helperId']['\$oid']
          : json['helperId']?.toString(),

      status: json['status'] ?? 'pending',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      latitude: (json['latitude'] != null) ? json['latitude'].toDouble() : null,
      longitude: (json['longitude'] != null)
          ? json['longitude'].toDouble()
          : null,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'description': description,
      'userId': userId,
      'helperId': helperId,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
