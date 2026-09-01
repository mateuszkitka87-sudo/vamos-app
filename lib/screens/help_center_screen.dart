import 'package:flutter/material.dart';
import 'package:vamos_app/data/help_request_store.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_radius.dart';
import 'package:vamos_app/theme/app_shadows.dart';
import 'package:vamos_app/theme/app_spacing.dart';
import 'package:vamos_app/theme/app_text_styles.dart';

/// Dedicated Pomoc center for Circle support requests (UI only).
class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({super.key});

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  static const Duration _segmentDuration = Duration(milliseconds: 200);
  static const double _backButtonSize = 46;

  final HelpRequestStore _store = HelpRequestStore.shared;

  /// 0 = Oczekujące, 1 = Pomagam, 2 = Historia
  int _selectedSegment = 0;

  @override
  void initState() {
    super.initState();
    _store.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChanged);
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.xl),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: _backButtonSize,
                  height: _backButtonSize,
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    boxShadow: AppShadows.sm,
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new,
                    size: 18,
                    color: AppColors.text,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Text(
                'Pomoc',
                style: AppTextStyles.title,
              ),
              const SizedBox(height: AppSpacing.xxl),
              _HelpSegmentedControl(
                selectedIndex: _selectedSegment,
                duration: _segmentDuration,
                onChanged: (index) {
                  if (index == _selectedSegment) {
                    return;
                  }
                  setState(() => _selectedSegment = index);
                },
              ),
              const SizedBox(height: AppSpacing.xxl),
              Expanded(
                child: AnimatedSwitcher(
                  duration: _segmentDuration,
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: _buildSegmentBody(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSegmentBody() {
    switch (_selectedSegment) {
      case 0:
        return _HelpRequestList(
          key: const ValueKey<String>('pending'),
          requests: _store.pending,
          emptyLabel: 'Brak oczekujących próśb.',
          trailingBuilder: (HelpRequest request) => TextButton(
            onPressed: () => _store.accept(request.id),
            child: Text(
              'Przyjmij',
              style: AppTextStyles.body.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        );
      case 1:
        return _HelpRequestList(
          key: const ValueKey<String>('helping'),
          requests: _store.helping,
          emptyLabel: 'Nie pomagasz jeszcze w żadnej prośbie.',
          subtitleBuilder: (HelpRequest request) {
            final String helper = request.helperName ?? 'Ty';
            if (request.forPerson == 'Tata') {
              return '$helper pomaga Tacie';
            }
            return '$helper pomaga • ${request.forPerson}';
          },
          trailingBuilder: (HelpRequest request) => TextButton(
            onPressed: () => _store.complete(request.id),
            child: Text(
              'Ukończ',
              style: AppTextStyles.body.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        );
      default:
        return _HelpRequestList(
          key: const ValueKey<String>('history'),
          requests: _store.history,
          emptyLabel: 'Historia pomocy jest pusta.',
          subtitleBuilder: (HelpRequest request) {
            final String helper = request.helperName ?? 'Ktoś';
            return '$helper pomógł • ${request.forPerson}';
          },
        );
    }
  }
}

class _HelpSegmentedControl extends StatelessWidget {
  final int selectedIndex;
  final Duration duration;
  final ValueChanged<int> onChanged;

  const _HelpSegmentedControl({
    required this.selectedIndex,
    required this.duration,
    required this.onChanged,
  });

  static const List<String> _labels = <String>[
    'Oczekujące',
    'Pomagam',
    'Historia',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double segmentWidth = constraints.maxWidth / 3;
          final Alignment alignment = switch (selectedIndex) {
            0 => Alignment.centerLeft,
            1 => Alignment.center,
            _ => Alignment.centerRight,
          };

          return Stack(
            children: [
              AnimatedAlign(
                duration: duration,
                curve: Curves.easeInOutCubic,
                alignment: alignment,
                child: Container(
                  width: segmentWidth,
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                    boxShadow: AppShadows.sm,
                  ),
                ),
              ),
              Row(
                children: [
                  for (int i = 0; i < _labels.length; i++)
                    Expanded(
                      child: _HelpSegmentLabel(
                        label: _labels[i],
                        selected: selectedIndex == i,
                        onTap: () => onChanged(i),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HelpSegmentLabel extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _HelpSegmentLabel({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOutCubic,
            style: AppTextStyles.body.copyWith(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? AppColors.primary : AppColors.subtitle,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                softWrap: false,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HelpRequestList extends StatelessWidget {
  final List<HelpRequest> requests;
  final String emptyLabel;
  final String Function(HelpRequest request)? subtitleBuilder;
  final Widget Function(HelpRequest request)? trailingBuilder;

  const _HelpRequestList({
    super.key,
    required this.requests,
    required this.emptyLabel,
    this.subtitleBuilder,
    this.trailingBuilder,
  });

  @override
  Widget build(BuildContext context) {
    if (requests.isEmpty) {
      return Center(
        child: Text(
          emptyLabel,
          textAlign: TextAlign.center,
          style: AppTextStyles.subtitle,
        ),
      );
    }

    return ListView.separated(
      itemCount: requests.length,
      separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        final HelpRequest request = requests[index];
        final String subtitle = subtitleBuilder?.call(request) ??
            'Dla: ${request.forPerson}';

        return Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: AppColors.border),
            boxShadow: AppShadows.sm,
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                ),
                child: const Icon(
                  Icons.volunteer_activism_outlined,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.title,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      subtitle,
                      style: AppTextStyles.subtitle.copyWith(fontSize: 13),
                    ),
                  ],
                ),
              ),
              if (trailingBuilder != null) trailingBuilder!(request),
            ],
          ),
        );
      },
    );
  }
}
