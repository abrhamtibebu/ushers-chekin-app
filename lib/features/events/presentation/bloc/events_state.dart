import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/event.dart';
import '../../domain/entities/attendee.dart';

part 'events_state.freezed.dart';

@freezed
class EventsState with _$EventsState {
  const factory EventsState.initial() = EventsInitial;
  const factory EventsState.loading() = EventsLoading;
  const factory EventsState.loaded({
    required List<Event> events,
    Event? selectedEvent,
    List<Attendee>? attendees,
  }) = EventsLoaded;
  const factory EventsState.error({required String message}) = EventsError;
}
