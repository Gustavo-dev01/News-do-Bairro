import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:news_do_bairro/core/state/app_state.dart';
import 'package:news_do_bairro/main.dart';
import 'package:news_do_bairro/shared/widgets/app_bottom_nav.dart';
import 'package:news_do_bairro/shared/widgets/web_top_nav.dart';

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

  testWidgets('Desktop layout shows WebTopNav without phone frame', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final appState = AppState();
    await tester.pumpWidget(NewsDoBairroApp(appState: appState));
    await tester.pumpAndSettle();

    // Sem barra falsa de celular na tela de login.
    expect(find.text('09:41'), findsNothing);
    expect(find.text('Esqueci minha senha'), findsOneWidget);

    // Após autenticar, exibe barra superior web e oculta barra inferior mobile.
    expect(appState.login('morador.central@bairro.com', '12345678'), isTrue);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(WebTopNav), findsOneWidget);
    expect(find.byType(AppBottomNav), findsWidgets);
    // O AppBottomNav fica no subtree mas retorna SizedBox.shrink() (sem itens 'Relatos' dentro dele).
    expect(
      find.descendant(of: find.byType(AppBottomNav), matching: find.text('Relatos')),
      findsNothing,
    );
    expect(find.text('09:41'), findsNothing);
  });

  testWidgets('Mobile layout shows AppBottomNav without WebTopNav or phone frame', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final appState = AppState();
    await tester.pumpWidget(NewsDoBairroApp(appState: appState));
    await tester.pumpAndSettle();

    expect(find.text('09:41'), findsNothing);

    expect(appState.login('morador.central@bairro.com', '12345678'), isTrue);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(WebTopNav), findsNothing);
    expect(
      find.descendant(of: find.byType(AppBottomNav), matching: find.text('Relatos')),
      findsOneWidget,
    );
    expect(find.text('09:41'), findsNothing);
  });
}
