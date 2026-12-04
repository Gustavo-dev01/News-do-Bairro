import 'package:flutter_test/flutter_test.dart';
import 'package:news_do_bairro/core/state/app_state.dart';
import 'package:news_do_bairro/main.dart';

void main() {
  testWidgets('News do Bairro app smoke test', (WidgetTester tester) async {
    final appState = AppState();
    await tester.pumpWidget(NewsDoBairroApp(appState: appState));
    await tester.pumpAndSettle();

    // Sem sessão, o app abre na tela de login (e não no feed).
    expect(find.text('Esqueci minha senha'), findsOneWidget);
    expect(find.text('Relatos do Bairro'), findsNothing);

    // A conta de demonstração autentica corretamente.
    expect(appState.login('morador.central@bairro.com', '12345678'), isTrue);
    expect(appState.isLoggedIn, isTrue);
  });
}
