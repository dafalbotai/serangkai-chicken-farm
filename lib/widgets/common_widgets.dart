import 'package:material_ui/material_ui.dart';
import '../state/farm_store.dart';
import '../theme/app_theme.dart';
import 'lucide_icons.dart';

/// Header aplikasi seragam gaya Material You dengan logo asli.
class FarmTopHeader extends StatelessWidget {
  final FarmStore store;
  final VoidCallback? onTapProfile;

  const FarmTopHeader({
    super.key,
    required this.store,
    this.onTapProfile,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset(
              'assets/images/app_logo.png',
              width: 42,
              height: 42,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'SERANGKAI FARM',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.dangerContainer,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: const Text(
                        '• AKTIF',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: AppColors.secondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const Text(
                  'Peternak • Pantai Cermin, Solok',
                  style: TextStyle(fontSize: 11, color: AppColors.muted),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: onTapProfile ?? () => store.setTab(4),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: AppColors.surfaceHigh,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: AppLucideIcon(LucideGlyph.user, color: AppColors.primary, size: 19),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SmoothPressCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;

  const SmoothPressCard({super.key, required this.child, this.onTap});

  @override
  State<SmoothPressCard> createState() => _SmoothPressCardState();
}

class _SmoothPressCardState extends State<SmoothPressCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.onTap == null ? null : (_) => setState(() => _pressed = true),
      onTapUp: widget.onTap == null ? null : (_) => setState(() => _pressed = false),
      onTapCancel: widget.onTap == null ? null : () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
