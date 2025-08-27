import 'package:equatable/equatable.dart';

class Event extends Equatable {
  final int id;
  final String name;
  final DateTime date;
  final String location;
  final String status;
  final String? image;
  final List<String> tasks;
  final double? dailyRate;
  final DateTime? fromDate;
  final DateTime? toDate;
  final bool? accepted;
  final String? rejectedReason;

  const Event({
    required this.id,
    required this.name,
    required this.date,
    required this.location,
    required this.status,
    this.image,
    this.tasks = const [],
    this.dailyRate,
    this.fromDate,
    this.toDate,
    this.accepted,
    this.rejectedReason,
  });

  bool get isActive => status == 'active' || status == 'ongoing';
  bool get isAccepted => accepted == true;
  bool get isPending => accepted == null;
  bool get isRejected => accepted == false;

  @override
  List<Object?> get props => [
        id,
        name,
        date,
        location,
        status,
        image,
        tasks,
        dailyRate,
        fromDate,
        toDate,
        accepted,
        rejectedReason,
      ];

  @override
  String toString() {
    return 'Event(id: $id, name: $name, date: $date, status: $status)';
  }
}
