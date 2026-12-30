import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snek/feedback/feedback_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'rapid cues are throttled and lifecycle suspension suppresses feedback',
    () {
      final service = FeedbackService.instance;
      service.haptics = false;
      service.sound = false;
      final received = <Cue>[];
      service.onCue = received.add;
      service.play(Cue.turn);
      service.play(Cue.turn);
      expect(received, [Cue.turn]);
      service.suspend(true);
      service.play(Cue.eat);
      expect(received, [Cue.turn]);
      service.suspend(false);
      service.play(Cue.eat);
      expect(received, [Cue.turn, Cue.eat]);
      service.onCue = null;
    },
  );
  test('feedback switches persist independently', () async {
    SharedPreferences.setMockInitialValues({});
    final service = FeedbackService.instance;
    service.sound = false;
    service.music = true;
    service.haptics = false;
    service.toggle('music');
    await Future<void>.delayed(Duration.zero);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('snek.music'), false);
    expect(service.sound, false);
    expect(service.haptics, false);
  });
}
