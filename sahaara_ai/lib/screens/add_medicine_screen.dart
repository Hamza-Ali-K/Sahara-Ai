import 'package:flutter/material.dart';

import '../models/medicine.dart';
import '../theme.dart';
import '../validators.dart';
import '../widgets/app_scope.dart';
import '../widgets/art.dart';

class AddMedicineScreen extends StatefulWidget {
  const AddMedicineScreen({super.key});

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _dosage = TextEditingController();
  final _notes = TextEditingController();
  MedType _type = MedType.tablet;
  MealTiming _meal = MealTiming.anytime;
  TimeOfDay _time = TimeOfDay(hour: (DateTime.now().hour + 1) % 24, minute: 0);
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _dosage.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: _time,
      helpText: 'Select reminder time',
    );
    if (t != null) setState(() => _time = t);
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    final app = AppScope.of(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    final err = await app.addMedicine(
      name: _name.text,
      dosage: _dosage.text,
      type: _type,
      meal: _meal,
      hour: _time.hour,
      minute: _time.minute,
      notes: _notes.text,
    );
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _busy = false;
        _error = err;
      });
      return;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('${_name.text.trim()} added to your schedule.')));
    navigator.pop();
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text('Add medicine',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22)),
      ),
      extendBodyBehindAppBar: true,
      body: Backdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 64, 20, 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: SoftCard(
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Art('pillbox', width: 96),
                            const SizedBox(width: 14),
                            const Expanded(
                              child: Text(
                                "Fill in the details and we'll show it on your dashboard.",
                                style: TextStyle(fontSize: 16, color: Palette.inkSoft),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        if (_error != null) ErrorBanner(_error!),
                        _label('Medicine name'),
                        TextFormField(
                          controller: _name,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          style: const TextStyle(fontSize: 18),
                          decoration: const InputDecoration(
                            hintText: 'e.g. Metformin',
                            prefixIcon: Icon(Icons.medication_rounded),
                          ),
                          validator: (v) =>
                              validateRequired(v, 'Please enter the medicine name.', min: 2),
                        ),
                        const SizedBox(height: 16),
                        _label('Dosage'),
                        TextFormField(
                          controller: _dosage,
                          textInputAction: TextInputAction.next,
                          style: const TextStyle(fontSize: 18),
                          decoration: const InputDecoration(
                            hintText: 'e.g. 500 mg, 1 tablet, 10 ml',
                            prefixIcon: Icon(Icons.scale_rounded),
                          ),
                          validator: (v) => validateRequired(v, 'Please enter the dosage.'),
                        ),
                        const SizedBox(height: 16),
                        _label('Type'),
                        Row(
                          children: [
                            for (final t in MedType.values)
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(right: t == MedType.values.last ? 0 : 8),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(18),
                                    onTap: () => setState(() => _type = t),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 150),
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                      decoration: BoxDecoration(
                                        color: _type == t
                                            ? Palette.teal.withOpacity(0.10)
                                            : const Color(0xFFF4FAF9),
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(
                                          color: _type == t
                                              ? Palette.teal
                                              : const Color(0xFFCFE3E1),
                                          width: _type == t ? 2.6 : 1.5,
                                        ),
                                      ),
                                      child: Column(
                                        children: [
                                          Art(t.name, width: 44, height: 44),
                                          const SizedBox(height: 4),
                                          Text(t.label,
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: _type == t
                                                    ? FontWeight.w800
                                                    : FontWeight.w600,
                                              )),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _label('Reminder time'),
                        InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: _pickTime,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF4FAF9),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: const Color(0xFFCFE3E1), width: 1.5),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.alarm_rounded, color: Palette.teal, size: 28),
                                const SizedBox(width: 12),
                                Text(_time.format(context),
                                    style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w800,
                                        color: Palette.teal)),
                                const Spacer(),
                                const Text('Change',
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: Palette.tealMid)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _label('When to take'),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final m in MealTiming.values)
                              ChoiceChip(
                                label: Text(m.label),
                                labelStyle: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: _meal == m ? Colors.white : Palette.ink,
                                ),
                                selected: _meal == m,
                                selectedColor: Palette.teal,
                                backgroundColor: const Color(0xFFF4FAF9),
                                showCheckmark: false,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                onSelected: (_) => setState(() => _meal = m),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _label('Notes (optional)'),
                        TextFormField(
                          controller: _notes,
                          maxLines: 2,
                          maxLength: 120,
                          style: const TextStyle(fontSize: 17),
                          decoration: const InputDecoration(
                            hintText: 'e.g. Take with a glass of water',
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _busy ? null : _save,
                            icon: const Icon(Icons.check_rounded),
                            label: const Text('Save medicine'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
