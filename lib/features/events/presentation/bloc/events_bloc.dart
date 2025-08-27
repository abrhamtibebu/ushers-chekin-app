import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/get_usher_events_usecase.dart';
import '../../domain/usecases/get_event_attendees_usecase.dart';
import 'events_event.dart';
import 'events_state.dart';

class EventsBloc extends Bloc<EventsEvent, EventsState> {
  final GetUsherEventsUseCase getUsherEventsUseCase;
  final GetEventAttendeesUseCase getEventAttendeesUseCase;

  EventsBloc({
    required this.getUsherEventsUseCase,
    required this.getEventAttendeesUseCase,
  }) : super(const EventsState.initial()) {
    on<LoadUsherEvents>(_onLoadUsherEvents);
    on<LoadEventAttendees>(_onLoadEventAttendees);
    on<RefreshEvents>(_onRefreshEvents);
    on<SelectEvent>(_onSelectEvent);
  }

  Future<void> _onLoadUsherEvents(
    LoadUsherEvents event,
    Emitter<EventsState> emit,
  ) async {
    emit(const EventsState.loading());

    final result = await getUsherEventsUseCase(const NoParams());

    result.fold(
      (failure) => emit(EventsState.error(message: failure.message)),
      (events) => emit(EventsState.loaded(events: events)),
    );
  }

  Future<void> _onLoadEventAttendees(
    LoadEventAttendees event,
    Emitter<EventsState> emit,
  ) async {
    // Keep current state while loading attendees
    final currentState = state;
    if (currentState is EventsLoaded) {
      emit(currentState.copyWith(attendees: null)); // Clear previous attendees
    }

    final result = await getEventAttendeesUseCase(
      GetEventAttendeesParams(eventId: event.eventId),
    );

    result.fold(
      (failure) {
        if (currentState is EventsLoaded) {
          emit(currentState.copyWith(attendees: []));
        } else {
          emit(EventsState.error(message: failure.message));
        }
      },
      (attendees) {
        if (currentState is EventsLoaded) {
          emit(currentState.copyWith(attendees: attendees));
        } else {
          // This shouldn't happen, but handle gracefully
          emit(EventsState.loaded(events: [], attendees: attendees));
        }
      },
    );
  }

  Future<void> _onRefreshEvents(
    RefreshEvents event,
    Emitter<EventsState> emit,
  ) async {
    // Don't show loading state for refresh, just reload data
    final result = await getUsherEventsUseCase(const NoParams());

    result.fold(
      (failure) {
        // Keep current events on failure, but show error
        final currentState = state;
        if (currentState is EventsLoaded) {
          // Could show a toast or snackbar instead of changing state
          emit(EventsState.error(message: failure.message));
        } else {
          emit(EventsState.error(message: failure.message));
        }
      },
      (events) {
        final currentState = state;
        if (currentState is EventsLoaded) {
          emit(currentState.copyWith(events: events));
        } else {
          emit(EventsState.loaded(events: events));
        }
      },
    );
  }

  Future<void> _onSelectEvent(
    SelectEvent event,
    Emitter<EventsState> emit,
  ) async {
    final currentState = state;
    if (currentState is EventsLoaded) {
      final selectedEvent = currentState.events.firstWhere(
        (e) => e.id == event.eventId,
        orElse: () => currentState.events.first,
      );
      emit(currentState.copyWith(selectedEvent: selectedEvent, attendees: null));
      
      // Auto-load attendees for selected event
      add(LoadEventAttendees(eventId: event.eventId));
    }
  }
}
