import 'package:flutter/material.dart';

import '../../app/app_colors.dart';
import '../../app/cura_cart_app.dart';
import '../../core/models/app_models.dart';
import '../../core/services/dictionary_service.dart';
import '../../core/services/pexels_service.dart';
import '../../core/services/qr_service.dart';
import '../../core/services/rxnorm_service.dart';
import '../../core/utils/currency_formatter.dart';
import '../../shared/widgets/app_widgets.dart';

class MedicineDetailsScreen extends StatefulWidget {
  const MedicineDetailsScreen({super.key, required this.medicineId});

  static const route = '/medicine-details';

  final String medicineId;

  @override
  State<MedicineDetailsScreen> createState() => _MedicineDetailsScreenState();
}

class _MedicineDetailsScreenState extends State<MedicineDetailsScreen> {
  int quantity = 1;
  String? _pexelsImageUrl;
  bool _isLoadingDefinition = true;
  DictionaryResult? _definition;
  bool _definitionError = false;
  bool _isLoadingRxNorm = true;
  RxNormResult? _rxNormResult;
  bool _rxNormError = false;
  bool _loaded = false;

  String _baseName(Medicine medicine) {
    return medicine.name.split(RegExp(r'\s+\d')).first.trim();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      _loadData();
    }
  }

  Future<void> _loadData() async {
    final state = AppStateScope.of(context);
    final medicine = state.medicineById(widget.medicineId);

    final calls = <Future<void>>[
      _fetchPexels(medicine),
      _fetchDefinition(medicine),
      _fetchRxNorm(medicine),
    ];

    await Future.wait(calls);
  }

  Future<void> _fetchPexels(Medicine medicine) async {
    if (medicine.imageUrl != null) return;
    final pexels = PexelsService();
    final url = await pexels.searchImage(medicine.name);
    if (mounted) setState(() => _pexelsImageUrl = url);
  }

  Future<void> _fetchDefinition(Medicine medicine) async {
    final dict = DictionaryService();
    try {
      final def = await dict.fetchDefinition(_baseName(medicine));
      if (mounted) {
        setState(() {
          _definition = def;
          _isLoadingDefinition = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _definitionError = true;
          _isLoadingDefinition = false;
        });
      }
    }
  }

  Future<void> _fetchRxNorm(Medicine medicine) async {
    final rx = RxNormService();
    try {
      final result = await rx.fetchDrug(_baseName(medicine));
      if (mounted) {
        setState(() {
          _rxNormResult = result;
          _isLoadingRxNorm = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _rxNormError = true;
          _isLoadingRxNorm = false;
        });
      }
    }
  }

  void _showQRCode(BuildContext context, Medicine medicine) {
    final qrUrl = QRService.qrCodeUrl(medicine.name);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(medicine.name),
        content: Image.network(
          qrUrl,
          height: 250,
          width: 250,
          errorBuilder: (_, __, ___) => const Text('Failed to load QR code'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final medicine = state.medicineById(widget.medicineId);
    final subtotal = medicine.price * quantity;
    return Scaffold(
      appBar: ScreenHeader(
        title: 'Medicine Details',
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        trailing: Stack(
          children: [
            IconButton(
              icon: const Icon(Icons.shopping_cart_rounded),
              onPressed: () => Navigator.of(context).pop('cart'),
            ),
            if (state.cartCount > 0)
              const Positioned(
                right: 10,
                top: 10,
                child: CircleAvatar(
                  radius: 5,
                  backgroundColor: AppColors.error,
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        decoration: const BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 18,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Text('Subtotal', style: TextStyle(fontSize: 18)),
                const Spacer(),
                Text(
                  formatNaira(subtotal),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            PrimaryButton(
              label: 'Add to Cart',
              icon: Icons.shopping_bag_outlined,
              onPressed: () async {
                await state.addToCart(medicine.id, quantity: quantity);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${medicine.name} added to cart.')),
                );
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  AspectRatio(
                    aspectRatio: 1,
                    child: MedicineImageTile(
                      medicine: medicine,
                      imageUrl: _pexelsImageUrl,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Wrap(
                    spacing: 12,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceDim,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          medicine.category.toUpperCase(),
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.secondary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          medicine.stockStatus,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    medicine.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${medicine.manufacturer} - ${medicine.packSize}',
                    style: const TextStyle(
                      fontSize: 18,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 34),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total Price',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      formatNaira(subtotal),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  const Text(
                    'Quantity',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  QuantityStepper(
                    quantity: quantity,
                    onChanged: (value) => setState(() => quantity = value),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 34),
          const Divider(),
          const SizedBox(height: 28),
          const Text(
            'About this medicine',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          Text(
            medicine.description,
            style: const TextStyle(
              fontSize: 18,
              height: 1.45,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'Dosage',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.schedule_rounded, color: AppColors.primary),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    medicine.dosage,
                    style: const TextStyle(fontSize: 17, height: 1.45),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          if (_isLoadingDefinition)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_definition != null) ...[
            const Text(
              'Medical Definition',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),
            if (_definition!.phonetic.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  _definition!.phonetic,
                  style: const TextStyle(
                    fontSize: 18,
                    fontStyle: FontStyle.italic,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
            if (_definition!.partOfSpeech.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    _definition!.partOfSpeech,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSecondaryContainer,
                    ),
                  ),
                ),
              ),
            ..._definition!.definitions.map(
              (def) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(fontSize: 18)),
                    Expanded(
                      child: Text(
                        def,
                        style: const TextStyle(
                          fontSize: 18,
                          height: 1.45,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
          ],
          if (_isLoadingRxNorm)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_rxNormResult != null && !_rxNormResult!.isEmpty) ...[
            const Text(
              'Clinical Information',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),
            ..._rxNormResult!.drugs.map(
              (drug) => Container(
                padding: const EdgeInsets.all(18),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.medical_information, color: AppColors.primary),
                        const SizedBox(width: 10),
                        Text(
                          drug.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _infoRow('RXCUI', drug.rxcui),
                    if (drug.synonym.isNotEmpty)
                      _infoRow('Synonym', drug.synonym),
                    if (drug.tty.isNotEmpty)
                      _infoRow('Type', drug.tty),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
          ],
          const SizedBox(height: 8),
          PrimaryButton(
            label: 'Generate QR Code',
            icon: Icons.qr_code_rounded,
            onPressed: () => _showQRCode(context, medicine),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}
