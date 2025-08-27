import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/event.dart';

part 'event_model.g.dart';

@JsonSerializable()
class EventModel extends Event {
  const EventModel({
    required super.id,
    required super.name,
    required super.date,
    required super.location,
    required super.status,
    super.image,
    super.tasks,
    super.dailyRate,
    super.fromDate,
    super.toDate,
    super.accepted,
    super.rejectedReason,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id'] as int,
      name: json['name'] as String,
      date: DateTime.parse(json['date'] as String),
      location: json['location'] as String,
      status: json['status'] as String,
      image: json['image'] as String?,
      tasks: (json['tasks'] as List<dynamic>?)?.cast<String>() ?? [],
      dailyRate: (json['daily_rate'] as num?)?.toDouble(),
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

  Map<String, dynamic> toJson() => _$EventModelToJson(this);

  factory EventModel.fromEntity(Event event) {
    return EventModel(
      id: event.id,
      name: event.name,
      date: event.date,
      location: event.location,
      status: event.status,
      image: event.image,
      tasks: event.tasks,
      dailyRate: event.dailyRate,
      fromDate: event.fromDate,
      toDate: event.toDate,
      accepted: event.accepted,
      rejectedReason: event.rejectedReason,
    );
  }

  Event toEntity() {
    return Event(
      id: id,
      name: name,
      date: date,
      location: location,
      status: status,
      image: image,
      tasks: tasks,
      dailyRate: dailyRate,
      fromDate: fromDate,
      toDate: toDate,
      accepted: accepted,
      rejectedReason: rejectedReason,
    );
  }
}
