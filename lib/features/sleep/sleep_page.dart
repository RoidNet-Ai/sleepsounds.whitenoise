import 'package:material_ui/material_ui.dart';

import 'sleep_calc.dart';

String sleepLabel(BuildContext c) =>
    Localizations.localeOf(c).languageCode == 'ar' ? 'النوم' : 'Sleep times';

class SleepPage extends StatefulWidget {
  const SleepPage({super.key});
  @override
  State<SleepPage> createState() => _SleepPageState();
}

class _SleepPageState extends State<SleepPage> {
  bool _wake = true;
  TimeOfDay _time = const TimeOfDay(hour: 7, minute: 0);
  int _age = 30, _latency = 15;
  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    String t(String en, String arabic) => ar ? arabic : en;
    final need = sleepHours(_age);
    final eligible = [
      for (var n = 1; n <= 9; n++)
        if (n * 1.5 >= need.$1 &&
            (need.$2 == null ? n * 1.5 <= 9 : n * 1.5 <= need.$2!))
          n,
    ];
    final minutes = _time.hour * 60 + _time.minute;
    return Scaffold(
      appBar: AppBar(
        title: Text(t('Bedtime and wake time', 'وقت النوم والاستيقاظ')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            t(
              'Plan enough sleep first. A 90-minute cycle is only an approximation.',
              'خطط لنوم كاف أولا. دورة 90 دقيقة مجرد تقريب.',
            ),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(
                value: true,
                label: Text(t('Find bedtime', 'موعد النوم')),
              ),
              ButtonSegment(
                value: false,
                label: Text(t('Find wake time', 'موعد الاستيقاظ')),
              ),
            ],
            selected: {_wake},
            onSelectionChanged: (v) => setState(() => _wake = v.first),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            initialValue: _age,
            decoration: InputDecoration(
              labelText: t('Age group', 'الفئة العمرية'),
            ),
            items: [
              for (final pair in [
                (8, '6-12'),
                (15, '13-17'),
                (30, '18-60'),
                (62, '61-64'),
                (70, '65+'),
              ])
                DropdownMenuItem(value: pair.$1, child: Text(pair.$2)),
            ],
            onChanged: (v) => setState(() => _age = v ?? 30),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            key: const Key('sleepTime'),
            icon: const Icon(Icons.schedule),
            label: Text(
              '${t(_wake ? 'Wake at' : 'Go to bed at', _wake ? 'الاستيقاظ في' : 'الذهاب للنوم في')} ${clockText(minutes)}',
            ),
            onPressed: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: _time,
              );
              if (picked != null && mounted) setState(() => _time = picked);
            },
          ),
          DropdownButtonFormField<int>(
            initialValue: _latency,
            decoration: InputDecoration(
              labelText: t(
                'Minutes to fall asleep (your estimate)',
                'دقائق حتى النوم (تقديرك)',
              ),
            ),
            items: [
              for (final n in [0, 5, 10, 15, 20, 30, 45, 60])
                DropdownMenuItem(value: n, child: Text('$n')),
            ],
            onChanged: (v) => setState(() => _latency = v ?? 15),
          ),
          const SizedBox(height: 16),
          Text(
            t(
              'CDC daily sleep need: ${need.$2 == null ? '7+' : '${need.$1}-${need.$2}'} hours.',
              'الحاجة اليومية حسب CDC: ${need.$2 == null ? '7+' : '${need.$1}-${need.$2}'} ساعة.',
            ),
          ),
          for (final n in eligible)
            Card(
              child: ListTile(
                title: Text(
                  clockText(
                    _wake
                        ? bedtime(minutes, n, _latency)
                        : wakeTime(minutes, n, _latency),
                  ),
                  textDirection: TextDirection.ltr,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                subtitle: Text(
                  t(
                    '${n * 1.5} hours asleep, $n approximate cycles',
                    '${n * 1.5} ساعة نوم، $n دورات تقريبية',
                  ),
                ),
              ),
            ),
          Text(
            t(
              'Times wrap to the previous or next day. This does not set an alarm. The default 15 minutes to fall asleep is an editable planning assumption, not a medical rule. Adult suggestions show up to 9 hours; CDC says 7 or more for ages 18-60.',
              'قد تقع الأوقات في اليوم السابق أو التالي. لا يضبط هذا منبها. الدقائق الـ15 الافتراضية حتى النوم افتراض تخطيطي قابل للتعديل وليس قاعدة طبية. اقتراحات البالغين حتى 9 ساعات؛ توصي CDC بسبع ساعات أو أكثر لعمر 18-60.',
            ),
          ),
          const Divider(height: 32),
          Text(
            t('Daily sleep reference (CDC)', 'مرجع النوم اليومي (CDC)'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          for (final row in [
            ('0-3 months', '0-3 أشهر', '14-17'),
            ('4-12 months', '4-12 شهرا', '12-16'),
            ('1-2 years', '1-2 سنة', '11-14'),
            ('3-5 years', '3-5 سنوات', '10-13'),
            ('6-12 years', '6-12 سنة', '9-12'),
            ('13-17 years', '13-17 سنة', '8-10'),
            ('18-60 years', '18-60 سنة', '7+'),
            ('61-64 years', '61-64 سنة', '7-9'),
            ('65+ years', '65+ سنة', '7-8'),
          ])
            ListTile(
              dense: true,
              title: Text(ar ? row.$2 : row.$1),
              trailing: Text('${row.$3} ${t('hours', 'ساعة')}'),
            ),
          Text(
            t(
              'Infant, toddler and preschool totals include naps (4 months to 5 years). This cycle planner is not for infants. Sleep cycles vary, and a calculated time does not guarantee waking refreshed. Talk to a healthcare provider about ongoing sleep problems.',
              'تشمل مجاميع الرضع والصغار وما قبل المدرسة القيلولة (4 أشهر إلى 5 سنوات). مخطط الدورات ليس للرضع. تختلف الدورات ولا يضمن الوقت المحسوب الاستيقاظ بنشاط. استشر مقدم رعاية صحية لمشاكل النوم المستمرة.',
            ),
          ),
          const SizedBox(height: 12),
          const SelectableText(
            'CDC: https://cdc.gov/sleep/about/\nNSF: https://www.thensf.org/what-are-the-sleep-stages/',
          ),
          Text(
            t(
              'Arabic is not native-reviewed.',
              'النص العربي غير مراجَع من متحدث أصلي.',
            ),
          ),
        ],
      ),
    );
  }
}
