String dateKey(DateTime date) => '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

int readInt(Object? value) => value is num ? value.toInt() : int.parse(value.toString());

class SmokingRecord {
  const SmokingRecord({required this.id, required this.date, required this.count, required this.target, required this.note});
  final String id;
  final String date;
  final int count;
  final int target;
  final String note;

  factory SmokingRecord.fromJson(Map<String, dynamic> json) => SmokingRecord(
    id: json['id'].toString(), date: json['date'] as String,
    count: readInt(json['count']), target: readInt(json['target']),
    note: (json['note'] ?? '').toString(),
  );

  static Map<String, dynamic> payload(String date, int count, int target, String note) =>
      {'date': date, 'count': count, 'target': target, 'note': note};
}

String? validateCount(String? value) {
  final n = int.tryParse((value ?? '').trim());
  return n == null || n < 0 || n > 999 ? '0~999 사이의 정수를 입력하세요.' : null;
}
