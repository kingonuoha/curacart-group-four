class QRService {
  static const _baseUrl = 'https://api.qrserver.com/v1/create-qr-code/';

  /// Returns the URL for a QR code image encoding [data].
  static String qrCodeUrl(String data, {int size = 200}) {
    return '$_baseUrl?size=${size}x$size&data=${Uri.encodeComponent(data)}';
  }
}
