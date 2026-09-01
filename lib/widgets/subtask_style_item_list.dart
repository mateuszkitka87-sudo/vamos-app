import 'dart:async';

import 'package:flutter/material.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_spacing.dart';
import 'package:vamos_app/theme/app_text_styles.dart';

/// Fast inline shopping-list composer used on the groceries configure screen.
class SubtaskStyleItemList extends StatefulWidget {
  const SubtaskStyleItemList({
    super.key,
    this.initialItems = const <String>[],
    this.title = 'Lista zakupów',
    this.hintText = 'Wpisz produkt...',
  });

  final List<String> initialItems;
  final String title;
  final String hintText;

  @override
  SubtaskStyleItemListState createState() => SubtaskStyleItemListState();
}

class _ProductLine {
  _ProductLine({String text = ''})
      : controller = TextEditingController(text: text),
        focusNode = FocusNode(),
        rowKey = GlobalKey(),
        lastCommitted = text.trim();

  final TextEditingController controller;
  final FocusNode focusNode;
  final GlobalKey rowKey;
  String lastCommitted;

  String get trimmed => controller.text.trim();

  void dispose() {
    focusNode.dispose();
    controller.dispose();
  }
}

class SubtaskStyleItemListState extends State<SubtaskStyleItemList> {
  final List<_ProductLine> _lines = <_ProductLine>[];
  final List<_ProductLine> _pendingDispose = <_ProductLine>[];

  /// Trailing empty field is shown; Next commits and opens another field.
  bool _composeMode = true;

  /// After compose ends, which committed row is being edited. Null = view mode.
  int? _editingIndex;

  bool _submitLock = false;
  bool _stateDisposed = false;
  double _lastKeyboardInset = 0;
  Timer? _revealDebounce;

  @override
  void initState() {
    super.initState();
    for (final String item in widget.initialItems) {
      final String text = item.trim();
      if (text.isNotEmpty) {
        _lines.add(_createLine(text: text));
      }
    }
    _lines.add(_createLine());
    _composeMode = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_composeMode || _lines.isEmpty) {
        return;
      }
      _lines.last.focusNode.requestFocus();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final double inset = MediaQuery.viewInsetsOf(context).bottom;
    if (inset == _lastKeyboardInset) {
      return;
    }
    _lastKeyboardInset = inset;
    final _ProductLine? focused = _focusedLine();
    if (focused != null) {
      _queueReveal(focused.rowKey);
    }
  }

  @override
  void dispose() {
    _stateDisposed = true;
    _revealDebounce?.cancel();
    for (final _ProductLine line in _lines) {
      line.dispose();
    }
    for (final _ProductLine line in _pendingDispose) {
      line.dispose();
    }
    super.dispose();
  }

  List<String> collectItems() {
    return _lines
        .map((_ProductLine line) => line.trimmed)
        .where((String text) => text.isNotEmpty)
        .toList();
  }

  void syncTo(List<String> target) {
    target
      ..clear()
      ..addAll(collectItems());
  }

  _ProductLine _createLine({String text = ''}) {
    final _ProductLine line = _ProductLine(text: text);
    line.focusNode.addListener(() => _onLineFocusChanged(line));
    return line;
  }

  _ProductLine? _focusedLine() {
    for (final _ProductLine line in _lines) {
      if (line.focusNode.hasFocus) {
        return line;
      }
    }
    return null;
  }

  void _onLineFocusChanged(_ProductLine line) {
    if (!mounted || _stateDisposed) {
      return;
    }
    setState(() {});
    if (line.focusNode.hasFocus) {
      _queueReveal(line.rowKey);
    }
  }

  void _queueReveal(GlobalKey key) {
    if (_stateDisposed) {
      return;
    }
    _revealDebounce?.cancel();
    _revealDebounce = Timer(const Duration(milliseconds: 50), () {
      if (!mounted || _stateDisposed) {
        return;
      }
      _revealIfCovered(key);
    });
  }

  void _revealIfCovered(GlobalKey key) {
    final BuildContext? rowContext = key.currentContext;
    if (rowContext == null || !rowContext.mounted) {
      return;
    }
    final RenderObject? renderObject = rowContext.findRenderObject();
    if (renderObject is! RenderBox ||
        !renderObject.attached ||
        !renderObject.hasSize) {
      return;
    }
    final ScrollableState? scrollable = Scrollable.maybeOf(rowContext);
    if (scrollable == null) {
      return;
    }

    final MediaQueryData media = MediaQuery.of(rowContext);
    final double fieldBottom =
        renderObject.localToGlobal(Offset(0, renderObject.size.height)).dy;
    final double keyboardTop = media.size.height - media.viewInsets.bottom;
    const double gap = 16;
    final double overflow = fieldBottom + gap - keyboardTop;
    if (overflow <= 1) {
      return;
    }

    final ScrollPosition position = scrollable.position;
    if (!position.hasPixels || !position.hasContentDimensions) {
      return;
    }
    final double target = (position.pixels + overflow).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if ((target - position.pixels).abs() <= 1) {
      return;
    }

    position.animateTo(
      target,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
    );
  }

  void _flushPendingDispose() {
    if (_pendingDispose.isEmpty) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_stateDisposed) {
        return;
      }
      for (final _ProductLine line in _pendingDispose) {
        line.dispose();
      }
      _pendingDispose.clear();
    });
  }

  void _submitLine(int index) {
    if (_submitLock || index < 0 || index >= _lines.length) {
      return;
    }
    _submitLock = true;

    final _ProductLine line = _lines[index];
    final String text = line.trimmed;
    final bool isLast = index == _lines.length - 1;

    if (line.controller.text != text) {
      line.controller.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }

    if (_composeMode && isLast) {
      if (text.isEmpty) {
        line.focusNode.requestFocus();
        _unlockSubmit();
        return;
      }
      line.lastCommitted = text;
      final _ProductLine next = _createLine();
      setState(() {
        _lines.add(next);
      });
      // Request focus in this callback so Flutter does not drop the IME
      // after TextInputAction.next (it finalizes with shouldUnfocus: true).
      next.focusNode.requestFocus();
      _queueReveal(next.rowKey);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_composeMode || _lines.isEmpty) {
          return;
        }
        if (!_lines.last.focusNode.hasFocus) {
          _lines.last.focusNode.requestFocus();
        }
        _queueReveal(_lines.last.rowKey);
      });
      _unlockSubmit();
      return;
    }

    if (text.isEmpty) {
      line.controller.value = TextEditingValue(
        text: line.lastCommitted,
        selection: TextSelection.collapsed(offset: line.lastCommitted.length),
      );
    } else {
      line.lastCommitted = text;
    }

    if (_composeMode) {
      final int nextIndex = index + 1;
      if (nextIndex < _lines.length) {
        _lines[nextIndex].focusNode.requestFocus();
        _queueReveal(_lines[nextIndex].rowKey);
      }
      _unlockSubmit();
      return;
    }

    setState(() {
      _editingIndex = null;
    });
    _unlockSubmit();
  }

  void _unlockSubmit() {
    scheduleMicrotask(() {
      _submitLock = false;
    });
  }

  void _completeEditing() {
    FocusManager.instance.primaryFocus?.unfocus();

    final List<_ProductLine> removed = <_ProductLine>[];
    setState(() {
      while (_lines.isNotEmpty && _lines.last.trimmed.isEmpty) {
        removed.add(_lines.removeLast());
      }
      for (final _ProductLine line in _lines) {
        final String text = line.trimmed;
        if (text.isNotEmpty) {
          line.lastCommitted = text;
          if (line.controller.text != text) {
            line.controller.value = TextEditingValue(
              text: text,
              selection: TextSelection.collapsed(offset: text.length),
            );
          }
        }
      }
      _composeMode = false;
      _editingIndex = null;
    });
    _pendingDispose.addAll(removed);
    _flushPendingDispose();
  }

  void _beginEditExisting(int index) {
    if (index < 0 || index >= _lines.length) {
      return;
    }
    setState(() {
      _editingIndex = index;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || index >= _lines.length) {
        return;
      }
      _lines[index].focusNode.requestFocus();
      _queueReveal(_lines[index].rowKey);
    });
  }

  Widget _buildCheckbox() {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: AppColors.primary,
          width: 2,
        ),
      ),
    );
  }

  Widget _buildEditor(_ProductLine line, int index) {
    final bool showCommitCheck =
        line.focusNode.hasFocus && line.trimmed.isNotEmpty;
    return Padding(
      key: line.rowKey,
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildCheckbox(),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: TextField(
              key: ObjectKey(line),
              controller: line.controller,
              focusNode: line.focusNode,
              autofocus: false,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.sentences,
              cursorColor: AppColors.primary,
              style: AppTextStyles.body,
              scrollPadding: EdgeInsets.zero,
              onChanged: (_) => setState(() {}),
              onEditingComplete: () => _submitLine(index),
              onSubmitted: (_) => _submitLine(index),
              decoration: InputDecoration(
                isCollapsed: true,
                isDense: true,
                filled: false,
                fillColor: Colors.transparent,
                contentPadding: EdgeInsets.zero,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: widget.hintText,
                hintStyle: AppTextStyles.subtitle,
              ),
            ),
          ),
          if (showCommitCheck)
            ExcludeFocus(
              child: GestureDetector(
                onTap: () => _submitLine(index),
                behavior: HitTestBehavior.opaque,
                child: const Padding(
                  padding: EdgeInsets.all(AppSpacing.xs),
                  child: Icon(
                    Icons.check,
                    color: AppColors.primary,
                    size: 26,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildViewRow(_ProductLine line, int index) {
    final String text =
        line.trimmed.isNotEmpty ? line.trimmed : line.lastCommitted;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: GestureDetector(
        onTap: () => _beginEditExisting(index),
        behavior: HitTestBehavior.opaque,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildCheckbox(),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(text, style: AppTextStyles.body),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FocusScope(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              GestureDetector(
                onTap: _completeEditing,
                behavior: HitTestBehavior.opaque,
                child: const Padding(
                  padding: EdgeInsets.all(AppSpacing.xs),
                  child: Icon(
                    Icons.check,
                    color: AppColors.primary,
                    size: 26,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          for (int i = 0; i < _lines.length; i++)
            _composeMode || _editingIndex == i
                ? _buildEditor(_lines[i], i)
                : _buildViewRow(_lines[i], i),
        ],
      ),
    );
  }
}
