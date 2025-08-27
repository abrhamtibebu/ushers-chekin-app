class Event {
  final int id;
  final String name;
  final String? description;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? location;
  final String status;
  final String? imageUrl;
  final int organizerId;
  final List<String>? tasks;
  final double? dailyRate;
  final DateTime? fromDate;
  final DateTime? toDate;
  final bool? accepted;
  final String? rejectedReason;

  const Event({
    required this.id,
    required this.name,
    this.description,
    this.startDate,
    this.endDate,
    this.location,
    required this.status,
    this.imageUrl,
    required this.organizerId,
    this.tasks,
    this.dailyRate,
    this.fromDate,
    this.toDate,
    this.accepted,
    this.rejectedReason,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      startDate: json['start_date'] != null 
          ? DateTime.parse(json['start_date'] as String)
          : null,
      endDate: json['end_date'] != null 
          ? DateTime.parse(json['end_date'] as String)
          : null,
      location: json['location'] as String?,
      status: json['status'] as String,
      imageUrl: json['image_url'] as String?,
      organizerId: json['organizer_id'] as int,
      tasks: json['tasks'] != null 
          ? List<String>.from(json['tasks'] as List)
          : null,
      dailyRate: json['daily_rate']?.toDouble(),
      fromDate: json['from_date'] != null 
          ? DateTime.parse(json['from_date'] as String)
          : null,
      toDate: json['to_date'] != null 
          ? DateTime.parse(json['to_date'] as String)
          : null,
      accepted: json['accepted'] as bool?,
      rejectedReason: json['rejected_reason'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'start_date': startDate?.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'location': location,
      'status': status,
      'image_url': imageUrl,
      'organizer_id': organizerId,
      'tasks': tasks,
      'daily_rate': dailyRate,
      'from_date': fromDate?.toIso8601String(),
      'to_date': toDate?.toIso8601String(),
      'accepted': accepted,
      'rejected_reason': rejectedReason,
    };
  }

  String get formattedDate {
    if (startDate == null) return 'Date TBD';
    return '${startDate!.day}/${startDate!.month}/${startDate!.year}';
  }

  String get formattedTime {
    if (startDate == null) return 'Time TBD';
    return '${startDate!.hour.toString().padLeft(2, '0')}:${startDate!.minute.toString().padLeft(2, '0')}';
  }

  bool get isToday {
    if (startDate == null) return false;
    final today = DateTime.now();
    return startDate!.year == today.year &&
           startDate!.month == today.month &&
           startDate!.day == today.day;
  }

  bool get isUpcoming {
    if (startDate == null) return false;
    return startDate!.isAfter(DateTime.now());
  }

  bool get isActive {
    return status == 'published' || status == 'active';
  }

  @override
  String toString() {
    return 'Event(id: $id, name: $name, location: $location, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Event && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
