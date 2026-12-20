import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../smoking_provider.dart';
import '../widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<SmokingProvider>();
    final ready = !p.loading && p.error == null;
    final reduce = MediaQuery.of(context).disableAnimations;
    return PageBody(title: '금연핏', subtitle: '기록은 빠르게, 변화는 한눈에', children: [
      if (p.loading) const LinearProgressIndicator(),
      if (p.error != null) ContentCard(children: [const Text('서버에 연결하지 못했습니다.'), Text('${p.error}'), FilledButton(onPressed: p.reload, child: const Text('다시 시도'))]),
      if (ready) ...[
        ContentCard(children: [
          const SectionTitle('오늘의 흡연 기록'),
          AnimatedSwitcher(duration: reduce ? Duration.zero : const Duration(milliseconds: 220), child: Text('${p.todayCount} / ${p.target} 개비', key: ValueKey('${p.todayCount}/${p.target}'), style: Theme.of(context).textTheme.headlineMedium)),
          LinearProgressIndicator(value: p.target == 0 ? (p.todayCount == 0 ? 0.0 : 1.0) : (p.todayCount / p.target).clamp(0.0, 1.0).toDouble(), minHeight: 10),
          Text(p.recordFor(p.today) == null ? '오늘 아직 기록이 없습니다.' : p.todayCount <= p.target ? '목표 범위 안입니다.' : '오늘 목표를 넘었습니다. 기록은 계속 이어 가세요.'),
          FilledButton.icon(onPressed: p.saving ? null : () async {
            final yes = await showModalBottomSheet<bool>(context: context, showDragHandle: true, builder: (ctx) => SafeArea(child: Padding(padding: const EdgeInsets.all(20), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Text('빠른 흡연 기록', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), const SizedBox(height: 12), const Text('오늘 기록에 1개비를 추가하고 서버에 저장합니다.'), const SizedBox(height: 12), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('1개비 기록')), OutlinedButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('취소')),
            ]))));
            if (yes == true && context.mounted) await runAction(context, p.quickAdd, '기록을 저장했습니다.');
          }, icon: const Icon(Icons.add_circle_outline), label: Text(p.saving ? '저장 중…' : '빠른 기록')),
        ]),
        MetricCard(label: '최근 7일 평균', value: p.average == null ? '기록 없음' : '${p.average!.toStringAsFixed(1)}개비', caption: '기록이 있는 날짜 기준 (${p.recent.length}일)', icon: Icons.trending_down),
        MetricCard(label: '감량 목표', value: '하루 ${p.target}개비', caption: '계획 또는 설정 화면에서 변경', icon: Icons.flag_outlined),
        OutlinedButton.icon(onPressed: p.saving ? null : p.reload, icon: const Icon(Icons.refresh), label: const Text('새로고침')),
      ],
    ]);
  }
}
