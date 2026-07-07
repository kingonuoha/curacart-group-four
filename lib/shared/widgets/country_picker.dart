import 'package:flutter/material.dart';

import '../../app/app_colors.dart';
import '../../core/services/country_service.dart';

class CountryPicker extends StatefulWidget {
  const CountryPicker({
    super.key,
    this.onSelected,
    this.selectedCode,
  });

  final ValueChanged<CountryInfo>? onSelected;
  final String? selectedCode;

  @override
  State<CountryPicker> createState() => _CountryPickerState();
}

class _CountryPickerState extends State<CountryPicker> {
  final _service = CountryService();
  List<CountryInfo> _countries = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final countries = await _service.fetchAllCountries();
    if (!mounted) return;
    setState(() {
      _countries = countries;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const ListTile(
        leading: CircularProgressIndicator(),
        title: Text('Loading countries...'),
      );
    }

    final selected = _countries.cast<CountryInfo?>().firstWhere(
      (c) => c!.code == widget.selectedCode,
      orElse: () => null,
    );

    return ListTile(
      leading: selected != null
          ? ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Image.network(
                selected.flagUrl,
                width: 32,
                height: 24,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(Icons.flag),
              ),
            )
          : const Icon(Icons.flag, color: AppColors.primary),
      title: Text(
        selected?.name ?? 'Select Country',
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => _showPicker(context),
    );
  }

  void _showPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        builder: (_, scrollController) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Select Country',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: _countries.length,
                itemBuilder: (_, index) {
                  final country = _countries[index];
                  final selected = country.code == widget.selectedCode;
                  return ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Image.network(
                        country.flagUrl,
                        width: 32,
                        height: 24,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(Icons.flag),
                      ),
                    ),
                    title: Text(country.name),
                    trailing:
                        selected ? const Icon(Icons.check_rounded) : null,
                    onTap: () {
                      widget.onSelected?.call(country);
                      Navigator.of(sheetContext).pop();
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
