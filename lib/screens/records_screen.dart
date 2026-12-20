import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models.dart';
import '../smoking_provider.dart';
import '../widgets.dart';

class RecordsScreen extends StatelessWidget {
  const RecordsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<SmokingProvider>();
    return PageBody(title: '흡연 기록', subtitle: '날짜별 기록을 추가하거나 수정합니다.', children: [
      if (p.loading) const LinearProgressIndicator(),
      if (p.error != null) ContentCard(children: [const Text('기록을 불러오지 못했습니다.'), FilledButton(onPressed: p.reload, child: const Text('다시 시도'))]),
      if (!p.loading && p.error == null) ...[
        FilledButton.icon(onPressed: p.saving ? null : () => showDialog<void>(context: context, builder: (_) => RecordDialog(provider: p)), icon: const Icon(Icons.add), label: const Text('기록 추가')),
        if (p.records.isEmpty) const Text('아직 기록이 없습니다.'),
        for (final r in p.records) Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ListTile(contentPadding: EdgeInsets.zero, leading: CircleAvatar(child: Text('${r.count}')), title: Text(r.date), subtitle: Text('기록 ${r.count}개비 · 당시 목표 ${r.target}개비\n${r.note}')),
          Wrap(spacing: 8, children: [TextButton.icon(onPressed: p.saving ? null : () => showDialog<void>(context: context, builder: (_) => RecordDialog(provider: p, existing: r)), icon: const Icon(Icons.edit_outlined), label: const Text('수정')),
          TextButton.icon(onPressed: p.saving ? null : () async {
            final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: const Text('기록을 삭제할까요?'), content: Text(r.date), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('취소')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('삭제'))]));
            if (ok == true && context.mounted) await runAction(context, () => p.remove(r), '삭제했습니다.');
          }, icon: const Icon(Icons.delete_outline), label: const Text('삭제'))]),
        ]))),
      ],
    ]);
  }
}

class RecordDialog extends StatefulWidget {
  const RecordDialog({super.key, required this.provider, this.existing});
  final SmokingProvider provider;
  final SmokingRecord? existing;
  @override State<RecordDialog> createState() => _RecordDialogState();
}
class _RecordDialogState extends State<RecordDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _count, _note;
  late DateTime _date;
  bool _saving = false;
  String? _error;
  @override void initState() { super.initState(); _count = TextEditingController(text: '${widget.existing?.count ?? 0}'); _note = TextEditingController(text: widget.existing?.note ?? ''); _date = widget.existing == null ? DateTime.now() : DateTime.parse(widget.existing!.date); }
  @override void dispose() { _count.dispose(); _note.dispose(); super.dispose(); }
  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() { _saving = true; _error = null; });
    try { await widget.provider.saveRecord(existing: widget.existing, date: dateKey(_date), count: int.parse(_count.text.trim()), note: _note.text.trim()); if (mounted) Navigator.pop(context); }
    catch (e) { if (mounted) setState(() { _saving = false; _error = '$e'; }); }
  }
  @override Widget build(BuildContext context) => AlertDialog(title: Text(widget.existing == null ? '기록 추가' : '기록 수정'), content: SingleChildScrollView(child: Form(key: _form, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    OutlinedButton(onPressed: _saving ? null : () async { final d = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(2000), lastDate: DateTime.now()); if (d != null && mounted) setState(() => _date = d); }, child: Text(dateKey(_date))),
    TextFormField(controller: _count, enabled: !_saving, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: '흡연량 (개비)'), validator: validateCount),
    TextFormField(controller: _note, enabled: !_saving, maxLength: 120, decoration: const InputDecoration(labelText: '메모 (선택)')),
    if (_error != null) Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
  ]))), actions: [TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text('취소')), FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? '저장 중…' : '저장'))]);
}
