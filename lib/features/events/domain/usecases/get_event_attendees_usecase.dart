import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/attendee.dart';
import '../repositories/events_repository.dart';

class GetEventAttendeesUseCase implements UseCase<List<Attendee>, GetEventAttendeesParams> {
  final EventsRepository repository;

  GetEventAttendeesUseCase(this.repository);

  @override
  Future<Either<Failure, List<Attendee>>> call(GetEventAttendeesParams params) async {
    return await repository.getEventAttendees(params.eventId);
  }
}

class GetEventAttendeesParams extends Equatable {
  final int eventId;

  const GetEventAttendeesParams({required this.eventId});

  @override
  List<Object> get props => [eventId];
}
