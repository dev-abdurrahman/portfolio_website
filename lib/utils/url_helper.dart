import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Launches an external URL or resolves a relative site asset/download path
/// against the current web base URL.
Future<bool> launchAppUrl(
  String rawUrl, {
  BuildContext? context,
  String? errorMessage,
}) async {
  final trimmed = rawUrl.trim();
  if (trimmed.isEmpty || trimmed == '#') return false;

  final Uri uri = trimmed.startsWith('http://') ||
          trimmed.startsWith('https://') ||
          trimmed.startsWith('mailto:') ||
          trimmed.startsWith('tel:')
      ? Uri.parse(trimmed)
      : Uri.base.resolve(trimmed);

  try {
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
      webOnlyWindowName: '_blank',
    );
    if (!launched && context != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage ?? 'Could not open link')),
      );
    }
    return launched;
  } catch (_) {
    if (context != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage ?? 'Could not open link')),
      );
    }
    return false;
  }
}
