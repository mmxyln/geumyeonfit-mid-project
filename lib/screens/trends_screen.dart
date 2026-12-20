import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models.dart';
import '../smoking_provider.dart';
import '../widgets.dart';

class TrendsScreen extends StatelessWidget {
  const TrendsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<SmokingProvider>();
    return FutureBuilder<List<SmokingRecord>>(future: p.recordsFuture, builder: (context, snapshot) {
      final loading = p.loading || snapshot.connectionState == ConnectionState.waiting;
      final recent = p.recent;
      return PageBody(title: '흡연 추세', subtitle: '최근 7일 기록으로 변화를 확인합니다.', children: [
        OutlinedButton.icon(onPressed: loading || p.saving ? null : p.reload, icon: const Icon(Icons.refresh), label: const Text('새로고침')),
        if (loading) const ContentCard(children: [LinearProgressIndicator(), Text('기록을 불러오는 중입니다.')])
        else if (snapshot.hasError || p.error != null) ContentCard(children: [const Icon(Icons.error_outline, size: 40), const Text('기록을 불러오지 못했습니다.'), Text('${p.error ?? snapshot.error}'), FilledButton(onPressed: p.reload, child: const Text('다시 시도'))])
        else if (recent.isEmpty) const ContentCard(children: [Icon(Icons.inbox_outlined, size: 40), Text('최근 7일 기록이 없습니다.'), Text('오늘 또는 기록 화면에서 첫 기록을 남겨 보세요.')])
        else ...[
          MetricCard(label: '최근 평균', value: '${p.average!.toStringAsFixed(1)}개비', caption: '기록이 있는 ${recent.length}일의 평균', icon: Icons.insights),
          ContentCard(children: [const SectionTitle('7일 흡연량'), _Chart(records: recent), const Text('기록 없음은 0개비와 구분합니다.')]),
          ContentCard(children: [const SectionTitle('목표 달성 현황'), for (final r in recent) ListTile(contentPadding: EdgeInsets.zero, leading: Icon(r.count <= r.target ? Icons.check_circle_outline : Icons.info_outline), title: Text(r.date), subtitle: Text('${r.count}개비 / 목표 ${r.target}개비'), trailing: Text(r.count <= r.target ? '달성' : '초과'))]),
        ],
      ]);
    });
  }
}

class _Chart extends StatelessWidget {
  const _Chart({required this.records});
  final List<SmokingRecord> records;
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final maxCount = records.fold<int>(1, (max, r) => r.count > max ? r.count : max);
    final byDate = {for (final r in records) r.date: r};
    return Column(children: [for (var i = 6; i >= 0; i--) _bar(context, dateKey(DateTime(now.year, now.month, now.day - i)), byDate, maxCount)]);
  }
  Widget _bar(BuildContext context, String date, Map<String, SmokingRecord> byDate, int maxCount) {
    final r = byDate[date];
    return Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Semantics(label: '$date ${r == null ? "기록 없음" : "${r.count}개비"}', child: ExcludeSemantics(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('${date.substring(5)} · ${r == null ? "기록 없음" : "${r.count}개비"}'), const SizedBox(height: 4),
      LinearProgressIndicator(value: r == null ? 0.0 : r.count / maxCount, minHeight: 10, color: Theme.of(context).colorScheme.primary),
    ]))));
  }
}
