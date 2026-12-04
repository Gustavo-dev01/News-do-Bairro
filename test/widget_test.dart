import 'package:flutter_test/flutter_test.dart';
import 'package:news_do_bairro/core/state/app_state.dart';
import 'package:news_do_bairro/main.dart';

void main() {
  testWidgets('News do Bairro app smoke test', (WidgetTester tester) async {
    final appState = AppState();
    await tester.pumpWidget(NewsDoBairroApp(appState: appState));
    await tester.pumpAndSettle();

    expect(find.text('Relatos do Bairro'), findsOneWidget);
  });
}
