import 'dart:js_interop';

@JS('_playCitizenNotification')
external void _playCitizenNotificationJs(JSString title, JSString body);

void playCitizenNotificationSoundImpl({String? title, String? body}) {
  try {
    _playCitizenNotificationJs((title ?? '').toJS, (body ?? '').toJS);
  } catch (_) {}
}
