import 'package:flutter/material.dart';

import '../../app/app_colors.dart';
import '../../core/models/app_models.dart';
import '../../core/services/pexels_service.dart';
import '../../core/utils/currency_formatter.dart';

IconData iconFor(String name) {
  return switch (name) {
    'apps' => Icons.apps_rounded,
    'pill' => Icons.medication_rounded,
    'medication_liquid' => Icons.medication_liquid_rounded,
    'vaccines' => Icons.vaccines_rounded,
    'clean_hands' => Icons.clean_hands_rounded,
    'air' => Icons.air_rounded,
    'healing' => Icons.healing_rounded,
    'science' => Icons.science_rounded,
    _ => Icons.local_pharmacy_rounded,
  };
}

class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 72, this.inverted = false});

  final double size;
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final background = inverted
        ? AppColors.onPrimary
        : AppColors.primaryContainer;
    final foreground = inverted
        ? AppColors.primaryContainer
        : AppColors.onPrimary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.22),
      ),
      // Medical cross formed by a vertical bar and a horizontal bar
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Vertical bar
          Container(
            width: size * 0.18,
            height: size * 0.66,
            decoration: BoxDecoration(
              color: foreground,
              borderRadius: BorderRadius.circular(size * 0.05),
            ),
          ),
          // Horizontal bar
          Container(
            width: size * 0.56,
            height: size * 0.18,
            decoration: BoxDecoration(
              color: foreground,
              borderRadius: BorderRadius.circular(size * 0.05),
            ),
          ),
        ],
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.backgroundColor,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  // Optional background color override for buttons like primaryContainer
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final child = icon == null
        ? Text(label)
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20),
              const SizedBox(width: 10),
              Text(label),
            ],
          );
    final style = backgroundColor != null
        ? ElevatedButton.styleFrom(backgroundColor: backgroundColor)
        : null;
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(onPressed: onPressed, style: style, child: child),
    );
  }
}

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscureText = false,
    this.keyboardType,
    this.suffix,
    this.height,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? suffix;
  // Configurable height for auth screens (e.g., 52px per design)
  final double? height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: AppColors.outline),
          suffixIcon: suffix,
        ),
      ),
    );
  }
}

class ScreenHeader extends StatelessWidget implements PreferredSizeWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.trailing,
    this.leading,
    this.brand = false,
  });

  final String title;
  final Widget? trailing;
  final Widget? leading;
  final bool brand;

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: 72,
      leading: leading,
      title: Text(
        title,
        style: TextStyle(
          fontWeight: brand ? FontWeight.w800 : FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
      actions: [
        if (trailing != null)
          Padding(padding: const EdgeInsets.only(right: 12), child: trailing!),
      ],
    );
  }
}

class CategoryPill extends StatelessWidget {
  const CategoryPill({
    super.key,
    required this.category,
    required this.selected,
    required this.onTap,
    this.selectedColor,
  });

  final Category category;
  final bool selected;
  final VoidCallback onTap;
  // Configurable selected color; defaults to primary for backward compatibility
  final Color? selectedColor;

  @override
  Widget build(BuildContext context) {
    final effectiveSelectedColor = selectedColor ?? AppColors.primary;
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: ChoiceChip(
        selected: selected,
        onSelected: (_) => onTap(),
        avatar: Icon(
          iconFor(category.icon),
          size: 18,
          color: selected ? AppColors.onPrimary : AppColors.primary,
        ),
        label: Text(category.name),
        labelStyle: TextStyle(
          color: selected ? AppColors.onPrimary : AppColors.primary,
          fontWeight: FontWeight.w700,
        ),
        selectedColor: effectiveSelectedColor,
        backgroundColor: AppColors.surfaceContainerLowest,
        side: BorderSide(
          color: selected ? effectiveSelectedColor : AppColors.primary,
        ),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      ),
    );
  }
}

class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onChanged,
  });

  final int quantity;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: quantity <= 1 ? null : () => onChanged(quantity - 1),
            icon: const Icon(Icons.remove_rounded),
          ),
          SizedBox(
            width: 28,
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
          ),
          IconButton(
            onPressed: quantity >= 10 ? null : () => onChanged(quantity + 1),
            icon: const Icon(Icons.add_rounded, color: AppColors.onPrimary),
            style: IconButton.styleFrom(backgroundColor: AppColors.secondary),
          ),
        ],
      ),
    );
  }
}

class MedicineImageTile extends StatefulWidget {
  const MedicineImageTile({
    super.key,
    required this.medicine,
    this.imageUrl,
    this.height = 150,
  });

  final Medicine medicine;
  final String? imageUrl;
  final double height;

  @override
  State<MedicineImageTile> createState() => _MedicineImageTileState();
}

class _MedicineImageTileState extends State<MedicineImageTile> {
  static final Map<String, String> _pexelsCache = {};
  String? _fetchedUrl;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _fetchIfNeeded();
  }

  Future<void> _fetchIfNeeded() async {
    final existing = widget.imageUrl ?? widget.medicine.imageUrl;
    if (existing != null) return;

    final name = widget.medicine.name;
    if (_pexelsCache.containsKey(name)) {
      setState(() => _fetchedUrl = _pexelsCache[name]);
      return;
    }

    if (_loading) return;
    _loading = true;

    final pexels = PexelsService();
    final url = await pexels.searchImage(name);
    if (url != null) {
      _pexelsCache[name] = url;
    }
    if (mounted) setState(() => _fetchedUrl = url);
  }

  @override
  Widget build(BuildContext context) {
    final displayUrl = widget.imageUrl ?? widget.medicine.imageUrl ?? _fetchedUrl;
    return Container(
      height: widget.height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          if (displayUrl != null)
            Image.network(
              displayUrl,
              height: widget.height,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _buildFallback(),
              loadingBuilder: (_, child, progress) {
                if (progress == null) return child;
                return _buildFallback();
              },
            )
          else
            _buildFallback(),
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.inversePrimary,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                widget.medicine.category,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFallback() {
    return Container(
      height: widget.height,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.surfaceContainerLow,
            AppColors.surfaceContainerHighest,
          ],
        ),
      ),
      child: Center(
        child: Icon(
          iconFor(widget.medicine.icon),
          size: widget.height * 0.42,
          color: AppColors.primaryContainer,
        ),
      ),
    );
  }
}

class MedicineCard extends StatelessWidget {
  const MedicineCard({
    super.key,
    required this.medicine,
    required this.onTap,
    required this.onAdd,
  });

  final Medicine medicine;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MedicineImageTile(medicine: medicine, height: 120),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    medicine.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${medicine.form} - ${medicine.packSize}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          formatNaira(medicine.price),
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      IconButton.filled(
                        onPressed: onAdd,
                        icon: const Icon(Icons.add_rounded),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.secondary,
                          foregroundColor: AppColors.onSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BottomNav extends StatelessWidget {
  const BottomNav({
    super.key,
    required this.index,
    required this.cartCount,
    required this.onTap,
  });

  final int index;
  final int cartCount;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF1A1A2E) : AppColors.surfaceContainerLowest;
    final selectedBg = isDark ? const Color(0xFF2D2D4E) : AppColors.secondaryContainer;
    final selectedFg = isDark ? Colors.white : AppColors.onSecondaryContainer;
    final unselectedFg = isDark ? const Color(0xFF9E9EB8) : AppColors.onSurfaceVariant;
    final items = [
      (Icons.home_rounded, 'Home'),
      (Icons.medical_services_rounded, 'Catalog'),
      (Icons.shopping_cart_rounded, 'Cart'),
      (Icons.person_rounded, 'Profile'),
    ];
    return Container(
      height: 84,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : AppColors.shadow,
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (var i = 0; i < items.length; i++)
            InkWell(
              onTap: () => onTap(i),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                width: 76,
                padding: const EdgeInsets.symmetric(vertical: 7),
                decoration: BoxDecoration(
                  color: i == index
                      ? selectedBg
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Icon(
                          items[i].$1,
                          color: i == index
                              ? selectedFg
                              : unselectedFg,
                        ),
                        if (i == 2 && cartCount > 0)
                          Positioned(
                            right: -10,
                            top: -8,
                            child: CircleAvatar(
                              radius: 8,
                              backgroundColor: AppColors.error,
                              child: Text(
                                '$cartCount',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    Text(
                      items[i].$2,
                      style: TextStyle(
                        fontSize: 12,
                        color: i == index
                            ? selectedFg
                            : unselectedFg,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
