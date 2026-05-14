import 'package:flutter_test/flutter_test.dart';
import 'package:schedulab/main.dart';

void main() {
  testWidgets('Schedulab shows the home screen', (tester) async {
    await tester.pumpWidget(const SchedulabApp());
    await tester.pump();

    expect(find.text('Schedulab'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Jadwal'), findsOneWidget);
    expect(find.text('Pengaturan'), findsOneWidget);
  });
}
