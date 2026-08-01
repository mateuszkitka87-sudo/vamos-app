import 'package:flutter/material.dart';
import 'package:vamos_app/data/category_repository.dart';
import 'package:vamos_app/models/category_model.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_radius.dart';
import 'package:vamos_app/theme/app_shadows.dart';
import 'package:vamos_app/theme/app_spacing.dart';
import 'package:vamos_app/theme/app_text_styles.dart';

/// Add/Edit category picker — always shows the full repository catalog.
class CategoryScreen extends StatefulWidget {
  final String? selectedCategory;
  final CategoryRepository repository;

  const CategoryScreen({
    super.key,
    required this.repository,
    this.selectedCategory,
  });

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  late String selectedCategory;

  @override
  void initState() {
    super.initState();
    selectedCategory = widget.selectedCategory?.trim() ?? '';
    widget.repository.addListener(_onRepositoryChanged);
  }

  @override
  void dispose() {
    widget.repository.removeListener(_onRepositoryChanged);
    super.dispose();
  }

  void _onRepositoryChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  List<CategoryModel> get _categories => widget.repository.getAllCategories();

  @override
  Widget build(BuildContext context) {
    final List<CategoryModel> categories = _categories;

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
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  width: AppSpacing.actionCardHeight,
                  height: AppSpacing.actionCardHeight,
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    boxShadow: AppShadows.sm,
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new,
                    size: 20,
                    color: AppColors.text,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxxl),
              Text(
                'Kategorie',
                style: AppTextStyles.title,
              ),
              const SizedBox(height: AppSpacing.xxxl),
              Expanded(
                child: GridView.builder(
                  itemCount: categories.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: AppSpacing.md,
                    mainAxisSpacing: AppSpacing.md,
                    childAspectRatio: 2.8,
                  ),
                  itemBuilder: (context, index) {
                    final CategoryModel category = categories[index];
                    final bool isSelected = selectedCategory == category.name;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedCategory = category.name;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 280),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primaryLight
                              : AppColors.card,
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.border,
                            width: isSelected ? 1.5 : 1,
                          ),
                          borderRadius: BorderRadius.circular(AppRadius.card),
                          boxShadow: AppShadows.sm,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                category.name,
                                textAlign: TextAlign.center,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.body.copyWith(
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.text,
                                ),
                              ),
                            ),
                            if (isSelected) ...[
                              const SizedBox(width: AppSpacing.xs),
                              const Icon(
                                Icons.check_rounded,
                                size: 18,
                                color: AppColors.primary,
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              GestureDetector(
                onTap: () async {
                  final TextEditingController controller =
                      TextEditingController();

                  final String? result = await showDialog<String>(
                    context: context,
                    barrierColor: Colors.black.withValues(alpha: 0.35),
                    builder: (context) {
                      return Dialog(
                        backgroundColor: Colors.transparent,
                        insetPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xxl,
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.xxl),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(
                              AppRadius.dialog,
                            ),
                            boxShadow: AppShadows.card,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Nowa kategoria',
                                style: AppTextStyles.heading,
                              ),
                              const SizedBox(height: AppSpacing.xl),
                              TextField(
                                controller: controller,
                                autofocus: true,
                                cursorColor: AppColors.primary,
                                style: AppTextStyles.body,
                                decoration: InputDecoration(
                                  hintText: 'Nazwa kategorii',
                                  hintStyle: AppTextStyles.subtitle,
                                  filled: true,
                                  fillColor: AppColors.background,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.lg,
                                    vertical: AppSpacing.lg,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.input,
                                    ),
                                    borderSide: const BorderSide(
                                      color: AppColors.border,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.input,
                                    ),
                                    borderSide: const BorderSide(
                                      color: AppColors.border,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.input,
                                    ),
                                    borderSide: const BorderSide(
                                      color: AppColors.primary,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xxl),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                      },
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: AppColors.text,
                                        minimumSize: const Size(
                                          double.infinity,
                                          AppSpacing.actionCardHeight,
                                        ),
                                        side: const BorderSide(
                                          color: AppColors.border,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            AppRadius.button,
                                          ),
                                        ),
                                        textStyle: AppTextStyles.body.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      child: const Text('Anuluj'),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () {
                                        Navigator.pop(
                                          context,
                                          controller.text,
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.primary,
                                        foregroundColor: AppColors.card,
                                        elevation: 0,
                                        minimumSize: const Size(
                                          double.infinity,
                                          AppSpacing.actionCardHeight,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            AppRadius.button,
                                          ),
                                        ),
                                        textStyle: AppTextStyles.button,
                                      ),
                                      child: const Text('Dodaj'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );

                  controller.dispose();

                  if (result != null && result.trim().isNotEmpty) {
                    final CategoryModel created =
                        widget.repository.add(result.trim());
                    setState(() {
                      selectedCategory = created.name;
                    });
                  }
                },
                child: Container(
                  height: AppSpacing.actionCardHeight,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(AppRadius.input),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Dodaj kategorię',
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
              const SizedBox(height: AppSpacing.lg),
              GestureDetector(
                onTap: () {
                  final String trimmed = selectedCategory.trim();
                  if (trimmed.isEmpty) {
                    Navigator.pop(context);
                    return;
                  }
                  Navigator.pop(context, trimmed);
                },
                child: Container(
                  height: AppSpacing.actionCardHeight,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primary.withValues(alpha: 0.92),
                        AppColors.primaryDark.withValues(alpha: 0.96),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.button),
                    boxShadow: AppShadows.elevated,
                  ),
                  child: Center(
                    child: Text(
                      'Wybierz',
                      style: AppTextStyles.button,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxxl),
            ],
          ),
        ),
      ),
    );
  }
}
