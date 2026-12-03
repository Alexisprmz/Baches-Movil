import 'notification_sound_stub.dart'
    if (dart.library.js_interop) 'notification_sound_web.dart';

void playCitizenNotificationSound({String? title, String? body}) {
  playCitizenNotificationSoundImpl(title: title, body: body);
}
