import 'dart:math' as math;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'stats.dart';
import 'usage.dart';

typedef Reminder = ({DateTime at, String text});

/// The hour with the most learning in the last two weeks, but never at night. Without any learning it is 18:00.
int usualHour(Usage usage, DateTime now) {
  final hours = List.filled(24, 0);
  for (final (day, _) in Stats(usage, now).last(14)) {
    for (final (hour, seconds) in Stats(usage, day).hoursOn(day).indexed) { hours[hour] += seconds; }
  }
  final most = hours.reduce(math.max);
  return most == 0 ? 18 : hours.indexOf(most).clamp(8, 21);
}

/// One reminder a day for the next week, at the usual hour. A day on which something was learned needs none.
List<Reminder> remindersFor(Usage usage, DateTime now) {
  final hour = usualHour(usage, now);
  return [for (var day = 0; day < Reminders._days; day++)
    if (DateTime(now.year, now.month, now.day + day, hour) case final at when at.isAfter(now) && secondsOn(usage, at) < 60)
      (at: at, text: '${switch (secondsOn(usage, DateTime(at.year, at.month, at.day - 1))) {
        final seconds when seconds >= 60 => 'Yesterday: ${spent(seconds)}. ', _ => ''}}Start with 5 minutes?')];
}

/// Shows the reminders of Android while the app is closed.
class Reminders {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static Future<void> _work = Future.value();
  static bool _ready = false;

  /// Replaces all reminders. A phone that refuses them changes nothing in the app.
  static void Function(List<Reminder> all) plan = _plan;
  static void _plan(List<Reminder> all) => _work = _work.then((_) => _send(all)).catchError((Object _) {});
  static Future<void> _prepare() async {
    if (_ready) return;
    await _plugin.initialize(settings: const InitializationSettings(android: AndroidInitializationSettings('ic_learn')));
    // Android asks the reader once.
    await _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
    _ready = true;
  }
  static const _days = 7, _timeId = 100;
  static Future<void> _send(List<Reminder> all) async {
    await _prepare();
    for (var id = 0; id < _days; id++) { await _plugin.cancel(id: id); }
    for (final (id, (:at, :text)) in all.indexed) {
      await _plugin.zonedSchedule(
        id: id, title: 'Time to learn', body: text, scheduledDate: tz.TZDateTime.from(at, tz.UTC),
        // A few minutes earlier or later do not matter, so no special permission is needed.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        notificationDetails: const NotificationDetails(android: AndroidNotificationDetails('learn', 'Learning time', channelDescription: 'Once a day at your usual hour')),
      );
    }
  }

  /// Shows the time learned today in the notification bar until midnight. Android 16 can show it as a small label beside the clock.
  static void Function(int seconds) time = _time;
  static void _time(int seconds) => _work = _work.then((_) => _show(seconds)).catchError((Object _) {});
  static Future<void> _show(int seconds) async {
    await _prepare();
    final now = DateTime.now(), midnight = DateTime(now.year, now.month, now.day + 1);
    await _plugin.show(id: _timeId, title: 'Learned today', body: spent(seconds ~/ 60 * 60), notificationDetails: NotificationDetails(android: AndroidNotificationDetails(
      'time', 'Time learned today', channelDescription: 'Your learning time in the notification bar',
      importance: Importance.low, priority: Priority.low, ongoing: true, autoCancel: false, onlyAlertOnce: true, showWhen: false, silent: true,
      timeoutAfter: midnight.difference(now).inMilliseconds, requestPromotedOngoing: true, shortCriticalText: shortTime(seconds))));
  }
}

/// The time for the label beside the clock, which has room for seven characters: `59 min` or `1:05 h`.
String shortTime(int seconds) => seconds < 3600 ? '${seconds ~/ 60} min' : '${seconds ~/ 3600}:${'${seconds ~/ 60 % 60}'.padLeft(2, '0')} h';
