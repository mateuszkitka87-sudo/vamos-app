import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vamos_app/theme/app_colors.dart';

/// Horizontally scrollable Home category chips with Material 3 motion.
///
/// The full bar scrolls together: Favorites, All, user categories, and +.
class HomeCategoryBar extends StatefulWidget {
  final List<String> categories;
  final bool showFavoritesOnly;
  final String? selectedCategory;
  final VoidCallback onSelectFavorites;
  final VoidCallback onSelectAll;
  final ValueChanged<String> onSelectCategory;
  final Future<void> Function() onAddCategory;
  final ValueChanged<String> onDeleteCategory;

  const HomeCategoryBar({
    super.key,
    required this.categories,
    required this.showFavoritesOnly,
    required this.selectedCategory,
    required this.onSelectFavorites,
    required this.onSelectAll,
    required this.onSelectCategory,
    required this.onAddCategory,
    required this.onDeleteCategory,
  });

  @override
  State<HomeCategoryBar> createState() => _HomeCategoryBarState();
}

class _HomeCategoryBarState extends State<HomeCategoryBar> {
  static const Duration chipDuration = Duration(milliseconds: 200);
  static const Curve chipCurve = Curves.easeOutCubic;
  static const Color _selectedAccent = Color(0xFFB85FE5);
  static const Color _idleGrey = Color(0xFF8A8A8A);
  static const Color _idleBorder = Color(0xFFEAEAEA);

  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  bool get _allSelected =>
      !widget.showFavoritesOnly && widget.selectedCategory == null;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ListView(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        children: [
          _FilterChip(
            selected: widget.showFavoritesOnly,
            square: true,
            selectedIcon: Icons.star,
            unselectedIcon: Icons.star_border,
            onTap: widget.onSelectFavorites,
          ),
          const SizedBox(width: 10),
          _FilterChip(
            selected: _allSelected,
            label: 'Wszystkie',
            onTap: widget.onSelectAll,
          ),
          for (final String category in widget.categories) ...[
            const SizedBox(width: 10),
            _FilterChip(
              key: ValueKey<String>('cat-$category'),
              selected: !widget.showFavoritesOnly &&
                  widget.selectedCategory == category,
              label: category,
              onTap: () => widget.onSelectCategory(category),
              onLongPress: () => widget.onDeleteCategory(category),
            ),
          ],
          const SizedBox(width: 10),
          _PlusChip(onTap: widget.onAddCategory),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final String? label;
  final IconData? selectedIcon;
  final IconData? unselectedIcon;
  final bool square;

  const _FilterChip({
    super.key,
    required this.selected,
    required this.onTap,
    this.onLongPress,
    this.label,
    this.selectedIcon,
    this.unselectedIcon,
    this.square = false,
  });

  @override
  Widget build(BuildContext context) {
    const Color accent = _HomeCategoryBarState._selectedAccent;
    const Color idleGrey = _HomeCategoryBarState._idleGrey;
    const Color idleBorder = _HomeCategoryBarState._idleBorder;

    final Color borderColor =
        selected ? accent : (square ? Colors.black : idleBorder);
    final Color backgroundColor =
        selected ? accent.withValues(alpha: 0.08) : Colors.white;
    final Color contentColor =
        selected ? accent : (square ? Colors.black : idleGrey);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: _HomeCategoryBarState.chipDuration,
          curve: _HomeCategoryBarState.chipCurve,
          width: square ? 42 : null,
          height: 42,
          padding: square
              ? EdgeInsets.zero
              : const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: backgroundColor,
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(10),
          ),
          child: TweenAnimationBuilder<Color?>(
            duration: _HomeCategoryBarState.chipDuration,
            curve: _HomeCategoryBarState.chipCurve,
            tween: ColorTween(end: contentColor),
            builder: (context, color, _) {
              final Color resolved = color ?? contentColor;
              if (label != null) {
                return Text(
                  label!,
                  style: GoogleFonts.poppins(
                    color: resolved,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                );
              }
              return Icon(
                selected ? selectedIcon : unselectedIcon,
                size: 22,
                color: resolved,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PlusChip extends StatefulWidget {
  final Future<void> Function() onTap;

  const _PlusChip({required this.onTap});

  @override
  State<_PlusChip> createState() => _PlusChipState();
}

class _PlusChipState extends State<_PlusChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scale = TweenSequence<double>(<TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1, end: 0.94)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 0.94, end: 1)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    HapticFeedback.selectionClick();
    await _controller.forward(from: 0);
    await widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _handleTap,
          borderRadius: BorderRadius.circular(10),
          child: const SizedBox(
            width: 36,
            height: 42,
            child: Icon(Icons.add, size: 26, color: AppColors.text),
          ),
        ),
      ),
    );
  }
}
