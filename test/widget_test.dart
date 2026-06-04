import 'package:flutter_test/flutter_test.dart';
import 'package:terrasync/main.dart';

void main() {
  testWidgets('TerraSync app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const TerraSyncApp());
    await tester.pump();
  });
}
