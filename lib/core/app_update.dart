import 'dart:convert';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

const int kBuildNum = int.fromEnvironment('BUILD_NUM', defaultValue: 0);
const String _api =
    'https://api.github.com/repos/princepanditchoudhary-afk/magpie/releases/latest';

class _Rel {
  final int n;
  final String url;
  _Rel(this.n, this.url);
}

Future<_Rel?> _latest() async {
  final c = HttpClient()..connectionTimeout = const Duration(seconds: 10);
  try {
    final req = await c.getUrl(Uri.parse(_api));
    req.headers.set('Accept', 'application/vnd.github+json');
    final res = await req.close().timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) return null;
    final body = await res.transform(utf8.decoder).join();
    final j = jsonDecode(body) as Map<String, dynamic>;
    final tag = (j['tag_name'] as String?) ?? '';
    final n = int.tryParse(tag.split('.').last) ?? 0;
    var url = '';
    for (final a in (j['assets'] as List? ?? const [])) {
      final u = (a as Map)['browser_download_url'] as String? ?? '';
      if (u.endsWith('.apk')) {
        url = u;
        break;
      }
    }
    if (n == 0 || url.isEmpty) return null;
    return _Rel(n, url);
  } catch (_) {
    return null;
  } finally {
    c.close();
  }
}

Future<void> _msg(BuildContext context, String title, String body) {
  return showCupertinoDialog<void>(
    context: context,
    builder: (ctx) => CupertinoAlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

Future<void> checkForUpdate(BuildContext context) async {
  HapticFeedback.selectionClick();
  final rel = await _latest();
  if (!context.mounted) return;
  if (rel == null) {
    await _msg(context, 'Could not check', 'Check your internet and try again.');
    return;
  }
  if (rel.n <= kBuildNum) {
    await _msg(context, 'You are up to date', 'Build $kBuildNum is the latest.');
    return;
  }
  final go = await showCupertinoDialog<bool>(
    context: context,
    builder: (ctx) => CupertinoAlertDialog(
      title: const Text('New version available'),
      content: Text('Build ${rel.n} is ready. Your data stays safe.'),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Later'),
        ),
        CupertinoDialogAction(
          isDefaultAction: true,
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text('Update'),
        ),
      ],
    ),
  );
  if (go == true) {
    try {
      await launchUrl(Uri.parse(rel.url), mode: LaunchMode.externalApplication);
    } catch (_) {}
  }
}
