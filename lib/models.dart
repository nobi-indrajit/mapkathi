import 'dart:math' as math;

final math.Random _rnd = math.Random();

String newId() =>
    '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}${_rnd.nextInt(46656).toRadixString(36)}';

const List<String> _bnMonths = [
  'জানুয়ারি', 'ফেব্রুয়ারি', 'মার্চ', 'এপ্রিল', 'মে', 'জুন',
  'জুলাই', 'আগস্ট', 'সেপ্টেম্বর', 'অক্টোবর', 'নভেম্বর', 'ডিসেম্বর'
];


const List<String> _bnDigits = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];

/// Bengali digits for anything shown on screen. Latin digits are kept only for
/// values meant to be copied or matched elsewhere (phone numbers, versions).
String bn(Object? value) {
  if (value == null) return '';
  final text = value.toString();
  final out = StringBuffer();
  for (final ch in text.split('')) {
    final i = '0123456789'.indexOf(ch);
    out.write(i >= 0 ? _bnDigits[i] : ch);
  }
  return out.toString();
}

String bnFixed(double value, [int decimals = 1]) =>
    bn(value.toStringAsFixed(decimals));

String bengaliDate(DateTime d) => '${bn(d.day)} ${_bnMonths[d.month - 1]}, ${bn(d.year)}';

String shortDate(DateTime d) =>
    '${bn(d.day.toString().padLeft(2, '0'))}/${bn(d.month.toString().padLeft(2, '0'))}/${bn(d.year)}';

int asInt(dynamic v, [int fallback = 0]) {
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v) ?? fallback;
  return fallback;
}

double asDouble(dynamic v, [double fallback = 0]) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? fallback;
  return fallback;
}

String asStr(dynamic v, [String fallback = '']) => v is String ? v : fallback;

class Batch {
  String id;
  String name;
  String subject;
  String schedule;

  Batch({String? id, required this.name, this.subject = '', this.schedule = ''})
      : id = id ?? newId();

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'subject': subject, 'schedule': schedule};

  factory Batch.fromJson(Map<String, dynamic> j) => Batch(
        id: asStr(j['id'], newId()),
        name: asStr(j['name']),
        subject: asStr(j['subject']),
        schedule: asStr(j['schedule']),
      );
}

class Topic {
  String id;
  String name;
  int strength; // 1..5
  bool struggling;
  String note;

  Topic({String? id, required this.name, this.strength = 3, this.struggling = false, this.note = ''})
      : id = id ?? newId();

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'strength': strength, 'struggling': struggling, 'note': note};

  factory Topic.fromJson(Map<String, dynamic> j) => Topic(
        id: asStr(j['id'], newId()),
        name: asStr(j['name']),
        strength: asInt(j['strength'], 3).clamp(1, 5),
        struggling: j['struggling'] == true,
        note: asStr(j['note']),
      );

  bool get isWeak => struggling || strength <= 2;
  bool get isStrong => !struggling && strength >= 4;
}

class SubjectRecord {
  String id;
  String name;
  int strength; // 1..5
  List<Topic> topics;

  SubjectRecord({String? id, required this.name, this.strength = 3, List<Topic>? topics})
      : id = id ?? newId(),
        topics = topics ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'strength': strength,
        'topics': topics.map((t) => t.toJson()).toList(),
      };

  factory SubjectRecord.fromJson(Map<String, dynamic> j) => SubjectRecord(
        id: asStr(j['id'], newId()),
        name: asStr(j['name']),
        strength: asInt(j['strength'], 3).clamp(1, 5),
        topics: ((j['topics'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => Topic.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );
}

class BehaviourEntry {
  String id;
  DateTime date;

  /// The four aspects he rates one at a time on the student screen. 0 means
  /// "not rated", never a low score. A save from the daily register leaves
  /// all four at 0, because one tap cannot tell these four apart.
  int punctuality;
  int attention;
  int homework;
  int discipline;

  /// The register's own single rating, written by the daily screen. 0 means
  /// "not rated" and every reader must treat it that way: averages, the trend,
  /// the report and the attention score skip it instead of counting a zero.
  int overall;

  String note;

  /// False when the student was not in class at all. Absent days stay in the
  /// log but are left out of the behaviour averages.
  bool present;

  BehaviourEntry({
    String? id,
    required this.date,
    this.punctuality = 0,
    this.attention = 0,
    this.homework = 0,
    this.discipline = 0,
    this.overall = 0,
    this.note = '',
    this.present = true,
  }) : id = id ?? newId();

  /// True when at least one of the four aspects carries a rating.
  bool get hasDimensions =>
      punctuality > 0 || attention > 0 || homework > 0 || discipline > 0;

  List<int> get dimensionValues =>
      [punctuality, attention, homework, discipline].where((v) => v > 0).toList();

  /// The four aspects averaged, or null when none of them was rated.
  double? get dimensionMean {
    final values = dimensionValues;
    if (values.isEmpty) return null;
    return values.reduce((a, b) => a + b) / values.length;
  }

  bool get hasRating => hasDimensions || overall > 0;

  /// The single number this entry adds to an average: the four aspects when
  /// they were rated, otherwise the register's overall rating, otherwise null
  /// for a day that only records attendance.
  double? get rating {
    final dims = dimensionMean;
    if (dims != null) return dims;
    return overall > 0 ? overall.toDouble() : null;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'punctuality': punctuality,
        'attention': attention,
        'homework': homework,
        'discipline': discipline,
        'overall': overall,
        'note': note,
        'present': present,
      };

  /// Additive only: 'overall' is new and absent from files written before the
  /// register stopped guessing. Those files carry 1..5 in the four aspects and
  /// load exactly as they were, so an update never costs him an entry.
  factory BehaviourEntry.fromJson(Map<String, dynamic> j) => BehaviourEntry(
        id: asStr(j['id'], newId()),
        date: DateTime.tryParse(asStr(j['date'])) ?? DateTime.now(),
        punctuality: asInt(j['punctuality'], 0).clamp(0, 5),
        attention: asInt(j['attention'], 0).clamp(0, 5),
        homework: asInt(j['homework'], 0).clamp(0, 5),
        discipline: asInt(j['discipline'], 0).clamp(0, 5),
        overall: asInt(j['overall'], 0).clamp(0, 5),
        note: asStr(j['note']),
        present: j['present'] != false,
      );
}

class NoteEntry {
  String id;
  DateTime date;
  String text;

  NoteEntry({String? id, required this.date, required this.text}) : id = id ?? newId();

  Map<String, dynamic> toJson() =>
      {'id': id, 'date': date.toIso8601String(), 'text': text};

  factory NoteEntry.fromJson(Map<String, dynamic> j) => NoteEntry(
        id: asStr(j['id'], newId()),
        date: DateTime.tryParse(asStr(j['date'])) ?? DateTime.now(),
        text: asStr(j['text']),
      );
}

/// One report he actually handed to a guardian. Appended, never rewritten, so
/// a second send for the same student and date stays a second row. The number
/// is the one used at that moment, kept as text so it stays true even after the
/// guardian's number changes.
class ReportSend {
  String id;
  String studentId;
  DateTime forDate;
  DateTime sentAt;
  String phone;

  ReportSend({
    String? id,
    required this.studentId,
    required this.forDate,
    required this.sentAt,
    this.phone = '',
  }) : id = id ?? newId();

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'forDate': forDate.toIso8601String(),
        'sentAt': sentAt.toIso8601String(),
        'phone': phone,
      };

  factory ReportSend.fromJson(Map<String, dynamic> j) => ReportSend(
        id: asStr(j['id'], newId()),
        studentId: asStr(j['studentId']),
        forDate: DateTime.tryParse(asStr(j['forDate'])) ?? DateTime.now(),
        sentAt: DateTime.tryParse(asStr(j['sentAt'])) ?? DateTime.now(),
        phone: asStr(j['phone']),
      );
}

class Student {
  String id;
  String name;
  String className;
  String batchId;
  String guardianName;
  String guardianPhone;
  DateTime joined;
  List<SubjectRecord> subjects;
  List<BehaviourEntry> behaviour;
  List<NoteEntry> notes;

  Student({
    String? id,
    required this.name,
    this.className = '',
    this.batchId = '',
    this.guardianName = '',
    this.guardianPhone = '',
    DateTime? joined,
    List<SubjectRecord>? subjects,
    List<BehaviourEntry>? behaviour,
    List<NoteEntry>? notes,
  })  : id = id ?? newId(),
        joined = joined ?? DateTime.now(),
        subjects = subjects ?? [],
        behaviour = behaviour ?? [],
        notes = notes ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'className': className,
        'batchId': batchId,
        'guardianName': guardianName,
        'guardianPhone': guardianPhone,
        'joined': joined.toIso8601String(),
        'subjects': subjects.map((s) => s.toJson()).toList(),
        'behaviour': behaviour.map((b) => b.toJson()).toList(),
        'notes': notes.map((n) => n.toJson()).toList(),
      };

  factory Student.fromJson(Map<String, dynamic> j) => Student(
        id: asStr(j['id'], newId()),
        name: asStr(j['name']),
        className: asStr(j['className']),
        batchId: asStr(j['batchId']),
        guardianName: asStr(j['guardianName']),
        guardianPhone: asStr(j['guardianPhone']),
        joined: DateTime.tryParse(asStr(j['joined'])) ?? DateTime.now(),
        subjects: ((j['subjects'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => SubjectRecord.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        behaviour: ((j['behaviour'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => BehaviourEntry.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        notes: ((j['notes'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => NoteEntry.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );

  double get subjectAvg {
    if (subjects.isEmpty) return 0;
    final sum = subjects.fold<int>(0, (a, s) => a + s.strength);
    return sum / subjects.length;
  }

  List<BehaviourEntry> get behaviourSorted =>
      [...behaviour]..sort((a, b) => b.date.compareTo(a.date));

  List<BehaviourEntry> get presentBehaviour =>
      [...behaviour.where((e) => e.present)]..sort((a, b) => b.date.compareTo(a.date));

  List<BehaviourEntry> get recentBehaviour => presentBehaviour.take(5).toList();

  int get absenceCount => behaviour.where((e) => !e.present).length;

  /// Only days that actually carry a rating. An attendance-only day, and an
  /// absence, are facts about showing up, not scores.
  List<BehaviourEntry> get ratedBehaviour =>
      presentBehaviour.where((e) => e.hasRating).toList();

  double get behaviourAvg {
    final recent = ratedBehaviour.take(5).toList();
    if (recent.isEmpty) return 0;
    return recent.fold<double>(0, (a, b) => a + b.rating!) / recent.length;
  }

  /// True when the average above comes from the four aspects rather than the
  /// register's single rating, so a screen can say which one it is showing.
  bool get behaviourAvgFromDimensions =>
      ratedBehaviour.take(5).any((e) => e.hasDimensions);

  double get latestBehaviour => ratedBehaviour.isEmpty ? 0 : ratedBehaviour.first.rating!;

  /// Any entry counts, present or absent: a week of absences must not look
  /// like a week of no data.
  DateTime? get lastBehaviourDate =>
      behaviourSorted.isEmpty ? null : behaviourSorted.first.date;

  bool get absentLastEntry => behaviourSorted.isNotEmpty && !behaviourSorted.first.present;

  int get recentAbsences {
    final now = DateTime.now();
    return behaviour
        .where((e) => !e.present && now.difference(e.date).inDays <= 14)
        .length;
  }

  DateTime? get lastEntryDate => behaviourSorted.isEmpty ? null : behaviourSorted.first.date;

  List<Topic> get allTopics => subjects.expand((s) => s.topics).toList();

  List<Topic> get weakTopics => allTopics.where((t) => t.isWeak).toList();

  List<Topic> get strongTopics => allTopics.where((t) => t.isStrong).toList();

  SubjectRecord? get weakestSubject {
    if (subjects.isEmpty) return null;
    final list = [...subjects]..sort((a, b) => a.strength.compareTo(b.strength));
    return list.first;
  }

  SubjectRecord? get strongestSubject {
    if (subjects.isEmpty) return null;
    final list = [...subjects]..sort((a, b) => b.strength.compareTo(a.strength));
    return list.first;
  }

  /// Whether there is anything recorded to judge this student by. Without
  /// evidence the app should stay quiet rather than call it either way.
  bool get hasEvidence => presentBehaviour.isNotEmpty || allTopics.isNotEmpty;

  /// Whether there is anything to *score*. Attendance is not a score: a child
  /// whose only record is days attended has no attention number, and the app
  /// says so instead of printing one.
  bool get hasScoreEvidence => ratedBehaviour.isNotEmpty || allTopics.isNotEmpty;

  /// Absences among the last five marked class days. The window is the same one
  /// the attendance view shows, so the number he reads on a card matches it.
  int get absencesInLastFive =>
      behaviourSorted.take(5).where((e) => !e.present).length;

  /// A pattern, not an event: one missed class is never a reason to flag a
  /// child, two out of the last five is.
  bool get absencePattern => absencesInLastFive >= 2;

  /// Who belongs on the dashboard's attention list: a real score that says so,
  /// or a run of absences even when there is no score to show.
  bool get needsAttention =>
      absencePattern || (hasScoreEvidence && attention >= 30);

  /// 0..100 — how much attention this student needs right now.
  /// Built as "100 minus health", so a single bad dimension (a topic he keeps
  /// getting wrong, or punctuality slipping) can raise it on its own.
  int get attention {
    // Weighted over whichever evidence exists, so a student with strong
    // subjects but no behaviour log yet is not painted red, and a new name
    // with nothing written about it stays neutral.
    // Subject strength alone, with no behaviour and no topics, is not enough
    // evidence to put someone on the attention list.
    // No rating and no topic means no score. A number here would be a claim
    // about a child from nothing, so the screens show "not enough yet" instead.
    if (!hasScoreEvidence) return 20;
    final parts = <List<double>>[];
    final rated = ratedBehaviour;
    if (rated.isNotEmpty) {
      // The weakest rated thing in the recent window: the lowest of the four
      // aspects when they exist, otherwise the register's overall rating.
      final worst = rated.take(5).map((e) {
        final values = e.dimensionValues;
        return values.isEmpty ? e.overall : values.reduce((a, b) => a < b ? a : b);
      }).reduce((a, b) => a < b ? a : b);
      parts.add([behaviourAvg / 5 * 40, 40]);
      parts.add([worst / 5 * 20, 20]);
    }
    if (allTopics.isNotEmpty) {
      final weakRatio = weakTopics.length / allTopics.length;
      parts.add([(1 - weakRatio) * 25, 25]);
    }
    if (subjects.isNotEmpty) {
      parts.add([subjectAvg / 5 * 15, 15]);
    }
    if (parts.isEmpty && recentAbsences == 0) return 20;
    double sum = 0;
    double weight = 0;
    for (final p in parts) {
      sum += p[0];
      weight += p[1];
    }
    final health = weight == 0 ? 50.0 : sum / weight * 100;
    var score = 100 - health;
    // Absences count by how often he is missing, not as a flat penalty for a
    // single day: three out of the last five classes is a pattern, one is not.
    score += absencesInLastFive / 5 * 45;
    return score.round().clamp(0, 100);
  }

  List<NoteEntry> get notesSorted => [...notes]..sort((a, b) => b.date.compareTo(a.date));
}
