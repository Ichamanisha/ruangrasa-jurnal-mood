import 'package:flutter_test/flutter_test.dart';
import 'package:ruangrasa_jurnal_mood/main.dart';

void main() {
  testWidgets('Jurnal Mood Harian renders properly', (WidgetTester tester) async {
    await tester.pumpWidget(const RuangRasaApp());
    expect(find.text('Jurnal Mood Harian'), findsOneWidget);
  });
}