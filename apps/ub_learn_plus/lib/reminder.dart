import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'performance.dart';
import 'performance_model.dart';
import 'performance_watch.dart';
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

/// A second message three hours later, if the whole day has no learning at all. It says for how long that has been so.
List<Reminder> inactivityFor(Usage usage, DateTime now) {
  final hour = (usualHour(usage, now) + 3).clamp(11, 21), days = [for (final day in usage.keys) if (secondsOn(usage, DateTime.parse(day)) >= 60) DateTime.parse(day)];
  if (days.isEmpty) return const [];
  final last = days.reduce((a, b) => a.isAfter(b) ? a : b);
  return [for (var day = 0; day < Reminders._days; day++)
    if (DateTime(now.year, now.month, now.day + day, hour) case final at when at.isAfter(now) && secondsOn(usage, at) < 60)
      if (DateTime.utc(at.year, at.month, at.day).difference(DateTime.utc(last.year, last.month, last.day)).inDays case final gap)
        (at: at, text: 'Study activity 0 % today${gap > 1 ? ', $gap days in a row' : ''}. Too busy? 5 minutes are enough to start again.')];
}

/// Shows the reminders of Android and Windows while the app is closed.
class Reminders {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static Future<void> _work = Future.value();
  static bool _ready = false;

  /// Replaces all reminders. A phone that refuses them changes nothing in the app.
  static void Function(List<Reminder> all) plan = _plan;
  static void _plan(List<Reminder> all) => _work = _work.then((_) => _send(all)).catchError((Object _) {});
  /// The messages for days without any learning.
  static void Function(List<Reminder> all) idle = _idle;
  static void _idle(List<Reminder> all) => _work = _work.then((_) => _send(all, first: 110, title: 'You are not studying')).catchError((Object _) {});
  /// Done as soon as everything so far was handed to the system.
  static Future<void> get settled => _work;
  static Future<void> _prepare() async {
    if (_ready) return;
    await _plugin.initialize(settings: const InitializationSettings(android: AndroidInitializationSettings('ic_learn'),
        windows: WindowsInitializationSettings(appName: 'Copilot', appUserModelId: 'Copilot.UBLearnPlus.Windows', guid: '5d0c6f0e-8a43-4b7f-9c55-2f6f0e1b7a94', groupName: 'copilot')),
      onDidReceiveNotificationResponse: (one) => _tapped(one.payload, one.actionId));
    // A tap on a message can also have started the app.
    final start = await _plugin.getNotificationAppLaunchDetails();
    if (start?.didNotificationLaunchApp ?? false) _tapped(start!.notificationResponse?.payload, start.notificationResponse?.actionId);
    // Android asks the reader once.
    await _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
    _ready = true;
  }
  static const _days = 7, _timeId = 100;
  static Future<void> _send(List<Reminder> all, {int first = 0, String title = 'Time to learn'}) async {
    await _prepare();
    for (var id = 0; id < _days; id++) { await _plugin.cancel(id: first + id); }
    for (final (id, (:at, :text)) in all.indexed) {
      await _plugin.zonedSchedule(
        id: first + id, title: title, body: text, scheduledDate: tz.TZDateTime.from(at, tz.UTC),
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
    // Windows has no message that stays. It would pop up again every minute, and the time stands in the window anyway.
    if (defaultTargetPlatform == TargetPlatform.windows) return;
    await _prepare();
    final now = DateTime.now(), midnight = DateTime(now.year, now.month, now.day + 1);
    await _plugin.show(id: _timeId, title: 'Learned today', body: spent(seconds ~/ 60 * 60), notificationDetails: NotificationDetails(android: AndroidNotificationDetails(
      'time', 'Time learned today', channelDescription: 'Your learning time in the notification bar',
      importance: Importance.low, priority: Priority.low, ongoing: true, autoCancel: false, onlyAlertOnce: true, showWhen: false, silent: true,
      timeoutAfter: midnight.difference(now).inMilliseconds, requestPromotedOngoing: true, shortCriticalText: shortTime(seconds))));
  }

  /// The messages about the performance.
  static final tapped = ValueNotifier<Tap?>(null);
  static void _tapped(String? payload, String? action) { if (tapOf(payload, action) case final tap?) tapped.value = tap; }
  static const _nowId = 101, _laterId = 102;
  /// Shows a message at once.
  static void Function(Notice message) say = _say;
  static void _say(Notice one) => _work = _work.then((_) async {
    await _prepare();
    await _plugin.show(id: _nowId, title: one.title, body: one.text, payload: _payload(one.slump), notificationDetails: _details(one));
  }).catchError((Object _) {});
  /// Shows a message after the app was closed. Null takes it back.
  static void Function(Notice? message) later = _later;
  static void _later(Notice? one) => _work = _work.then((_) async {
    await _prepare();
    await _plugin.cancel(id: _laterId);
    if (one == null) return;
    await _plugin.zonedSchedule(id: _laterId, title: one.title, body: one.text, payload: _payload(one.slump), scheduledDate: tz.TZDateTime.from(one.at!, tz.UTC),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle, notificationDetails: _details(one));
  }).catchError((Object _) {});
  // The locked screen shows only that there is a message. Android has room for three answers, the others stand in the statistics.
  static NotificationDetails _details(Notice one) => NotificationDetails(android: AndroidNotificationDetails('performance', 'Performance',
    channelDescription: 'When your performance drops or comes back', visibility: NotificationVisibility.private, styleInformation: BigTextStyleInformation(one.text),
    actions: one.slump == null ? null : [for (final help in one.helps) AndroidNotificationAction(help.name, help.title, showsUserInterface: true)]));
}

/// What was tapped: a message about the performance, or one of its answers. The home page takes it.
typedef Tap = ({Slump? slump, Help? help});
String _payload(Slump? one) => ['performance', if (one != null) ...[one.from.toIso8601String(), one.back!.toIso8601String(), '${one.paused}', '${one.before}', '${one.after}']].join(' ');
Tap? tapOf(String? payload, String? action) {
  if (payload == null || !payload.startsWith('performance')) return null;
  final help = Help.values.where((one) => one.name == action).firstOrNull;
  return switch (payload.split(' ')) {
    [_, final from, final back, final paused, final before, final after] => (slump: Slump(DateTime.parse(from), DateTime.parse(back), paused == 'true', int.parse(before), int.parse(after)), help: help),
    _ => (slump: null, help: null),
  };
}

/// The time for the label beside the clock, which has room for seven characters: `59 min` or `1:05 h`.
String shortTime(int seconds) => seconds < 3600 ? '${seconds ~/ 60} min' : '${seconds ~/ 3600}:${'${seconds ~/ 60 % 60}'.padLeft(2, '0')} h';
