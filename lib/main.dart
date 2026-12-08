import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/theme/app_theme.dart';
import 'core/state/app_state.dart';
import 'core/router/app_router.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  final appState = AppState();

  runApp(NewsDoBairroApp(appState: appState));
}

class NewsDoBairroApp extends StatefulWidget {
  final AppState appState;

  const NewsDoBairroApp({super.key, required this.appState});

  @override
  State<NewsDoBairroApp> createState() => _NewsDoBairroAppState();
}

class _NewsDoBairroAppState extends State<NewsDoBairroApp> {
  late final _router = createRouter(widget.appState);

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'News do Bairro',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: _router,
    );
  }
}
