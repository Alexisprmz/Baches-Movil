import 'package:flutter/services.dart';

void playCitizenNotificationSoundImpl({String? title, String? body}) {
  SystemSound.play(SystemSoundType.alert);
}
