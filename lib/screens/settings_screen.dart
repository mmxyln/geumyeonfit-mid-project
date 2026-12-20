import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../api.dart';
import '../models.dart';
import '../smoking_provider.dart';
import '../widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<SmokingProvider>();
    return PageBody(title: '설정', subtitle: '기본 목표와 접근성 설정을 확인합니다.', children: [
      if (p.loading) const LinearProgressIndicator(),
      if (p.error != null) ContentCard(children: [const Text('서버 연결을 확인하세요.'), FilledButton(onPressed: p.reload, child: const Text('다시 시도'))]),
      if (!p.loading && p.error == null) ContentCard(children: [const SectionTitle('기본 일일 목표'), Text('${p.target}개비'), FilledButton(onPressed: p.saving ? null : () => editTarget(context, p), child: const Text('목표 변경'))]),
      ContentCard(children: [const SectionTitle('접근성'), Text('시스템 동작 줄이기: ${MediaQuery.of(context).disableAnimations ? "켜짐" : "꺼짐"}'), const Text('시스템 글자 크기와 동작 줄이기 설정을 따릅니다.')]),
      ContentCard(children: [const SectionTitle('앱 정보'), const Text('금연핏 · v2.0 (build 2)'), const Text('개인 흡연 기록용 수업 프로젝트입니다. 의료적 진단이나 치료를 제공하지 않습니다.'), const Text('저장 서버: ${ApiService.baseUrl}'), const Text('실제 민감 정보 대신 테스트 데이터를 사용하세요.')]),
    ]);
  }
}

Future<void> editTarget(BuildContext context, SmokingProvider provider) async {
  await showDialog<void>(context: context, builder: (_) => _TargetDialog(provider: provider));
}
class _TargetDialog extends StatefulWidget {
  const _TargetDialog({required this.provider});
  final SmokingProvider provider;
  @override State<_TargetDialog> createState() => _TargetDialogState();
}
class _TargetDialogState extends State<_TargetDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _value;
  bool _saving = false;
  String? _error;
  @override void initState() { super.initState(); _value = TextEditingController(text: '${widget.provider.target}'); }
  @override void dispose() { _value.dispose(); super.dispose(); }
  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() { _saving = true; _error = null; });
    try { await widget.provider.setTarget(int.parse(_value.text.trim())); if (mounted) Navigator.pop(context); }
    catch (e) { if (mounted) setState(() { _saving = false; _error = '$e'; }); }
  }
  @override Widget build(BuildContext context) => AlertDialog(title: const Text('일일 목표 변경'), content: SingleChildScrollView(child: Form(key: _form, child: Column(mainAxisSize: MainAxisSize.min, children: [
    TextFormField(controller: _value, enabled: !_saving, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: '일일 목표 (개비)'), validator: validateCount),
    const SizedBox(height: 10), const Text('변경한 목표는 오늘 홈과 새 기록에 적용됩니다. 기존 기록의 당시 목표는 유지됩니다.'), if (_error != null) Text(_error!),
  ]))), actions: [TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text('취소')), FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? '저장 중…' : '저장'))]);
}
