import 'package:flutter/material.dart';

import '../../app/app_colors.dart';
import '../../core/services/qr_service.dart';

class QRCodeDisplay extends StatelessWidget {
  const QRCodeDisplay({
    super.key,
    required this.data,
    this.size = 200,
    this.label,
  });

  final String data;
  final double size;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final url = QRService.qrCodeUrl(data, size: size.round());
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.network(
            url,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.qr_code_2_rounded, size: 64),
            ),
            loadingBuilder: (_, child, progress) {
              if (progress == null) return child;
              return Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(child: CircularProgressIndicator()),
              );
            },
          ),
        ),
        if (label != null) ...[
          const SizedBox(height: 12),
          Text(label!, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ],
    );
  }
}
