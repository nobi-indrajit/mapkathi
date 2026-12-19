import 'package:flutter/foundation.dart' show kIsWeb;

import 'models.dart';

enum AppLang { bn, en }

const List<String> _enMonths = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December'
];

/// Every visible string comes through here, so the two languages cannot drift
/// apart and the digits always follow the chosen language.
class L {
  final AppLang lang;

  const L(this.lang);

  static const L bnL = L(AppLang.bn);
  static const L enL = L(AppLang.en);

  bool get isBn => lang == AppLang.bn;

  String t(String bnText, String enText) => isBn ? bnText : enText;

  /// A number as shown on screen: Bengali digits in Bangla, Latin in English.
  String n(Object? value) {
    final text = value?.toString() ?? '';
    return isBn ? bn(text) : text;
  }

  String fixed(double value, [int decimals = 1]) =>
      isBn ? bnFixed(value, decimals) : value.toStringAsFixed(decimals);

  String date(DateTime d) => isBn
      ? bengaliDate(d)
      : '${d.day} ${_enMonths[d.month - 1]}, ${d.year}';

  /// Day and month only, for a sentence that names a date: "১৫/১২" in Bangla,
  /// "15 December" in English, because 15/12 is ambiguous to an English reader.
  String dayMonth(DateTime d) => isBn
      ? '${bn(d.day.toString().padLeft(2, '0'))}/${bn(d.month.toString().padLeft(2, '0'))}'
      : '${d.day} ${_enMonths[d.month - 1]}';

  String shortDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final text = '$dd/$mm/${d.year}';
    return isBn ? bn(text) : text;
  }

  /// "৩ জন" / "3 students"
  String people(int count) => isBn ? '${n(count)} জন' : '$count ${count == 1 ? 'student' : 'students'}';

  String get appName => t('মাপকাঠি', 'Mapkathi');

  String get dashboard => t('ড্যাশবোর্ড', 'Dashboard');
  String get students => t('ছাত্রছাত্রী', 'Students');
  String get batches => t('ব্যাচ', 'Batches');
  String get settings => t('সেটিংস', 'Settings');
  String get settingsAndBackup => t('সেটিংস ও ব্যাকআপ', 'Settings and backup');
  String get menu => t('মেনু', 'Menu');
  String get tagline => t('ছাত্রের খুঁটিনাটি, একনজরে', 'Everything about each student, at a glance');

  String get newStudent => t('নতুন ছাত্র', 'New student');
  String get addStudent => t('ছাত্র যোগ করুন', 'Add a student');
  String get editStudent => t('ছাত্রের তথ্য সম্পাদনা', 'Edit student');
  String get save => t('সংরক্ষণ করুন', 'Save');
  String get cancel => t('বাতিল', 'Cancel');
  String get delete => t('মুছুন', 'Delete');
  String get no => t('না', 'No');
  String get yes => t('হ্যাঁ', 'Yes');
  String get ok => t('ঠিক আছে', 'OK');
  String get add => t('যোগ', 'Add');

  String get name => t('নাম', 'Name');
  String get className => t('ক্লাস', 'Class');
  String get classNameHint => t('যেমন: পঞ্চম শ্রেণি', 'For example: Class 5');
  String get batch => t('ব্যাচ', 'Batch');
  String get noBatch => t('ব্যাচ নেই', 'No batch');
  String get guardianName => t('অভিভাবকের নাম', "Guardian's name");
  String get guardian => t('অভিভাবক', 'Guardian');
  String get guardianPhone => t('অভিভাবকের ফোন', "Guardian's phone");
  String get nameRequired => t('ছাত্রের নাম লিখুন', 'Enter the student name');
  String get searchHint => t('নাম বা ক্লাস দিয়ে খুঁজুন', 'Search by name or class');
  String get all => t('সব', 'All');
  String get contentHitsTitle => t('নোট ও আচরণে', 'In notes and behaviour');
  String get contentHitsSub =>
      t('কোন ছাত্রের, কোন তারিখে লেখা', 'Which student, and the date it was written');

  String get subject => t('বিষয়', 'Subject');
  String get subjectsAndTopics => t('বিষয় ও টপিক', 'Subjects and topics');
  String get subjectsAndTopicsSub => t(
      'কোন বিষয়ে কতটা শক্ত, কোন টপিকে আটকে আছে',
      'How strong in each subject, and which topics hold them back');
  String get addSubject => t('বিষয় যোগ করুন', 'Add a subject');
  String get editSubject => t('বিষয় সম্পাদনা', 'Edit subject');
  String get subjectName => t('বিষয়ের নাম', 'Subject name');
  String get topic => t('টপিক', 'Topic');
  String get topicHint => t('যেমন: ভগ্নাংশের যোগ', 'For example: adding fractions');
  String get addTopic => t('টপিক যোগ করুন', 'Add a topic');
  String get editTopic => t('টপিক সম্পাদনা', 'Edit topic');
  String get topicInsideHint => t(
      'ভেতরের টপিক আলাদা করে যোগ করা যায়।',
      'You can add the topics inside a subject.');
  String get strugglingHere => t('এখানে বারবার ভুল করছে', 'Keeps getting this wrong');
  String get strength => t('শক্তি', 'Strength');
  String get noSubjectYet => t('বিষয় যোগ করুন, তারপর ভেতরে টপিক যোগ করে শক্তি ঠিক করুন।',
      'Add a subject, then add its topics and set how strong they are.');

  String get behaviour => t('আচরণ', 'Behaviour');
  String get behaviourWithDates => t('আচরণ (তারিখ ধরে)', 'Behaviour over dates');
  String get behaviourSub => t(
      'সময়মতো আসা, মন দিয়ে শোনা, বাড়ির কাজ, ক্লাসে শৃঙ্খলা',
      'Punctuality, attention, homework, discipline in class');
  String get entry => t('এন্ট্রি', 'Entry');
  String get behaviourEntry => t('আচরণের এন্ট্রি', 'Behaviour entry');
  String get behaviourEntryEdit => t('এন্ট্রি সম্পাদনা', 'Edit entry');
  String get entryOptions => t('এন্ট্রির কাজ', 'Entry options');
  String get noteOptions => t('নোটের কাজ', 'Note options');
  String get noteEdit => t('নোট সম্পাদনা', 'Edit note');
  String noteDeleted(String date) =>
      t('$date-এর নোট মুছে ফেলা হয়েছে', 'Note of $date deleted');
  String get weakTopicsTitle => t('দুর্বল টপিক', 'Weak topics');
  String get weakTopicsSub => t(
      'এই ব্যাচে কোন টপিক কাঁচা, আর কত জনের কাছে - ক্লাসে কী নেবেন ঠিক করতে',
      'Which topics are shaky in this batch and for how many students');
  String get notEnoughTopics => t(
      'এখনও যথেষ্ট তথ্য নেই। দু-তিন জনের টপিক লিখলে এখানে তালিকা আসবে।',
      'Not enough to say yet. Add topics for two or three students and the list appears here.');
  String get noWeakTopics =>
      t('এই ব্যাচে এখনও কোনো দুর্বল টপিক নেই', 'No weak topics in this batch yet');
  String get attendance => t('হাজিরা', 'Attendance');
  String get attendanceSub => t(
      'শেষ কয়েকটি ক্লাসে কে এসেছে, কে আসেনি - প্রতিদিনের এন্ট্রি থেকেই তৈরি',
      'Who came to the last few classes, read from the daily entries');
  String get noEntryMark => t('এন্ট্রি নেই', 'No entry');
  String get noAttendanceYet =>
      t('এখনও হাজিরার এন্ট্রি নেই', 'No attendance entries yet');
  String lastClasses(String n) => t('শেষ $nটি ক্লাস', 'Last $n classes');
  String attendedOf(String came, String marked) =>
      t('$came/$marked ক্লাসে এসেছে', 'Came to $came of $marked');
  String showAllEntries(String n) =>
      t('সব $nটি এন্ট্রি দেখুন', 'Show all $n entries');
  String get showFewerEntries => t('কম দেখান', 'Show fewer');
  String entryDeleted(String date) =>
      t('$date-এর এন্ট্রি মুছে ফেলা হয়েছে', 'Entry of $date deleted');
  String get behaviourEmpty => t(
      'প্রতিটি ক্লাসের পর এক মিনিটে এন্ট্রি দিন। তাহলে ধারা আর নজরের হিসাব তৈরি হবে।',
      'One entry after each class takes a minute, and then the trend and the attention score appear.');
  String get punctuality => t('সময়মতো আসা', 'Came on time');
  String get attention => t('মন দিয়ে শোনা', 'Listening');
  String get homework => t('বাড়ির কাজ', 'Homework');
  String get discipline => t('ক্লাসে শৃঙ্খলা', 'Discipline');
  String get punctualityShort => t('সময়মতো', 'On time');
  String get attentionShort => t('মনোযোগ', 'Attention');
  String get homeworkShort => t('বাড়ির কাজ', 'Homework');
  String get disciplineShort => t('শৃঙ্খলা', 'Discipline');
  String get optionalNote => t('কিছু বলার থাকলে (ঐচ্ছিক)', 'Anything to add (optional)');

  String get notes => t('নোট', 'Notes');
  String get notesSub => t('যা কোনো ছকে বাঁধা যায় না', 'What does not fit any form');
  String get newNote => t('নতুন নোট', 'New note');
  String get noteHint => t('যা মনে রাখতে চান...', 'What you want to remember...');
  String get notesEmpty => t('ছোট ছোট কথা লিখে রাখুন, পরে কাজে লাগবে।',
      'Write down the small things; they help later.');

  String get attentionNow => t('এখনই নজর দরকার', 'Needs attention now');
  String get attentionSoon => t('নজর দরকার', 'Needs attention');
  String get flagged => t('নজর দরকার', 'Flagged');
  String get goingWell => t('ভালো চলছে', 'Going well');
  String get attentionSection => t('যাদের এখন নজর দরকার', 'Who needs attention now');
  String get attentionSectionSub => t(
      'আচরণ, দুর্বল টপিক আর সাম্প্রতিকতা মিলিয়ে হিসাব',
      'Worked out from behaviour, weak topics and how long since the last entry');
  String get attentionNone => t(
      'এই মুহূর্তে কারও জন্য বাড়তি নজর দরকার নেই। নতুন আচরণ বা নোট যোগ করলে হিসাব আবার আপডেট হবে।',
      'Nobody needs extra attention right now. The score updates when you add behaviour or a note.');
  String get attentionCaption => t('নজর', 'Focus');
  String get weak => t('দুর্বল', 'Weak');
  String get weakTopicCount => t('দুর্বল টপিক', 'Weak topics');
  String get strongTopicCount => t('শক্ত টপিক', 'Strong topics');
  String get subjectAverage => t('বিষয়ের গড়', 'Subject average');
  String get behaviourAverage => t('আচরণের গড় (শেষ ৫)', 'Behaviour average (last 5)');
  String get behaviourDims => t('আচরণ (চার দিকের গড়)', 'Behaviour (4 aspects)');
  String get behaviourOverall => t('আচরণ (সামগ্রিক)', 'Behaviour (overall)');
  String get overallBehaviour => t('সামগ্রিক আচরণ', 'Overall behaviour');
  String get notEnoughInfo => t('যথেষ্ট তথ্য নেই', 'Not enough yet');
  String get absenceTag => t('অনুপস্থিতি', 'Absences');
  String get clearRating => t('রেটিং মুছুন', 'Clear rating');
  String clearRatingConfirm(String date) => t(
      '$date তারিখের রেটিং মুছে যাবে। উপস্থিতি বা অনুপস্থিতি যেমন আছে তেমনই থাকবে।',
      'The rating on $date will be cleared. Present or absent stays exactly as it is.');
  String ratingCleared(String date) =>
      t('$date তারিখের রেটিং মুছে ফেলা হয়েছে', 'Rating cleared for $date');
  String absenceReason(int count) => t(
      'শেষ ৫ ক্লাসের ${n(count)}টেয় আসেনি', 'Missed $count of the last 5 classes');
  String get attendanceOnly => t('শুধু উপস্থিতি', 'Attendance only');
  String get behaviourTrend => t('আচরণের ধারা', 'Behaviour trend');
  String get outOf5 => t('/৫', '/5');
  // Joined to the number, the way every other count in the app reads.
  String get topicCountSuffix => t('টি', '');

  String get batchWeakness => t('ব্যাচের দুর্বল বিষয়', 'Weakest subjects in each batch');
  String get batchWeaknessSub => t('ব্যাচের গড় হিসাবে সবচেয়ে পিছিয়ে থাকা বিষয়',
      'Where the batch as a whole is furthest behind');
  String get weakestIs => t('সবচেয়ে দুর্বল', 'Weakest');
  String get batchNeedsSubjects => t('বিষয়ভিত্তিক তথ্য এখনও নেই', 'No subject details yet');
  String get batchNeedsBatch => t('ব্যাচ যোগ করলে এখানে ব্যাচভিত্তিক ছবিটা দেখা যাবে।',
      'Add a batch and its picture appears here.');
  String get recentNotes => t('সাম্প্রতিক নোট', 'Recent notes');
  String get recentNotesEmpty => t(
      'ছাত্রের প্রোফাইলে যা খুশি নোট লিখে রাখুন, এখানে সাম্প্রতিকগুলো দেখা যাবে।',
      'Notes you write on a student appear here, newest first.');

  String get today => t('আজ', 'Today');
  String get noEntriesToday => t('আজ এখনও কোনো এন্ট্রি হয়নি', 'No entries yet today');
  String todayCounts(int entries, int notesCount) => t(
      'আজ ${n(entries)}টি আচরণের এন্ট্রি, ${n(notesCount)}টি নোট',
      '$entries behaviour ${entries == 1 ? 'entry' : 'entries'} and $notesCount ${notesCount == 1 ? 'note' : 'notes'} today');

  String get startFirstStudent => t('শুরু করুন প্রথম ছাত্র দিয়ে', 'Start with your first student');
  String get startFirstStudentBody => t(
      'নাম, ক্লাস আর ব্যাচ যোগ করুন। তারপর বিষয়ভিত্তিক শক্তি-দুর্বলতা, আচরণ আর নোট যোগ করলে এখানেই পুরো ছবিটা দেখা যাবে।',
      'Add a name, class and batch. Then add subjects, behaviour and notes and the whole picture appears here.');
  String get noStudentsYet => t('এখনও কোনো ছাত্র যোগ করা হয়নি', 'No students yet');
  String get nothingFound => t('কিছু পাওয়া যায়নি', 'Nothing found');
  String get nothingFoundBody => t('খোঁজা বা ব্যাচ ফিল্টার বদলে দেখুন।',
      'Try a different search or batch filter.');
  String get noStudentsYetBody => t(
      'নাম, ক্লাস আর ব্যাচ দিয়ে শুরু করুন। প্রতিটি ছাত্রের জন্য আলাদা প্রোফাইল থাকবে।',
      'Start with a name, class and batch. Each student gets their own profile.');
  String get addButton => t('যোগ করুন', 'Add');
  String get studentGone => t('ছাত্র পাওয়া যায়নি', 'Student not found');
  String get edit => t('সম্পাদনা', 'Edit');
  String get deleteStudent => t('ছাত্র মুছে ফেলুন', 'Delete student');
  String deleteStudentConfirm(String name) => t(
      '${bnGenitive(name)} সব তথ্য, নোট আর রেকর্ড মুছে যাবে।',
      'All of $name’s details, notes and records will be deleted.');
  String get deleteStudentTitle => t('ছাত্র মুছে ফেলবেন?', 'Delete this student?');

  String get report => t('অভিভাবকের রিপোর্ট', 'Parent report');
  String get makeReport => t('অভিভাবকের রিপোর্ট তৈরি করুন', 'Create the parent report');
  String get reportHint => t('লেখাটা ইচ্ছেমতো বদলাতে পারেন, তারপর কপি বা শেয়ার করুন।',
      'Edit the text however you like, then copy or share it.');
  String get reportRebuilt =>
      t('আপনার লেখা মুছে যায়নি — নিচের লেখাটি নতুন করে সাজানো হয়েছে।',
          'Your edits are not lost - the text below was rebuilt.');
  String get bringEditsBack => t('আগের লেখা ফিরিয়ে আনুন', 'Bring my edits back');
  String get reportShort => t('সংক্ষিপ্ত', 'Short');
  String get reportMedium => t('৫টি পয়েন্ট', '5 points');
  String get reportFull => t('সব', 'All');
  String get sendWhatsApp => t('WhatsApp-এ পাঠান', 'Send on WhatsApp');
  String get whatsappFailed =>
      t('WhatsApp খোলা গেল না। লেখাটা কপি করে WhatsApp-এ পেস্ট করুন।',
          'WhatsApp did not open. Copy the text and paste it in WhatsApp.');
  String get copy => t('কপি করুন', 'Copy');
  String get share => t('শেয়ার', 'Share');
  String get copied => t('কপি হয়েছে। WhatsApp-এ পেস্ট করুন।', 'Copied. Paste it into WhatsApp.');

  String get theme => t('থিম', 'Theme');
  String get day => t('দিন', 'Day');
  String get night => t('রাত', 'Night');
  String get automatic => t('স্বয়ংক্রিয়', 'Auto');
  String get themeHint => t('দিনে-রাতে দুভাবেই চোখের আরামের জন্য রং নিজে থেকে বদলে যাবে।',
      'Colours follow the phone so it stays comfortable day and night.');
  String get language => t('ভাষা', 'Language');
  String get languageHint => t('অ্যাপের সব লেখা আর সংখ্যা এই ভাষায় দেখাবে।',
      'Every label and every number in the app follows this choice.');
  String get backupRestore => t('ব্যাকআপ ও ফিরিয়ে আনা', 'Backup and restore');
  String get backupRestoreSub => t('ফোন বদলালে বা নষ্ট হলে এই ফাইল থেকেই সব ফিরে আসবে',
      'If the phone is lost or replaced, everything comes back from this file');
  String get backupCreate => t('ব্যাকআপ ফাইল তৈরি করুন', 'Create a backup file');
  String get backupCreateSub => t('সব ছাত্র, নোট, আচরণ আর বিষয়ের তথ্য একটি JSON ফাইলে',
      'Every student, note, behaviour entry and subject in one JSON file');
  String get restore => t('ব্যাকআপ থেকে ফিরিয়ে আনুন', 'Restore from a backup');
  String get restoreSub => t('এখনকার সব তথ্য বদলে যাবে, তাই আগে ব্যাকআপ রাখুন',
      'This replaces everything now on the phone, so take a backup first');
  String get restoreConfirmTitle => t('ফিরিয়ে আনবেন?', 'Restore now?');
  String get restoreConfirmBody => t('ব্যাকআপ ফাইলের তথ্য দিয়ে এখনকার সব তথ্য বদলে যাবে।',
      'The backup file will replace everything currently in the app.');
  String get restoreYes => t('হ্যাঁ, ফিরিয়ে আনুন', 'Yes, restore');
  String get restored => t('ব্যাকআপ ফিরিয়ে আনা হয়েছে।', 'Backup restored.');
  String get restoreNotMine => t(
      'এটি মাপকাঠির ব্যাকআপ ফাইল নয়, তাই কিছু বদলানো হয়নি।',
      'That is not a Mapkathi backup file, so nothing was changed.');
  String get restoreFailed => t('ফাইলটি পড়া গেল না। মাপকাঠির ব্যাকআপ ফাইল হলে আবার চেষ্টা করুন।',
      'That file could not be read. Try again with a Mapkathi backup file.');
  String get lastBackup => t('শেষ ব্যাকআপ', 'Last backup');
  String get neverBackedUp => t('এখনও ব্যাকআপ নেওয়া হয়নি', 'No backup yet');
  String get backupReminderTitle => t('ব্যাকআপ রাখা দরকার', 'Time to save a backup');
  String get backupReminderBody =>
      t('ফোন নষ্ট হলে বা অ্যাপ মুছে গেলে ব্যাকআপ ফাইল ছাড়া কিছুই ফেরানো যাবে না।',
          'If the phone breaks or the app is removed, nothing comes back without a backup file.');
  String get backupNow => t('ব্যাকআপ নিন', 'Take a backup');
  String get backupMade => t('ব্যাকআপ ফাইল তৈরি হয়েছে। শেয়ার মেনু থেকে সংরক্ষণ করুন।',
      'Backup file created. Save it from the share sheet.');
  String get data => t('তথ্য', 'Data');
  String get clearAll => t('সব তথ্য মুছে ফেলুন', 'Delete everything');
  String get clearAllSub => t('ছাত্র, ব্যাচ, নোট সব মুছে যাবে। ফিরিয়ে আনার একমাত্র উপায় ব্যাকআপ ফাইল।',
      'Students, batches and notes all go. The only way back is a backup file.');
  String get clearAllTitle => t('সব মুছে ফেলবেন?', 'Delete everything?');
  String get clearAllBody => t('এটা আর ফেরানো যাবে না। আগে ব্যাকআপ ফাইল তৈরি করে রাখুন।',
      'This cannot be undone. Create a backup file first.');
  String get clearAllYes => t('সব মুছুন', 'Delete everything');
  String get cleared => t('সব তথ্য মুছে ফেলা হয়েছে।', 'Everything has been deleted.');
  String get behaviourEntries => t('আচরণের এন্ট্রি', 'Behaviour entries');
  String get about => t(
      'ছাত্রের পড়াশোনা, আচরণ আর খুঁটিনাটি এক জায়গায় রাখার জন্য একটি সম্পূর্ণ অফলাইন অ্যাপ। কোনো লগইন নেই, সার্ভারে কিছু যায় না। সব তথ্য শুধু আপনার ডিভাইসে থাকে।',
      'A completely offline app for keeping a student’s studies, behaviour and details in one place. No login, nothing sent to a server, everything stays on your device.');
  String get version => t('সংস্করণ', 'Version');
  /// The one line where the app makes a promise about his students' data, so
  /// it says what is true where he is reading it: a browser tab or his phone.
  String get webFooter => kIsWeb
      ? t(
          'সব তথ্য শুধু আপনার ব্রাউজারে জমা থাকে, কোথাও পাঠানো হয় না। তাই অন্য কারও দেখা পেজে সত্যিকারের ছাত্রের নাম না লেখাই ভালো।',
          'Everything is kept only in your browser and never sent anywhere. So avoid real student names on a page anyone else can open.')
      : t('সব তথ্য শুধু এই ফোনে জমা থাকে, কোথাও পাঠানো হয় না।',
          'Everything is kept only on this phone and never sent anywhere.');

  String get undoRestore => t('আগের তথ্য ফিরিয়ে আনুন', 'Bring back the previous data');
  String undoRestoreSub(String when) => t(
      'সর্বশেষ ফেরানোর আগে যা ছিল ($when)', 'What was here before the last restore ($when)');
  String get undoRestoreTitle => t('আগের তথ্য ফিরিয়ে আনবেন?', 'Bring back the previous data?');
  String get undoRestoreBody => t(
      'এখন যা আছে তার জায়গায় শেষ ফেরানোর আগের তথ্য বসবে। এখনকার তথ্য আর থাকবে না, তাই দরকার হলে আগে ব্যাকআপ রাখুন।',
      'This replaces what is here now with the data from before the last restore. What is here now will be gone, so make a backup first if you need it.');
  String get undoRestoreYes => t('ফিরিয়ে আনুন', 'Bring it back');
  String get undoRestoreDone =>
      t('আগের তথ্য ফিরিয়ে আনা হয়েছে।', 'The previous data is back.');
  String get storageBlocked => t(
      'এই পেজের ভেতরে ব্রাউজার স্টোরেজ বন্ধ আছে, তাই লেখা নিজে থেকে সেভ হবে না। কাজ চালিয়ে যেতে পারবেন, কিন্তু শেষে অবশ্যই ব্যাকআপ ফাইল নামিয়ে রাখুন। পেজটি নতুন ট্যাবে খুললে সাধারণত সেভ কাজ করে।',
      'Browser storage is blocked inside this page, so entries will not save by themselves. You can keep working, but download a backup file before you leave. Opening the page in a new tab usually lets saving work.');

  String get newBatch => t('নতুন ব্যাচ', 'New batch');
  String get editBatch => t('ব্যাচ সম্পাদনা', 'Edit batch');
  String get batchName => t('ব্যাচের নাম', 'Batch name');
  String get batchSubject => t('বিষয় (ঐচ্ছিক)', 'Subject (optional)');
  String get batchTime => t('সময় (ঐচ্ছিক)', 'Time (optional)');
  String get batchTimeHint => t('যেমন: শনি-সোম সন্ধ্যা ৬টা', 'For example: Sat-Mon, 6 pm');
  String get batchEmpty => t('ব্যাচ তৈরি করুন', 'Create a batch');
  String get batchEmptyBody => t(
      'একই সময়ে যাদের একসাথে পড়ান, তাদের একটি ব্যাচে রাখুন। তাহলে ব্যাচের গড় অবস্থা আর দুর্বল বিষয় একনজরে দেখা যাবে।',
      'Put the students you teach together into a batch, and its average picture and weakest subjects appear at a glance.');
  String get addBatch => t('ব্যাচ যোগ করুন', 'Add a batch');
  String get deleteBatchTitle => t('ব্যাচ মুছে ফেলবেন?', 'Delete this batch?');
  String deleteBatchBody(String name, int count) => t(
      '$name মুছে গেলে এর ${n(count)} জন ছাত্র "ব্যাচ নেই"-তে চলে যাবে। ছাত্রদের তথ্য মুছবে না।',
      'Deleting $name moves its $count ${count == 1 ? 'student' : 'students'} to "No batch". Their records are not deleted.');
  String get subjectOptional => t('বিষয়', 'Subject');

  String get sortBy => t('সাজান', 'Sort');
  String get byName => t('নাম', 'Name');
  String get byBatch => t('ব্যাচ', 'Batch');
  String get byAttention => t('নজর', 'Attention');
  String get batchStudents => t('ব্যাচের ছাত্রছাত্রী', 'Students in this batch');
  String get latestEntry => t('শেষ এন্ট্রি', 'Last entry');
  String get noEntryYet => t('এখনও এন্ট্রি নেই', 'No entry yet');
  String get batchDetails => t('ব্যাচের তথ্য', 'Batch details');

  String get dailyMarking => t('আজকের হাজিরা', 'Daily marking');
  String get dailyMarkingSub => t('এক ট্যাপে সবার উপস্থিতি আর রেটিং', 'Attendance and a rating for everyone in one go');
  String get present => t('এসেছে', 'Present');
  String get absent => t('আসেনি', 'Absent');
  String get saved => t('সংরক্ষণ হয়েছে', 'Saved');
  String get undo => t('ফিরিয়ে নিন', 'Undo');
  String get undone => t('ফিরিয়ে নেওয়া হয়েছে', 'Undone');
  String get entryRemoved => t('এন্ট্রি মুছে দেওয়া হয়েছে', 'Entry removed');
  String get allPresent => t('সবাই এসেছে', 'Everyone present');
  String get quickRating => t('আজকের রেটিং', "Today's rating");
  String get chooseBatch => t('ব্যাচ বেছে নিন', 'Choose a batch');
  String get noStudentsInBatch => t('এই ব্যাচে এখনও কোনো ছাত্র নেই', 'No students in this batch yet');
  String get absentLast => t('শেষ দিনে অনুপস্থিত', 'Absent last day');
  String absentToday(int count) => t('আজ ${n(count)} জন অনুপস্থিত', '$count absent today');
  String absencesCount(int count) => t(
      'অনুপস্থিত ${n(count)} দিন',
      'Absent $count ${count == 1 ? 'day' : 'days'}');
  String get callGuardian => t('ফোন করুন', 'Call');
  String get callFailed => t('ফোন করা গেল না', 'Could not open the dialler');
  String get reportLogTitle => t('অভিভাবককে পাঠানো রিপোর্ট', 'Reports sent to guardians');
  String get reportLogSub =>
      t('কোন রিপোর্ট, কখন পাঠানো হয়েছে', 'Which report went out, and when');
  String get reportLogEmpty => t('এখনও কোনো রিপোর্ট পাঠানো হয়নি', 'No report sent yet');
  String reportLogRow(String date) => t('$date তারিখের রিপোর্ট', 'Report for $date');
  String get sentOn => t('পাঠানো', 'Sent');
  String get noNumber => t('নম্বর ছাড়া', 'No number');
  String clock(DateTime d) {
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return n('$hh:$mm');
  }

  String get markToday => t('আজকের হাজিরা নিন', "Mark today's class");

  /// "১ম ব্যাচ: আজ ৫ জনের এন্ট্রি বাকি" / "Batch 1: 5 with no entry today".
  /// Without a batch name it covers every batch he is marking today.
  String pendingTodayTitle(int count, String? batchName) {
    final body = t(
        'আজ ${n(count)} জনের এন্ট্রি বাকি',
        '$count ${count == 1 ? 'student has' : 'students have'} no entry today');
    return batchName == null ? body : '$batchName: $body';
  }

  String get pendingTodaySub => t('ট্যাপ করে বাকিদের এন্ট্রি দিন', 'Tap to mark the ones left');
  String get pendingTodaySheetTitle => t('আজ কার কার এন্ট্রি বাকি', 'Who is left today');
  String onlyPendingHeader(int count) =>
      t('শুধু বাকি ${n(count)} জন', 'Only the $count left');
  /// The register starts with everyone present, so the footer says what
  /// saving will do instead of claiming nothing has been marked.
  String get allPresentDefault => t('সবাইকে উপস্থিত ধরা হয়েছে', 'Everyone is marked present');
  String get correctAbsentees =>
      t('যারা আসেনি, তাদের অনুপস্থিত করুন', 'Mark anyone absent who did not come');
  String get noneMarked => t('কাউকে এখনও মার্ক করা হয়নি', 'Nobody marked yet');
  String markedCount(String label, int count) =>
      t('$label: ${n(count)} জন', '$label: $count');
}

/// Bengali genitive. The suffix joins the name: after a vowel or a vowel sign
/// it is র (দের, সীতার), otherwise ের (রাহুলের). Names are written with it far
/// more often than without, so a hyphenated "-এর" reads wrong every time.
String bnGenitive(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return name;
  const vowels = 'অআইঈউঊঋএঐওঔািীুূৃেৈোৌ';
  final last = String.fromCharCode(trimmed.runes.last);
  return vowels.contains(last) ? '$trimmedর' : '$trimmedের';
}
