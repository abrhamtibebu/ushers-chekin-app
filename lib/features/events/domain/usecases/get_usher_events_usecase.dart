import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/event.dart';
import '../repositories/events_repository.dart';

class GetUsherEventsUseCase implements UseCase<List<Event>, NoParams> {
  final EventsRepository repository;

  GetUsherEventsUseCase(this.repository);

  @override
  Future<Either<Failure, List<Event>>> call(NoParams params) async {
    return await repository.getUsherEvents();
  }
}
