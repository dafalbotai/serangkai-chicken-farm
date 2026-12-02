import 'package:material_ui/material_ui.dart';
import '../state/farm_store.dart';
import '../theme/app_theme.dart';
import '../widgets/lucide_icons.dart';
import '../widgets/tutorial_overlay.dart';
import 'account_screen.dart';
import 'feed_screen.dart';
import 'home_screen.dart';
import 'record_screen.dart';
import 'reminder_history_screen.dart';

class MainShell extends StatelessWidget {
  final FarmStore store;
  const MainShell({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(key: const ValueKey('home'), store: store),
      RecordScreen(key: const ValueKey('record'), store: store),
      FeedScreen(key: const ValueKey('feed'), store: store),
      ReminderHistoryScreen(key: const ValueKey('reminder'), store: store),
      AccountScreen(key: const ValueKey('account'), store: store),
    ];

    return Stack(
      children: [
        WarmGradientScaffoldBg(
          child: Scaffold(
            body: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.03, 0),
                          end: Offset.zero,
                        ).animate(anim),
                        child: child,
                      ),
                    ),
                    child: pages[store.currentTab],
                  ),
                ),
              ),
            ),
            bottomNavigationBar: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.outline)),
              ),
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              child: SafeArea(
                top: false,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _navItem(0, LucideGlyph.home, 'Beranda'),
                    _navItem(1, LucideGlyph.clipboardList, 'Catat'),
                    _navItem(2, LucideGlyph.scale, 'Pakan'),
                    _navItem(3, LucideGlyph.bellRing, 'Pengingat'),
                    _navItem(4, LucideGlyph.user, 'Akun'),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (!store.hasSeenTutorial) TutorialOverlay(store: store),
      ],
    );
  }

  Widget _navItem(int idx, LucideGlyph glyph, String label) {
    final active = store.currentTab == idx;
    return GestureDetector(
      onTap: () => store.setTab(idx),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(horizontal: active ? 16 : 10, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppLucideIcon(
              glyph,
              size: 20,
              color: active ? Colors.white : AppColors.muted,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                color: active ? Colors.white : AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
