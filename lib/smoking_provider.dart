import 'package:flutter/foundation.dart';
import 'api.dart';
import 'models.dart';

class SmokingProvider extends ChangeNotifier {
  SmokingProvider({ApiService api = const ApiService()}) : _api = api { reload(); }
  final ApiService _api;
  List<SmokingRecord> _records = [];
  List<SmokingRecord> get records => List.unmodifiable(_records);
  int target = 10;
  bool loading = false, saving = false;
  Object? error;
  late Future<List<SmokingRecord>> recordsFuture;
  String get today => dateKey(DateTime.now());
  SmokingRecord? recordFor(String day) {
    for (final record in _records) { if (record.date == day) return record; }
    return null;
  }
  int get todayCount => recordFor(today)?.count ?? 0;
  List<SmokingRecord> get recent {
    final now = DateTime.now();
    final first = dateKey(DateTime(now.year, now.month, now.day - 6));
    return records.where((r) => r.date.compareTo(first) >= 0 && r.date.compareTo(today) <= 0).toList();
  }
  double? get average => recent.isEmpty ? null : recent.fold<int>(0, (a, r) => a + r.count) / recent.length;

  void _sort() => _records.sort((a, b) => b.date.compareTo(a.date));
  void reload() {
    if (loading || saving) return;
    loading = true; error = null;
    recordsFuture = _load();
    // FutureBuilder and provider share the same request. Handle failures even when the trend tab is hidden.
    recordsFuture.then<void>((_) {}, onError: (Object _, StackTrace __) {});
    notifyListeners();
  }
  Future<List<SmokingRecord>> _load() async {
    try {
      final results = await Future.wait<Object>([_api.fetchRecords(), _api.fetchTarget()]);
      _records = List<SmokingRecord>.of(results[0] as List<SmokingRecord>);
      target = results[1] as int; _sort();
      return records;
    } catch (e) { error = e; rethrow; }
    finally { loading = false; notifyListeners(); }
  }
  Future<void> _write(Future<void> Function() action) async {
    if (loading || saving || error != null) throw StateError('먼저 데이터를 불러오세요.');
    saving = true; notifyListeners();
    try {
      await action(); _sort(); recordsFuture = Future.value(records);
    } finally { saving = false; notifyListeners(); }
  }
  Future<void> saveRecord({SmokingRecord? existing, required String date, required int count, required String note}) async {
    if (count < 0 || count > 999) throw ArgumentError('기록 범위 오류');
    final duplicate = recordFor(date);
    if (duplicate != null && duplicate.id != existing?.id) throw StateError('해당 날짜의 기록을 먼저 수정하세요.');
    await _write(() async {
      final data = SmokingRecord.payload(date, count, existing?.target ?? target, note);
      final saved = existing == null ? await _api.createRecord(data) : await _api.updateRecord(existing.id, data);
      _records.removeWhere((r) => r.id == saved.id); _records.add(saved);
    });
  }
  Future<void> quickAdd() async {
    final current = recordFor(today);
    await saveRecord(existing: current, date: today, count: (current?.count ?? 0) + 1, note: current?.note ?? '빠른 기록');
  }
  Future<void> remove(SmokingRecord record) => _write(() async {
    await _api.deleteRecord(record.id); _records.removeWhere((r) => r.id == record.id);
  });
  Future<void> setTarget(int value) async {
    if (value < 0 || value > 999) throw ArgumentError('목표 범위 오류');
    await _write(() async { await _api.updateTarget(value); target = value; });
  }
}
