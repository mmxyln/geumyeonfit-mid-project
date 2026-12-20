import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../smoking_provider.dart';
import '../widgets.dart';
import 'settings_screen.dart';

class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<SmokingProvider>();
    final avg = p.average;
    // 규칙 기반 안내. 의료적 조언이나 AI 응답이 아니다.
    final suggested = p.target > 0 && avg != null && avg <= p.target ? p.target - 1 : p.target;
    return PageBody(title: '감량 계획', subtitle: '내 속도에 맞는 목표를 설정합니다.', children: [
      if (p.loading) const LinearProgressIndicator(),
      if (p.error != null) ContentCard(children: [const Text('기록을 불러오지 못했습니다.'), FilledButton(onPressed: p.reload, child: const Text('다시 시도'))]),
      if (!p.loading && p.error == null) ...[
        ContentCard(children: [const SectionTitle('현재 목표'), Text('하루 ${p.target}개비', style: Theme.of(context).textTheme.headlineMedium), FilledButton(onPressed: p.saving ? null : () => editTarget(context, p), child: const Text('목표 변경'))]),
        ContentCard(children: [const SectionTitle('7일 감량 계획'), for (var i = 1; i <= 7; i++) ListTile(contentPadding: EdgeInsets.zero, leading: CircleAvatar(child: Text('$i')), title: Text('$i일차'), trailing: Text('${p.target}개비 이내')), const Text('실패해도 기록을 초기화하지 않고 이어 갑니다.')]),
        ContentCard(children: [const SectionTitle('기록 기반 제안'), Text(avg == null ? '최근 기록을 먼저 남겨 보세요.' : '최근 평균 ${avg.toStringAsFixed(1)}개비 · 다음 목표 제안 $suggested개비'), const Text('단순 규칙으로 계산한 참고값입니다. 외부 AI API를 사용하지 않습니다.'), if (avg != null && suggested != p.target) OutlinedButton(onPressed: p.saving ? null : () => runAction(context, () => p.setTarget(suggested), '목표를 변경했습니다.'), child: const Text('제안 목표 적용'))]),
      ],
    ]);
  }
}
