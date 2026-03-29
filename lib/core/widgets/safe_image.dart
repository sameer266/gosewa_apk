import 'dart:convert';
import 'package:flutter/material.dart';
import 'dart:developer' as developer;
import 'package:gosewabooking/config/constants/api_config.dart';
import 'package:gosewabooking/config/constants/colors.dart';

/// Safe wrapper around different kinds of image payloads:
/// - null / empty -> placeholder
/// - startsWith('http') -> Image.network with loadingBuilder + errorBuilder
/// - data:image/...;base64 -> Image.memory (decoded)
/// - otherwise assume relative path and prefix ApiConfig.baseUrl
class SafeImage extends StatelessWidget {
  final String? image;
  final double? width;
  final double? height;
  final BoxFit fit;

  const SafeImage({
    Key? key,
    this.image,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  }) : super(key: key);

  Widget _placeholder() {
    return Container(
      width: width,
      height: height,
      color: AppColor.lightPrimary,
      child: Center(
        child: Icon(Icons.image_outlined, color: AppColor.primary, size: 28),
      ),
    );
  }

  Widget _errorWidget() {
    return Container(
      width: width,
      height: height,
      color: AppColor.lightPrimary,
      child: Center(
        child: Icon(Icons.broken_image_outlined, color: AppColor.primary, size: 28),
      ),
    );
  }

  Widget _shimmer() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColor.lightPrimary, AppColor.borderColor, AppColor.lightPrimary],
          stops: const [0.0, 0.5, 1.0],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final raw = (image ?? '').trim();

    if (raw.isEmpty) return _placeholder();

    // Full URL
    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      return Image.network(
        raw,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return _shimmer();
        },
        errorBuilder: (_, __, ___) => _errorWidget(),
      );
    }

    // Base64 data URL
    if (raw.startsWith('data:image/')) {
      try {
        final parts = raw.split(',');
        final payload = parts.length > 1 ? parts[1] : parts[0];
        final bytes = base64Decode(payload);
        return Image.memory(
          bytes,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, __, ___) => _errorWidget(),
        );
      } catch (e, st) {
        developer.log('SafeImage: base64 decode failed',
            name: 'SafeImage', error: e, stackTrace: st);
        return _errorWidget();
      }
    }

    // Relative path — prepend base URL
    final url = '${ApiConfig.baseUrl}$raw';
    return Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return _shimmer();
      },
      errorBuilder: (_, __, ___) {
        developer.log('SafeImage: failed to load $url', name: 'SafeImage');
        return _errorWidget();
      },
    );
  }
}
