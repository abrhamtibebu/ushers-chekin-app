import 'package:freezed_annotation/freezed_annotation.dart';

part 'events_event.freezed.dart';

@freezed
class EventsEvent with _$EventsEvent {
  const factory EventsEvent.loadUsherEvents() = LoadUsherEvents;
  const factory EventsEvent.loadEventAttendees({required int eventId}) = LoadEventAttendees;
  const factory EventsEvent.refreshEvents() = RefreshEvents;
  const factory EventsEvent.selectEvent({required int eventId}) = SelectEvent;
}
