import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/event.dart';
import '../entities/attendee.dart';

abstract class EventsRepository {
  Future<Either<Failure, List<Event>>> getUsherEvents();
  Future<Either<Failure, List<Attendee>>> getEventAttendees(int eventId);
  Future<Either<Failure, Event>> getEventById(int eventId);
}
