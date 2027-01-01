import 'package:flutter_test/flutter_test.dart';
import 'package:kids_drawing/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('app opens on home with friends and tabs', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const KidsDrawingApp());
    await tester.pump();
    expect(find.text('Kids Drawing'), findsWidgets);
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Draw'), findsWidgets);
    expect(find.text('Designs'), findsWidgets);
    expect(find.text('Games'), findsWidgets);
    expect(find.text('Gallery'), findsWidgets);
    expect(find.text('Noor'), findsWidgets);
    expect(find.text('Zimal'), findsWidgets);
    expect(find.text('Haroon'), findsWidgets);
  });
}
