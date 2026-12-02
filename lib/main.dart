import 'package:material_ui/material_ui.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'state/farm_store.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = FarmStore();
  await store.init();
  runApp(SerangkaiApp(store: store));
}

class SerangkaiApp extends StatelessWidget {
  final FarmStore store;
  const SerangkaiApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return MaterialApp(
          title: 'Serangkai Chicken Farm',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(),
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            switchInCurve: Curves.easeOutCubic,
            child: store.user == null
                ? LoginScreen(key: const ValueKey('login'), store: store)
                : MainShell(key: const ValueKey('shell'), store: store),
          ),
        );
      },
    );
  }
}
