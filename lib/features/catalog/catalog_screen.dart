import 'package:flutter/material.dart';

import '../../app/app_colors.dart';
import '../../app/cura_cart_app.dart';
import '../../features/catalog/medicine_details_screen.dart';
import '../../shared/widgets/app_widgets.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, required this.onTabChange});

  final ValueChanged<int> onTabChange;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final search = TextEditingController();
  String categoryId = 'all';
  int _displayLimit = 10;

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final medicines = state.filteredMedicines(search.text, categoryId);
    final displayedMedicines = categoryId == 'all'
        ? medicines.take(_displayLimit).toList()
        : medicines;
    return SafeArea(
      child: Column(
        children: [
          ScreenHeader(
            title: 'Medicines',
            leading: IconButton(
              icon: const Icon(Icons.grid_view_rounded),
              onPressed: () {},
            ),
            trailing: IconButton(
              icon: const Icon(Icons.filter_list_rounded),
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('More local filters are coming next.'),
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
              children: [
                TextField(
                  controller: search,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: AppColors.primary,
                    ),
                    hintText: 'Search medicines...',
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  height: 54,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final category in state.categories)
                        CategoryPill(
                          category: category,
                          selected: category.id == categoryId,
                          onTap: () => setState(() {
                            categoryId = category.id;
                            _displayLimit = 10;
                          }),
                          selectedColor: AppColors.primaryContainer,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                if (medicines.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 80),
                    child: Column(
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: 80,
                          color: AppColors.outline,
                        ),
                        SizedBox(height: 18),
                        Text(
                          'No medicines found',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: displayedMedicines.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.63,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                    itemBuilder: (context, index) {
                      final medicine = displayedMedicines[index];
                      return MedicineCard(
                        medicine: medicine,
                        onTap: () async {
                          final result = await Navigator.of(context).pushNamed(
                            MedicineDetailsScreen.route,
                            arguments: medicine.id,
                          );
                          if (result == 'cart') {
                            widget.onTabChange(2);
                          }
                        },
                        onAdd: () async {
                          await state.addToCart(medicine.id);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '${medicine.name} added to cart.',
                                ),
                              ),
                            );
                          }
                        },
                      );
                    },
                  ),
                  if (categoryId == 'all' && medicines.length > _displayLimit)
                    Padding(
                      padding: const EdgeInsets.only(top: 20),
                      child: PrimaryButton(
                        label:
                            'Show More (${medicines.length - _displayLimit} more)',
                        onPressed: () => setState(
                          () => _displayLimit += 10,
                        ),
                        backgroundColor: AppColors.primaryContainer,
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
