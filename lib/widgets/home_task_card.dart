import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vamos_app/models/task_model.dart';
import 'package:vamos_app/models/task_view_mode.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_spacing.dart';
import 'package:vamos_app/theme/support_request_gradients.dart';
import 'package:vamos_app/utils/task_due_date_label.dart';
import 'package:vamos_app/widgets/circle/circle_person_avatar.dart';

/// Premium home task row with Google Calendar–inspired completion delight.
class HomeTaskCard extends StatefulWidget {
  final TaskModel task;
  final bool showAsCompleted;
  final VoidCallback onOpen;
  final VoidCallback? onRequestComplete;
  final VoidCallback? onCompletionVisualDone;
  final VoidCallback? onRestore;
  final ValueChanged<bool>? onFavoriteChanged;

  /// Inner horizontal padding for support content (matches Home list inset).
  final double supportContentInset;

  /// Comfortable vs compact presentation (same component, different metrics).
  final TaskViewMode viewMode;

  /// Subtle ⋮⋮ handle for manual arrange mode. Hidden in the normal list.
  final bool showReorderHandle;

  /// One-shot inherited-gradient highlight after accepting a support offer.
  final bool playAcceptHighlight;

  /// Long press handler (e.g. enter manual reorder mode on Home).
  final VoidCallback? onLongPress;

  const HomeTaskCard({
    super.key,
    required this.task,
    required this.onOpen,
    this.showAsCompleted = false,
    this.onRequestComplete,
    this.onCompletionVisualDone,
    this.onRestore,
    this.onFavoriteChanged,
    this.supportContentInset = 24,
    this.viewMode = TaskViewMode.comfortable,
    this.showReorderHandle = false,
    this.playAcceptHighlight = false,
    this.onLongPress,
  });

  @override
  State<HomeTaskCard> createState() => _HomeTaskCardState();
}

class _HomeTaskCardState extends State<HomeTaskCard>
    with TickerProviderStateMixin {
  static const Color _listDivider = Color(0xFFEAEAEA);
  static const Color _acceptedMetaColor = Color(0xFF4A4458);

  late final AnimationController _fillController;
  late final AnimationController _checkController;
  late final AnimationController _titleController;
  late final AnimationController _confettiController;
  late final AnimationController _exitController;
  late final AnimationController _acceptHighlightController;

  late final Animation<double> _fillProgress;
  late final Animation<double> _checkProgress;
  late final Animation<double> _titleProgress;
  late final Animation<double> _titleOpacity;
  late final Animation<double> _exitOpacity;
  late final Animation<double> _exitScale;

  bool _isCompleting = false;
  bool _showConfetti = false;

  bool get _hideFavorite => widget.showAsCompleted || _isCompleting;

  bool get _isVisuallyCompleted =>
      widget.showAsCompleted || _isCompleting || _fillController.value > 0;

  TaskViewMetrics get _metrics => TaskViewMetrics.of(widget.viewMode);

  int get _acceptedGradientIndex {
    final int stored = widget.task.supportGradientIndex;
    if (stored >= 0 && stored < SupportRequestGradients.palette.length) {
      return stored;
    }
    return SupportRequestGradients.indexForId(
      widget.task.supportPersonId ?? widget.task.supportRequestId,
    );
  }

  LinearGradient get _acceptedAccentGradient =>
      SupportRequestGradients.accentForIndex(_acceptedGradientIndex);

  Color get _acceptedIconColor =>
      SupportRequestGradients.iconColorForIndex(_acceptedGradientIndex);

  @override
  void initState() {
    super.initState();

    _fillController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _checkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 160),
    );
    _titleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 560),
    );
    _exitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _acceptHighlightController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    );

    _fillProgress = CurvedAnimation(
      parent: _fillController,
      curve: Curves.easeOutCubic,
    );
    _checkProgress = CurvedAnimation(
      parent: _checkController,
      curve: Curves.easeOutCubic,
    );
    _titleProgress = CurvedAnimation(
      parent: _titleController,
      curve: Curves.easeOutCubic,
    );
    _titleOpacity = Tween<double>(begin: 1.0, end: 0.65).animate(
      CurvedAnimation(parent: _titleController, curve: Curves.easeOutCubic),
    );
    _exitOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _exitController, curve: Curves.easeOutCubic),
    );
    _exitScale = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(parent: _exitController, curve: Curves.easeOutCubic),
    );

    if (widget.showAsCompleted) {
      _fillController.value = 1;
      _checkController.value = 1;
      _titleController.value = 1;
    }
    if (widget.playAcceptHighlight) {
      _acceptHighlightController.forward();
    }
  }

  @override
  void didUpdateWidget(HomeTaskCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.showAsCompleted && !oldWidget.showAsCompleted) {
      _fillController.value = 1;
      _checkController.value = 1;
      _titleController.value = 1;
    }
    if (widget.playAcceptHighlight && !oldWidget.playAcceptHighlight) {
      _acceptHighlightController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _fillController.dispose();
    _checkController.dispose();
    _titleController.dispose();
    _confettiController.dispose();
    _exitController.dispose();
    _acceptHighlightController.dispose();
    super.dispose();
  }

  void _handleRestoreTap() {
    if (!widget.showAsCompleted) {
      return;
    }
    HapticFeedback.lightImpact();
    widget.onRestore?.call();
  }

  Future<void> _handleCheckboxTap() async {
    if (widget.task.isAvailableSupport) {
      return;
    }
    if (widget.showAsCompleted || _isCompleting) {
      return;
    }

    HapticFeedback.lightImpact();
    setState(() {
      _isCompleting = true;
    });
    widget.onRequestComplete?.call();

    // 1–2. Purple fill
    await _fillController.forward(from: 0);
    if (!mounted) {
      return;
    }

    // 3. White checkmark
    await _checkController.forward(from: 0);
    if (!mounted) {
      return;
    }

    // 4–5. Confetti burst + strikethrough (non-blocking)
    setState(() {
      _showConfetti = true;
    });
    unawaited(_confettiController.forward(from: 0));
    unawaited(_titleController.forward(from: 0));

    // 6. Enjoy the moment (~700 ms) while confetti plays
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) {
      return;
    }

    setState(() {
      _showConfetti = false;
    });

    // 7. Slide into Completed
    await _exitController.forward(from: 0);
    if (!mounted) {
      return;
    }
    widget.onCompletionVisualDone?.call();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.task.isAvailableSupport) {
      return _buildSupportRequestItem();
    }

    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[
        _fillController,
        _checkController,
        _titleController,
        _confettiController,
        _exitController,
        _acceptHighlightController,
      ]),
      builder: (context, _) {
        final double fill = widget.showAsCompleted ? 1.0 : _fillProgress.value;
        final double check =
            widget.showAsCompleted ? 1.0 : _checkProgress.value;
        final double titleProgress =
            widget.showAsCompleted ? 1.0 : _titleProgress.value;
        final double titleOpacity =
            widget.showAsCompleted ? 0.65 : _titleOpacity.value;

        return Opacity(
          opacity: _exitOpacity.value,
          child: Transform.translate(
            offset: Offset(0, _exitController.value * 28),
            child: Transform.scale(
              scale: _exitScale.value,
              alignment: Alignment.center,
              child: Material(
                color: Colors.white,
                child: InkWell(
                  onTap: widget.showReorderHandle ? null : widget.onOpen,
                  onLongPress:
                      widget.showReorderHandle ? null : widget.onLongPress,
                  child: Ink(
                    decoration: _acceptedRowDecoration(
                      1.0 - _acceptHighlightController.value,
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: widget.supportContentInset,
                        vertical: 16,
                      ),
                      child: _buildStandardRow(
                        fill: fill,
                        check: check,
                        titleProgress: titleProgress,
                        titleOpacity: titleOpacity,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Full-width in-flow list row — own height, no Stack/overflow.
  Widget _buildSupportRequestItem() {
    final TaskViewMetrics metrics = _metrics;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: widget.onOpen,
        onLongPress: widget.onOpen,
        child: Ink(
          decoration: BoxDecoration(
            gradient: widget.task.supportGradientIndex >= 0
                ? SupportRequestGradients.forIndex(
                    widget.task.supportGradientIndex,
                  )
                : SupportRequestGradients.forId(
                    widget.task.supportPersonId ??
                        widget.task.supportRequestId,
                  ),
            border: const Border(
              top: BorderSide(color: _listDivider, width: 1),
              bottom: BorderSide(color: _listDivider, width: 1),
            ),
          ),
          child: AnimatedPadding(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            padding: EdgeInsets.symmetric(
              horizontal: widget.supportContentInset,
              vertical: metrics.supportVerticalPadding,
            ),
            child: _buildSupportRow(metrics),
          ),
        ),
      ),
    );
  }

  Widget _buildStandardRow({
    required double fill,
    required double check,
    required double titleProgress,
    required double titleOpacity,
  }) {
    final TaskViewMetrics metrics = _metrics;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showReorderHandle) ...[
          SizedBox(
            width: 20,
            height: metrics.checkboxHitSize,
            child: const Icon(
              Icons.drag_indicator,
              size: 18,
              color: AppColors.subtitle,
            ),
          ),
          const SizedBox(width: 6),
        ],
        SizedBox(
          width: metrics.checkboxHitSize,
          height: metrics.checkboxHitSize,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              if (_showConfetti)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _CheckboxConfettiPainter(
                        progress: _confettiController.value,
                      ),
                    ),
                  ),
                ),
              _CompletionCheckbox(
                fillProgress: fill,
                checkProgress: check,
                size: metrics.checkboxSize,
                accentGradient: widget.task.isAcceptedSupport
                    ? _acceptedAccentGradient
                    : null,
                onTap: widget.showAsCompleted
                    ? (widget.onRestore != null ? _handleRestoreTap : null)
                    : _handleCheckboxTap,
              ),
            ],
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: _maybeAcceptedHelpGradient(
                      child: _AnimatedTitle(
                        title: widget.task.isAcceptedSupport
                            ? widget.task.acceptedHelpDisplayTitle
                            : widget.task.title,
                        progress: titleProgress,
                        opacity: titleOpacity,
                        fontSize: metrics.taskTitleFontSize,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (widget.task.isAcceptedSupport) ...[
                    const SizedBox(width: AppSpacing.sm),
                    SizedBox(
                      width: 36,
                      height: 18,
                      child: Center(
                        child: Icon(
                          Icons.volunteer_activism_rounded,
                          size: 18,
                          color: _acceptedIconColor,
                        ),
                      ),
                    ),
                  ] else if (!_hideFavorite) ...[
                    const SizedBox(width: AppSpacing.sm),
                    _FavoriteStarButton(
                      isFavorite: widget.task.isFavorite,
                      onChanged: widget.onFavoriteChanged,
                    ),
                  ],
                ],
              ),
              SizedBox(height: metrics.rowAfterTitleGap + 2),
              Opacity(
                opacity: _isVisuallyCompleted ? 0.65 : 1,
                child: widget.task.isAcceptedSupport
                    ? _buildAcceptedHelpMetadata()
                    : _buildMetadata(
                        suppressOverdue: _isVisuallyCompleted,
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSupportRow(TaskViewMetrics metrics) {
    final TaskModel task = widget.task;
    final String groupLabel =
        task.supportGroupLabel.isEmpty ? 'Rodzina' : task.supportGroupLabel;
    final TaskDueDateLabel? dueLabel = TaskDueDateLabel.forDate(task.dueDate);
    final String dayText = dueLabel?.text ?? 'Dzisiaj';
    final String timeText = _formatSupportTime(task.dueDate);
    final String metaLine = '$groupLabel • $dayText • $timeText';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pomoc dla:',
                style: GoogleFonts.poppins(
                  fontSize: metrics.supportLabelFontSize,
                  fontWeight: FontWeight.w500,
                  color: AppColors.subtitle,
                ),
              ),
              Text(
                task.supportForPerson,
                style: GoogleFonts.poppins(
                  fontSize: metrics.supportPersonFontSize,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                  height: 1.2,
                ),
              ),
              SizedBox(height: metrics.rowAfterTitleGap + 2),
              Text(
                task.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: metrics.supportTitleFontSize,
                  fontWeight: FontWeight.w500,
                  color: AppColors.text,
                ),
              ),
              SizedBox(height: metrics.rowAfterTitleGap),
              Text(
                metaLine,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: metrics.supportMetaFontSize,
                  fontWeight: FontWeight.w500,
                  color: AppColors.subtitle,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        CirclePersonAvatar(
          personName: task.supportForPerson,
          animal: CirclePersonAvatar.animalFromKey(task.supportAnimal),
          size: metrics.avatarSize,
          enableHero: false,
          softPurpleStyle: true,
        ),
        const SizedBox(width: 4),
        const Icon(
          Icons.chevron_right,
          size: 22,
          color: AppColors.subtitle,
        ),
      ],
    );
  }

  BoxDecoration _acceptedRowDecoration(double highlight) {
    const Border divider = Border(
      bottom: BorderSide(color: _listDivider, width: 1),
    );
    if (!widget.playAcceptHighlight || highlight <= 0.01) {
      return const BoxDecoration(
        color: Colors.white,
        border: divider,
      );
    }
    final LinearGradient source = SupportRequestGradients.forIndex(
      _acceptedGradientIndex,
    );
    return BoxDecoration(
      gradient: LinearGradient(
        begin: source.begin,
        end: source.end,
        colors: source.colors
            .map(
              (Color color) => Color.lerp(
                Colors.white,
                color,
                highlight * 0.72,
              )!,
            )
            .toList(growable: false),
      ),
      border: divider,
    );
  }

  Widget _maybeAcceptedHelpGradient({required Widget child}) {
    if (!widget.task.isAcceptedSupport) {
      return child;
    }
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (Rect bounds) {
        final double span = math.min(bounds.width, 220);
        return _acceptedAccentGradient.createShader(
          Rect.fromLTWH(0, 0, span, bounds.height),
        );
      },
      child: child,
    );
  }

  Widget _buildAcceptedHelpMetadata() {
    final String groupLabel = widget.task.supportGroupLabel.isEmpty
        ? 'Rodzina'
        : widget.task.supportGroupLabel;
    final TaskDueDateLabel? dueLabel = TaskDueDateLabel.forDate(
      widget.task.dueDate,
      suppressOverdue: _isVisuallyCompleted,
    );
    final String dayText = dueLabel?.text ?? 'Dzisiaj';
    final String timeText = _formatSupportTime(widget.task.dueDate);
    return Text(
      '$groupLabel • $dayText • $timeText',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: GoogleFonts.poppins(
        fontSize: 12,
        height: 1.2,
        fontWeight: FontWeight.w600,
        color: _acceptedMetaColor,
      ),
    );
  }

  static String _formatSupportTime(DateTime? dueDate) {
    if (dueDate == null) {
      return '17:00';
    }
    final String hour = dueDate.hour.toString().padLeft(2, '0');
    final String minute = dueDate.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Widget _buildMetadata({required bool suppressOverdue}) {
    final TaskDueDateLabel? dueLabel = TaskDueDateLabel.forDate(
      widget.task.dueDate,
      suppressOverdue: suppressOverdue,
    );
    final List<Widget> items = <Widget>[];

    if (dueLabel != null) {
      items.add(_metadataDueDate(dueLabel));
    }

    if (widget.task.category.trim().isNotEmpty) {
      items.add(_metadataCategory(widget.task.category));
    }

    if (widget.task.hasSubtasks) {
      items.add(
        _metadataSubtasks(
          completed: widget.task.safeCompletedSubtaskCount,
          total: widget.task.totalSubtaskCount,
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        for (int i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 16),
          Flexible(child: items[i]),
        ],
      ],
    );
  }

  Widget _metadataDueDate(TaskDueDateLabel label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label.useCalendarIcon)
          Icon(Icons.calendar_month, size: 14, color: label.color)
        else
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: label.color,
              shape: BoxShape.circle,
            ),
          ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label.text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 12,
              height: 1.2,
              color: label.color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _metadataCategory(String category) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.apps, size: 14, color: AppColors.primary),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            category,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 12,
              height: 1.2,
              color: AppColors.subtitle,
            ),
          ),
        ),
      ],
    );
  }

  Widget _metadataSubtasks({
    required int completed,
    required int total,
  }) {
    final Color color;
    if (completed <= 0) {
      color = AppColors.subtitle;
    } else if (completed >= total) {
      color = AppColors.success;
    } else {
      color = AppColors.primary;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.check_box_outlined, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          '$completed/$total',
          maxLines: 1,
          style: GoogleFonts.poppins(
            fontSize: 12,
            height: 1.2,
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _AnimatedTitle extends StatelessWidget {
  final String title;
  final double progress;
  final double opacity;
  final double fontSize;
  final FontWeight fontWeight;

  const _AnimatedTitle({
    required this.title,
    required this.progress,
    required this.opacity,
    this.fontSize = 17,
    this.fontWeight = FontWeight.w600,
  });

  @override
  Widget build(BuildContext context) {
    final TextStyle baseStyle = GoogleFonts.poppins(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: AppColors.text,
    );

    return Opacity(
      opacity: opacity,
      child: Stack(
        children: [
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: baseStyle,
          ),
          if (progress > 0)
            ClipRect(
              child: Align(
                alignment: Alignment.centerLeft,
                widthFactor: progress.clamp(0.0, 1.0),
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.clip,
                  style: baseStyle.copyWith(
                    decoration: TextDecoration.lineThrough,
                    decorationColor: AppColors.text.withValues(alpha: 0.55),
                    decorationThickness: 1.4,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FavoriteStarButton extends StatefulWidget {
  final bool isFavorite;
  final ValueChanged<bool>? onChanged;

  const _FavoriteStarButton({
    required this.isFavorite,
    this.onChanged,
  });

  @override
  State<_FavoriteStarButton> createState() => _FavoriteStarButtonState();
}

class _FavoriteStarButtonState extends State<_FavoriteStarButton>
    with TickerProviderStateMixin {
  static const Color _favoriteColor = Color(0xFFFF9F0A);
  static const Color _outlineColor = Color(0xFFFFB340);

  late bool _isFavorite;
  late final AnimationController _scaleController;
  late final AnimationController _fillController;
  late final AnimationController _sparkleController;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.isFavorite;

    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scale = TweenSequence<double>(<TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.0, end: 1.2)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.2, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
    ]).animate(_scaleController);

    _fillController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      value: _isFavorite ? 1 : 0,
    );

    _sparkleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
  }

  @override
  void didUpdateWidget(covariant _FavoriteStarButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Already matching after a local tap — keep in-flight animations.
    if (widget.isFavorite == _isFavorite) {
      return;
    }
    _isFavorite = widget.isFavorite;
    _fillController.value = _isFavorite ? 1 : 0;
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _fillController.dispose();
    _sparkleController.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.onChanged == null) {
      return;
    }

    HapticFeedback.selectionClick();
    final bool next = !_isFavorite;
    setState(() {
      _isFavorite = next;
    });

    if (next) {
      _fillController.forward(from: 0);
      _sparkleController.forward(from: 0);
    } else {
      _fillController.reverse(from: 1);
      _sparkleController.stop();
      _sparkleController.value = 0;
    }
    _scaleController.forward(from: 0);

    widget.onChanged!(next);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 36,
        height: 36,
        child: AnimatedBuilder(
          animation: Listenable.merge(<Listenable>[
            _scaleController,
            _fillController,
            _sparkleController,
          ]),
          builder: (context, _) {
            final double fill = _fillController.value;
            final Color color = Color.lerp(
                  _outlineColor,
                  _favoriteColor,
                  fill,
                ) ??
                _favoriteColor;

            return Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                if (_sparkleController.value > 0)
                  CustomPaint(
                    size: const Size(36, 36),
                    painter: _StarSparklePainter(
                      progress: _sparkleController.value,
                    ),
                  ),
                Transform.scale(
                  scale: _scale.value,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(
                        Icons.star_border_rounded,
                        size: 24,
                        color: color.withValues(alpha: 1 - fill),
                      ),
                      Opacity(
                        opacity: fill,
                        child: Icon(
                          Icons.star_rounded,
                          size: 24,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StarSparklePainter extends CustomPainter {
  final double progress;

  static const List<_StarSparkle> _sparkles = <_StarSparkle>[
    _StarSparkle(angle: -0.55, distance: 11, size: 2.2),
    _StarSparkle(angle: 0.85, distance: 12, size: 1.8),
    _StarSparkle(angle: 2.35, distance: 10.5, size: 2.0),
  ];

  const _StarSparklePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) {
      return;
    }

    final Offset center = Offset(size.width / 2, size.height / 2);
    // Fade in quickly, then out — elegant, not playful.
    final double fade = progress < 0.35
        ? (progress / 0.35)
        : (1 - ((progress - 0.35) / 0.65));
    final double opacity = fade.clamp(0.0, 1.0) * 0.7;
    final double travel = Curves.easeOut.transform(progress);

    final Paint paint = Paint()..style = PaintingStyle.fill;

    for (final _StarSparkle sparkle in _sparkles) {
      final double radius = sparkle.distance * (0.55 + travel * 0.55);
      final Offset pos = Offset(
        center.dx + math.cos(sparkle.angle) * radius,
        center.dy + math.sin(sparkle.angle) * radius,
      );
      paint.color = const Color(0xFFFFB340).withValues(alpha: opacity);
      canvas.drawCircle(pos, sparkle.size * (1 - progress * 0.35), paint);
    }
  }

  @override
  bool shouldRepaint(_StarSparklePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _StarSparkle {
  final double angle;
  final double distance;
  final double size;

  const _StarSparkle({
    required this.angle,
    required this.distance,
    required this.size,
  });
}

class _CompletionCheckbox extends StatelessWidget {
  final double fillProgress;
  final double checkProgress;
  final double size;
  final LinearGradient? accentGradient;
  final VoidCallback? onTap;

  const _CompletionCheckbox({
    required this.fillProgress,
    required this.checkProgress,
    this.size = 26,
    this.accentGradient,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final double checkT = checkProgress.clamp(0.0, 1.0);
    final double iconSize = size * 0.62;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size(size, size),
              painter: _CheckboxPainter(
                fillProgress: fillProgress,
                accentGradient: accentGradient,
              ),
            ),
            // Material checkmark — appears after purple fill.
            Opacity(
              opacity: checkT,
              child: Transform.scale(
                scale: 0.82 + (checkT * 0.18),
                child: Icon(
                  Icons.check_rounded,
                  size: iconSize,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckboxPainter extends CustomPainter {
  final double fillProgress;
  final LinearGradient? accentGradient;

  _CheckboxPainter({
    required this.fillProgress,
    this.accentGradient,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final RRect rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(1, 1, size.width - 2, size.height - 2),
      const Radius.circular(7),
    );

    final bool hasFill = fillProgress > 0.01;
    final Rect shaderRect = Offset.zero & size;
    final Shader? accentShader = accentGradient?.createShader(shaderRect);

    final Paint borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    if (accentShader != null) {
      borderPaint.shader = accentShader;
    } else {
      borderPaint.color = hasFill ? AppColors.primary : Colors.black;
    }

    if (!hasFill) {
      canvas.drawRRect(rrect, borderPaint);
      return;
    }

    final Paint fillPaint = Paint()..style = PaintingStyle.fill;
    if (accentShader != null) {
      fillPaint
        ..shader = accentShader
        ..color = Colors.white.withValues(
          alpha: fillProgress.clamp(0.0, 1.0),
        );
    } else {
      fillPaint.color = AppColors.primary.withValues(
        alpha: fillProgress.clamp(0.0, 1.0),
      );
    }
    canvas.drawRRect(rrect, fillPaint);
    canvas.drawRRect(rrect, borderPaint);
  }

  @override
  bool shouldRepaint(_CheckboxPainter oldDelegate) =>
      oldDelegate.fillProgress != fillProgress ||
      oldDelegate.accentGradient != accentGradient;
}

class _ConfettiParticle {
  final double angle;
  final double distance;
  final double size;
  final double rotation;
  final Color color;
  final bool isCircle;
  final double delay;

  const _ConfettiParticle({
    required this.angle,
    required this.distance,
    required this.size,
    required this.rotation,
    required this.color,
    required this.isCircle,
    required this.delay,
  });
}

class _CheckboxConfettiPainter extends CustomPainter {
  final double progress;

  static const List<Color> _colors = <Color>[
    Color(0xFF4285F4), // Google Blue
    Color(0xFF34A853), // Google Green
    Color(0xFFFBBC05), // Google Yellow
    Color(0xFFEA4335), // Google Red
  ];

  static final List<_ConfettiParticle> _particles = _buildParticles();

  _CheckboxConfettiPainter({required this.progress});

  static List<_ConfettiParticle> _buildParticles() {
    final math.Random random = math.Random(42);
    return List<_ConfettiParticle>.generate(16, (int index) {
      final double angle = (index / 16) * math.pi * 2 + random.nextDouble() * 0.35;
      return _ConfettiParticle(
        angle: angle,
        distance: 18 + random.nextDouble() * 16,
        size: 2.2 + random.nextDouble() * 2.4,
        rotation: random.nextDouble() * math.pi,
        color: _colors[index % _colors.length],
        isCircle: index.isEven,
        delay: random.nextDouble() * 0.12,
      );
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) {
      return;
    }

    final Offset center = Offset(size.width / 2, size.height / 2);

    for (final _ConfettiParticle particle in _particles) {
      final double local = ((progress - particle.delay) / (1 - particle.delay))
          .clamp(0.0, 1.0);
      if (local <= 0) {
        continue;
      }

      final double ease = Curves.easeOutCubic.transform(local);
      final double fade = (1 - local).clamp(0.0, 1.0);
      final double radius = particle.distance * ease;
      final Offset pos = Offset(
        center.dx + math.cos(particle.angle) * radius,
        center.dy + math.sin(particle.angle) * radius,
      );

      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(particle.rotation + local * 1.8);

      final Paint paint = Paint()
        ..color = particle.color.withValues(alpha: fade * 0.95)
        ..style = PaintingStyle.fill;

      if (particle.isCircle) {
        canvas.drawCircle(Offset.zero, particle.size / 2, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: particle.size * 1.35,
              height: particle.size * 0.7,
            ),
            const Radius.circular(1),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_CheckboxConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
