import 'package:flutter/material.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_radius.dart';
import 'package:vamos_app/theme/app_spacing.dart';
import 'package:vamos_app/theme/app_text_styles.dart';

/// Inline editable list used for subtasks and shopping-list items.
///
/// Each row owns its own [TextEditingController] and [FocusNode], created in
/// [initState] or [_addRow] and disposed only in [dispose] or [_removeAt].
/// The controllers/focusNodes lists are never rebuilt during the widget
/// lifetime, which prevents "used after being disposed" errors.
class InlineSubtaskListEditor extends StatefulWidget {
  const InlineSubtaskListEditor({
    super.key,
    this.initialItems = const <String>[],
    this.addLabel = 'Dodaj podzadanie',
    this.hintText = 'Wpisz podzadanie',
    this.scrollController,
    this.startWithEmptyRow = false,
  });

  final List<String> initialItems;
  final String addLabel;
  final String hintText;
  final ScrollController? scrollController;

  /// When true an empty editable row is added on init so the user can start
  /// typing immediately without tapping "Dodaj …" first.
  final bool startWithEmptyRow;

  @override
  InlineSubtaskListEditorState createState() => InlineSubtaskListEditorState();
}

class InlineSubtaskListEditorState extends State<InlineSubtaskListEditor> {
  final List<TextEditingController> _controllers = <TextEditingController>[];
  final List<FocusNode> _focusNodes = <FocusNode>[];
  bool _addAnimation = false;

  @override
  void initState() {
    super.initState();
    for (final String item in widget.initialItems) {
      _appendRow(initialText: item, requestFocus: false);
    }
    if (widget.startWithEmptyRow && _controllers.isEmpty) {
      _appendRow(requestFocus: true);
    }
  }

  @override
  void dispose() {
    for (final TextEditingController c in _controllers) {
      c.dispose();
    }
    for (final FocusNode f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------------

  List<String> collectItems() {
    return _controllers
        .map((TextEditingController c) => c.text.trim())
        .where((String v) => v.isNotEmpty)
        .toList();
  }

  void syncTo(List<String> target) {
    target
      ..clear()
      ..addAll(collectItems());
  }

  // ---------------------------------------------------------------------------
  // Row management
  // ---------------------------------------------------------------------------

  void _appendRow({String initialText = '', bool requestFocus = false}) {
    final TextEditingController controller =
        TextEditingController(text: initialText);
    final FocusNode focusNode = FocusNode();
    _controllers.add(controller);
    _focusNodes.add(focusNode);
    if (requestFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _focusNodes.isNotEmpty) {
          focusNode.requestFocus();
        }
      });
    }
  }

  Future<void> _addRow() async {
    setState(() {
      _appendRow(requestFocus: true);
      _addAnimation = true;
    });

    await Future<void>.delayed(const Duration(milliseconds: 220));

    if (!mounted) return;
    setState(() => _addAnimation = false);

    _ensureLastRowVisible();
  }

  void _removeAt(int index) {
    if (index < 0 || index >= _controllers.length) return;
    final TextEditingController c = _controllers.removeAt(index);
    final FocusNode f = _focusNodes.removeAt(index);
    c.dispose();
    f.dispose();
    setState(() {});
  }

  /// Called when the user presses Next/Done on the keyboard.
  void _onFieldSubmitted(int index, String value) {
    if (value.trim().isEmpty) {
      // Empty submit on the last row → just unfocus (keyboard "Gotowe").
      if (index == _controllers.length - 1) {
        _focusNodes[index].unfocus();
      }
      return;
    }
    // If this was the last row, add a new one.
    if (index == _controllers.length - 1) {
      setState(() {
        _appendRow(requestFocus: true);
      });
      _ensureLastRowVisible();
    } else {
      // Move focus to next existing row.
      _focusNodes[index + 1].requestFocus();
    }
  }

  void _ensureLastRowVisible() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _focusNodes.isEmpty) return;
      final BuildContext? ctx = _focusNodes.last.context;
      if (ctx != null && ctx.mounted) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < _controllers.length; i++)
          Padding(
            key: ObjectKey(_focusNodes[i]),
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(AppRadius.input),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controllers[i],
                      focusNode: _focusNodes[i],
                      textInputAction: (i == _controllers.length - 1)
                          ? TextInputAction.next
                          : TextInputAction.next,
                      textCapitalization: TextCapitalization.sentences,
                      cursorColor: AppColors.primary,
                      style: AppTextStyles.body,
                      onSubmitted: (String v) => _onFieldSubmitted(i, v),
                      decoration: InputDecoration(
                        hintText: widget.hintText,
                        hintStyle: AppTextStyles.subtitle,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        isCollapsed: true,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _removeAt(i),
                    child: const Padding(
                      padding: EdgeInsets.only(left: AppSpacing.sm),
                      child: Icon(
                        Icons.close,
                        color: AppColors.subtitle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        GestureDetector(
          onTap: _addRow,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            width: double.infinity,
            height: AppSpacing.actionCardHeight,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
            ),
            decoration: BoxDecoration(
              color: _addAnimation
                  ? AppColors.primary.withValues(alpha: 0.08)
                  : AppColors.primaryLight,
              borderRadius: BorderRadius.circular(AppRadius.input),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.addLabel,
                  style: AppTextStyles.subtitle,
                ),
                const Icon(
                  Icons.add,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
