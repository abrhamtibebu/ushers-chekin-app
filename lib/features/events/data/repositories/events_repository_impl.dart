import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/event.dart';
import '../../domain/entities/attendee.dart';
import '../../domain/repositories/events_repository.dart';
import '../datasources/events_remote_data_source.dart';
import '../datasources/events_local_data_source.dart';

class EventsRepositoryImpl implements EventsRepository {
  final EventsRemoteDataSource remoteDataSource;
  final EventsLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  EventsRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<Event>>> getUsherEvents() async {
    if (await networkInfo.isConnected) {
      try {
        final eventModels = await remoteDataSource.getUsherEvents();
        await localDataSource.cacheUsherEvents(eventModels);
        return Right(eventModels.map((model) => model.toEntity()).toList());
      } on AppException catch (e) {
        // If remote fails, try to get cached events
        try {
          final cachedEvents = await localDataSource.getCachedUsherEvents();
          if (cachedEvents != null && cachedEvents.isNotEmpty) {
            return Right(cachedEvents.map((model) => model.toEntity()).toList());
          }
        } catch (cacheError) {
          // Ignore cache errors and return the original failure
        }
        return Left(_mapExceptionToFailure(e));
      }
    } else {
      // Offline - get cached events
      try {
        final cachedEvents = await localDataSource.getCachedUsherEvents();
        if (cachedEvents != null && cachedEvents.isNotEmpty) {
          return Right(cachedEvents.map((model) => model.toEntity()).toList());
        }
        return const Left(CacheFailure(message: 'No cached events available'));
      } on AppException catch (e) {
        return Left(_mapExceptionToFailure(e));
      }
    }
  }

  @override
  Future<Either<Failure, List<Attendee>>> getEventAttendees(int eventId) async {
    if (await networkInfo.isConnected) {
      try {
        final attendeeModels = await remoteDataSource.getEventAttendees(eventId);
        await localDataSource.cacheEventAttendees(eventId, attendeeModels);
        return Right(attendeeModels.map((model) => model.toEntity()).toList());
      } on AppException catch (e) {
        // If remote fails, try to get cached attendees
        try {
          final cachedAttendees = await localDataSource.getCachedEventAttendees(eventId);
          if (cachedAttendees != null && cachedAttendees.isNotEmpty) {
            return Right(cachedAttendees.map((model) => model.toEntity()).toList());
          }
        } catch (cacheError) {
          // Ignore cache errors and return the original failure
        }
        return Left(_mapExceptionToFailure(e));
      }
    } else {
      // Offline - get cached attendees
      try {
        final cachedAttendees = await localDataSource.getCachedEventAttendees(eventId);
        if (cachedAttendees != null && cachedAttendees.isNotEmpty) {
          return Right(cachedAttendees.map((model) => model.toEntity()).toList());
        }
        return const Left(CacheFailure(message: 'No cached attendees available'));
      } on AppException catch (e) {
        return Left(_mapExceptionToFailure(e));
      }
    }
  }

  @override
  Future<Either<Failure, Event>> getEventById(int eventId) async {
    // Get event from cached usher events
    try {
      final cachedEvents = await localDataSource.getCachedUsherEvents();
      if (cachedEvents != null) {
        final event = cachedEvents.firstWhere(
          (event) => event.id == eventId,
          orElse: () => throw const NotFoundException(message: 'Event not found'),
        );
        return Right(event.toEntity());
      }
      return const Left(NotFoundFailure(message: 'Event not found'));
    } on AppException catch (e) {
      return Left(_mapExceptionToFailure(e));
    }
  }

  Failure _mapExceptionToFailure(AppException exception) {
    switch (exception.runtimeType) {
      case ServerException:
        return ServerFailure(message: exception.message);
      case NetworkException:
        return NetworkFailure(message: exception.message);
      case CacheException:
        return CacheFailure(message: exception.message);
      case ValidationException:
        return ValidationFailure(message: exception.message);
      case UnauthorizedException:
        return UnauthorizedFailure(message: exception.message);
      case NotFoundException:
        return NotFoundFailure(message: exception.message);
      case ConflictException:
        return ConflictFailure(message: exception.message);
      default:
        return UnknownFailure(message: exception.message);
    }
  }
}
