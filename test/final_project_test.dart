import 'package:flutter_test/flutter_test.dart';
import 'package:geumyeonfit/api.dart';
import 'package:geumyeonfit/models.dart';
import 'package:geumyeonfit/smoking_provider.dart';

class FakeApi extends ApiService {
  final List<SmokingRecord> saved = [];
  int goal = 10;
  @override Future<List<SmokingRecord>> fetchRecords() async => List.of(saved);
  @override Future<int> fetchTarget() async => goal;
  @override Future<SmokingRecord> createRecord(Map<String, dynamic> data) async {
    final r = SmokingRecord.fromJson({'id': 1, ...data}); saved.add(r); return r;
  }
  @override Future<SmokingRecord> updateRecord(String id, Map<String, dynamic> data) async {
    final r = SmokingRecord.fromJson({'id': id, ...data}); saved.removeWhere((r) => r.id == id); saved.add(r); return r;
  }
  @override Future<void> deleteRecord(String id) async { saved.removeWhere((r) => r.id == id); }
  @override Future<void> updateTarget(int target) async { goal = target; }
}
void main() {
  test('Form rejects invalid input and accepts zero', () {
    for (final v in ['', '-1', '1.5', 'abc', '1000']) { expect(validateCount(v), isNotNull); }
    expect(validateCount('0'), isNull); expect(validateCount(' 12 '), isNull);
  });
  test('IDs may be strings or integers', () {
    final data = SmokingRecord.payload('2026-12-18', 3, 5, '');
    expect(SmokingRecord.fromJson({'id': 1, ...data}).id, '1');
    expect(SmokingRecord.fromJson({'id': 'abc', ...data}).id, 'abc');
  });
  test('shared state reflects CRUD and target persists across provider reload', () async {
    final api = FakeApi(); final p = SmokingProvider(api: api); await p.recordsFuture;
    await p.quickAdd(); await p.quickAdd(); expect(p.todayCount, 2); expect(api.saved.length, 1);
    await p.setTarget(5); final restarted = SmokingProvider(api: api); await restarted.recordsFuture;
    expect(restarted.todayCount, 2); expect(restarted.target, 5);
    await restarted.remove(restarted.records.single); expect(restarted.todayCount, 0);
    p.dispose(); restarted.dispose();
  });
}
