import 'package:flutter/material.dart';

import '../../domain/symptom_catalog.dart';
import '../../data/app_repository.dart';

typedef SaveDailyLog = Future<void> Function({
  required DateTime date,
  required int flowLevel,
  required Set<String> symptoms,
  required int? mood,
  required int? energy,
  required double? sleepHours,
  required double? weightKg,
  required int? activityMinutes,
  required String? notes,
  required String? meds,
});

Future<bool?> showFullLogSheet(
  BuildContext context, {
  required DateTime date,
  required int initialFlow,
  SavedDailyLog? initialLog,
  required SaveDailyLog onSave,
}) => showModalBottomSheet<bool?>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => _FullLogSheet(
    date: date,
    initialFlow: initialFlow,
    initialLog: initialLog,
    onSave: onSave,
  ),
);

class _FullLogSheet extends StatefulWidget {
  const _FullLogSheet({
    required this.date,
    required this.initialFlow,
    required this.initialLog,
    required this.onSave,
  });

  final DateTime date;
  final int initialFlow;
  final SavedDailyLog? initialLog;
  final SaveDailyLog onSave;

  @override
  State<_FullLogSheet> createState() => _FullLogSheetState();
}

class _FullLogSheetState extends State<_FullLogSheet> {
  static const _flowLabels = [
    'Tidak ada',
    'Flek',
    'Ringan',
    'Sedang',
    'Banyak',
  ];
  final _notes = TextEditingController();
  final _meds = TextEditingController();
  Set<String> _symptoms = {};
  int _flow = 0;
  int? _mood;
  int? _energy;
  double? _sleep;
  double? _weight;
  int? _activity;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _flow = widget.initialFlow;
    final initial = widget.initialLog;
    if (initial != null) {
      _symptoms = Set.of(initial.symptoms);
      _mood = initial.mood;
      _energy = initial.energy;
      _sleep = initial.sleepHours;
      _weight = initial.weightKg;
      _activity = initial.activityMinutes;
      _notes.text = initial.notes ?? '';
      _meds.text = initial.meds ?? '';
    }
  }

  @override
  void dispose() {
    _notes.dispose();
    _meds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      16,
      20,
      16 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Expanded(
          child: ListView(
            children: [
              Text(
                'Catatan lengkap',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),
              Text(
                '${widget.date.day} ${_monthName(widget.date.month)} ${widget.date.year}',
              ),
              const SizedBox(height: 20),
              _sectionTitle(context, 'Aliran haid'),
              Wrap(
                spacing: 8,
                children: List.generate(
                  _flowLabels.length,
                  (index) => ChoiceChip(
                    label: Text(_flowLabels[index]),
                    selected: _flow == index,
                    onSelected: (_) => setState(() => _flow = index),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _sectionTitle(context, 'Gejala'),
              Builder(
                builder: (context) {
                  // Aksen sage — beda dari chip aliran (clay).
                  final sage =
                      Theme.of(context).brightness == Brightness.dark
                      ? const Color(0xFFA9C6B0)
                      : const Color(0xFF73907B);
                  return Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: symptomCatalog.entries
                        .map(
                          (entry) => FilterChip(
                            label: Text(entry.value),
                            selected: _symptoms.contains(entry.key),
                            onSelected: (selected) => setState(() {
                              _symptoms = selected
                                  ? {..._symptoms, entry.key}
                                  : ({..._symptoms}..remove(entry.key));
                            }),
                            selectedColor: sage.withValues(alpha: .18),
                            checkmarkColor: sage,
                            side: BorderSide(
                              color: _symptoms.contains(entry.key)
                                  ? sage
                                  : Theme.of(context).colorScheme.outlineVariant,
                            ),
                            labelStyle: TextStyle(
                              color: _symptoms.contains(entry.key)
                                  ? sage
                                  : null,
                            ),
                          ),
                        )
                        .toList(growable: false),
                  );
                },
              ),
              const SizedBox(height: 20),
              _rating(
                context,
                'Suasana hati',
                _mood,
                (value) => setState(() => _mood = value),
              ),
              _rating(
                context,
                'Energi',
                _energy,
                (value) => setState(() => _energy = value),
              ),
              const SizedBox(height: 12),
              _sectionTitle(context, 'Tidur'),
              Row(
                children: [
                  const Expanded(child: Text('Catat durasi tidur')),
                  Switch(
                    value: _sleep != null,
                    onChanged: (value) =>
                        setState(() => _sleep = value ? 8 : null),
                  ),
                ],
              ),
              if (_sleep != null)
                Row(
                  children: [
                    const Text('0 j'),
                    Expanded(
                      child: Slider(
                        value: _sleep!,
                        min: 0,
                        max: 24,
                        divisions: 48,
                        label: '${_sleep!.toStringAsFixed(1)} jam',
                        onChanged: (value) => setState(() => _sleep = value),
                      ),
                    ),
                    SizedBox(
                      width: 52,
                      child: Text(
                        '${_sleep!.toStringAsFixed(1)} j',
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                )
              else
                Text(
                  'Belum dicatat',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              const SizedBox(height: 12),
              _sectionTitle(context, 'Berat badan'),
              Row(
                children: [
                  const Expanded(child: Text('Catat berat badan')),
                  Switch(
                    value: _weight != null,
                    onChanged: (value) =>
                        setState(() => _weight = value ? 60 : null),
                  ),
                ],
              ),
              if (_weight != null)
                Row(
                  children: [
                    const Text('30'),
                    Expanded(
                      child: Slider(
                        value: _weight!,
                        min: 30,
                        max: 250,
                        divisions: 440,
                        label: '${_weight!.toStringAsFixed(1)} kg',
                        onChanged: (value) => setState(() => _weight = value),
                      ),
                    ),
                    SizedBox(
                      width: 58,
                      child: Text(
                        '${_weight!.toStringAsFixed(1)} kg',
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                )
              else
                Text(
                  'Belum dicatat',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              const SizedBox(height: 12),
              _sectionTitle(context, 'Aktivitas fisik'),
              Row(
                children: [
                  const Expanded(child: Text('Catat aktivitas fisik')),
                  Switch(
                    value: _activity != null,
                    onChanged: (value) =>
                        setState(() => _activity = value ? 30 : null),
                  ),
                ],
              ),
              if (_activity != null)
                Row(
                  children: [
                    const Text('0'),
                    Expanded(
                      child: Slider(
                        value: _activity!.toDouble(),
                        min: 0,
                        max: 180,
                        divisions: 36,
                        label: '$_activity menit',
                        onChanged: (value) =>
                            setState(() => _activity = value.round()),
                      ),
                    ),
                    SizedBox(
                      width: 58,
                      child: Text(
                        '$_activity mnt',
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                )
              else
                Text(
                  'Belum dicatat',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              const SizedBox(height: 12),
              _sectionTitle(context, 'Obat'),
              TextField(
                controller: _meds,
                maxLength: 300,
                decoration: const InputDecoration(
                  hintText: 'Opsional — mis. Ibuprofen 400 mg',
                ),
              ),
              const SizedBox(height: 12),
              _sectionTitle(context, 'Catatan pribadi'),
              TextField(
                controller: _notes,
                maxLength: 1000,
                maxLines: 3,
                decoration: const InputDecoration(hintText: 'Opsional'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? 'Menyimpan…' : 'Simpan catatan'),
          ),
        ),
      ],
    ),
  );

  Widget _sectionTitle(BuildContext context, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      value,
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(fontWeight: FontWeight.w700),
    ),
  );

  Widget _rating(
    BuildContext context,
    String title,
    int? selected,
    ValueChanged<int?> onChanged,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _sectionTitle(context, title),
      Wrap(
        spacing: 8,
        children: [
          for (var value = 1; value <= 5; value += 1)
            ChoiceChip(
              label: Text('$value · ${_ratingLabel(value)}'),
              selected: selected == value,
              onSelected: (_) => onChanged(selected == value ? null : value),
            ),
        ],
      ),
      const SizedBox(height: 12),
    ],
  );

  String _ratingLabel(int value) => switch (value) {
    1 => 'rendah',
    2 => 'agak rendah',
    3 => 'sedang',
    4 => 'baik',
    _ => 'tinggi',
  };

  static const _months = [
    '',
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  String _monthName(int month) => _months[month];

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await widget.onSave(
        date: widget.date,
        flowLevel: _flow,
        symptoms: Set.unmodifiable(_symptoms),
        mood: _mood,
        energy: _energy,
        sleepHours: _sleep,
        weightKg: _weight,
        activityMinutes: _activity,
        notes: _notes.text,
        meds: _meds.text,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Belum bisa menyimpan catatan. Coba lagi.'),
        ),
      );
    }
  }
}
