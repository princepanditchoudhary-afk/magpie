class UpiPayee {
  final String vpa;
  final String name;
  final String note;
  final double? amount;
  const UpiPayee(this.vpa, this.name, this.note, this.amount);
}

final RegExp _vpaRe = RegExp(r'^[A-Za-z0-9._-]{2,64}@[A-Za-z]{2,32}$');
final RegExp _amtRe = RegExp(r'^\d+(\.\d{1,2})?$');

String _clean(String s) {
  final t = s.replaceAll(RegExp(r'[\x00-\x1F\x7F]'), '').trim();
  return t.length > 40 ? t.substring(0, 40) : t;
}

UpiPayee? parseUpi(String raw) {
  if (raw.length > 500) return null;
  final Uri u;
  try {
    u = Uri.parse(raw.trim());
  } catch (_) {
    return null;
  }
  if (u.scheme.toLowerCase() != 'upi' || u.host.toLowerCase() != 'pay') {
    return null;
  }
  final q = u.queryParameters;
  final pa = q['pa'] ?? '';
  if (!_vpaRe.hasMatch(pa)) return null;
  final cu = q['cu'];
  if (cu != null && cu != 'INR') return null;
  double? am;
  final a = q['am'];
  if (a != null) {
    if (!_amtRe.hasMatch(a)) return null;
    am = double.parse(a);
    if (am <= 0) return null;
  }
  final name = _clean(q['pn'] ?? '');
  return UpiPayee(pa, name.isEmpty ? pa : name, _clean(q['tn'] ?? ''), am);
}
