import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CategoryScreen extends StatefulWidget {
  final String? selectedCategory;

  const CategoryScreen({super.key, this.selectedCategory});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  List<String> categories = [
    'Dom',
    'Praca',
    'Studia',
    'Auto',
    'Urodziny',
    'Wakacje',
  ];

  late String selectedCategory;

  @override
  void initState() {
    super.initState();

    selectedCategory = widget.selectedCategory ?? 'Dom';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              const SizedBox(height: 18),

              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },

                child: Container(
                  width: 54,
                  height: 54,

                  decoration: BoxDecoration(
                    color: Colors.white,

                    border: Border.all(color: const Color(0xFFE5E5E5)),

                    borderRadius: BorderRadius.circular(16),
                  ),

                  child: const Icon(Icons.arrow_back_ios_new, size: 20),
                ),
              ),

              const SizedBox(height: 34),

              Text(
                'Kategorie',

                style: GoogleFonts.poppins(
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 34),

              Expanded(
                child: GridView.builder(
                  itemCount: categories.length,

                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 2.8,
                  ),

                  itemBuilder: (context, index) {
                    final category = categories[index];

                    final isSelected = selectedCategory == category;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedCategory = category;
                        });
                      },

                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 280),

                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFFF5F278)
                              : Colors.white,

                          border: Border.all(color: Colors.black),

                          borderRadius: BorderRadius.circular(12),
                        ),

                        child: Center(
                          child: Text(
                            category,

                            style: GoogleFonts.poppins(
                              fontSize: 16,

                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 12),

              GestureDetector(
                onTap: () async {
                  final controller = TextEditingController();

                  final result = await showDialog<String>(
                    context: context,

                    builder: (context) {
                      return AlertDialog(
                        title: const Text('Nowa kategoria'),

                        content: TextField(
                          controller: controller,

                          autofocus: true,

                          decoration: const InputDecoration(
                            hintText: 'Nazwa kategorii',
                          ),
                        ),

                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },

                            child: const Text('Anuluj'),
                          ),

                          TextButton(
                            onPressed: () {
                              Navigator.pop(context, controller.text);
                            },

                            child: const Text('Dodaj'),
                          ),
                        ],
                      );
                    },
                  );

                  if (result != null && result.trim().isNotEmpty) {
                    setState(() {
                      categories.add(result.trim());

                      selectedCategory = result.trim();
                    });
                  }
                },

                child: Container(
                  height: 58,

                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFB85FE5)),

                    borderRadius: BorderRadius.circular(14),
                  ),

                  child: Center(
                    child: Text(
                      'Dodaj kategorię +',

                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              GestureDetector(
                onTap: () {
                  Navigator.pop(context, selectedCategory);
                },

                child: Container(
                  height: 70,

                  decoration: BoxDecoration(
                    color: const Color(0xFF8B5CF6),

                    borderRadius: BorderRadius.circular(16),
                  ),

                  child: Center(
                    child: Text(
                      'Wybierz',

                      style: GoogleFonts.poppins(
                        color: Colors.white,

                        fontSize: 22,

                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
