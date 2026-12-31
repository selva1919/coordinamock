import 'package:material_ui/material_ui.dart';

import '../models/festival_models.dart';
import '../providers/festival_controller.dart';

class AddFestivalFormScreen extends StatefulWidget {
  const AddFestivalFormScreen({
    super.key,
    required this.controller,
    this.existingPlan,
  });

  final FestivalController controller;
  final FestivalPlan? existingPlan;

  @override
  State<AddFestivalFormScreen> createState() => _AddFestivalFormScreenState();
}

class _AddFestivalFormScreenState extends State<AddFestivalFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _budgetCtrl = TextEditingController();
  final _guestsCtrl = TextEditingController(text: '150');
  final _descriptionCtrl = TextEditingController();
  bool _setAsActive = false;

  bool get _isEditing => widget.existingPlan != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingPlan;
    if (existing != null) {
      _nameCtrl.text = existing.name;
      _dateCtrl.text = existing.dateRange;
      _locationCtrl.text = existing.venue;
      _budgetCtrl.text = existing.budgetEstimate.replaceAll('\$', '');
      _guestsCtrl.text = '${existing.expectedGuests}';
      _descriptionCtrl.text = existing.description;
      _setAsActive = existing.isActive;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _dateCtrl.dispose();
    _locationCtrl.dispose();
    _budgetCtrl.dispose();
    _guestsCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 14)),
      firstDate: now,
      lastDate: DateTime(now.year + 3),
    );
    if (picked == null || !mounted) return;
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    setState(() {
      _dateCtrl.text = '${months[picked.month - 1]} ${picked.day}, ${picked.year}';
    });
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final budgetRaw = _budgetCtrl.text.trim();
    final formattedBudget =
        budgetRaw.isEmpty ? '' : (budgetRaw.startsWith('\$') ? budgetRaw : '\$$budgetRaw');
    final guests = int.tryParse(_guestsCtrl.text.trim()) ?? 150;

    final existing = widget.existingPlan;
    if (existing != null) {
      widget.controller.updatePlan(
        existing.copyWith(
          name: _nameCtrl.text.trim(),
          dateRange: _dateCtrl.text.trim(),
          venue: _locationCtrl.text.trim(),
          budgetEstimate: formattedBudget,
          expectedGuests: guests,
          description: _descriptionCtrl.text.trim(),
          isActive: _setAsActive,
        ),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Updated "${_nameCtrl.text.trim()}"'),
        ),
      );
    } else {
      widget.controller.addPlan(
        name: _nameCtrl.text,
        dateRange: _dateCtrl.text,
        venue: _locationCtrl.text,
        budgetEstimate: formattedBudget,
        expectedGuests: guests,
        description: _descriptionCtrl.text,
        setActive: _setAsActive,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Added "${_nameCtrl.text.trim()}"'),
        ),
      );
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit festival plan' : 'Add festival details'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Festival overview',
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _nameCtrl,
                      textCapitalization: TextCapitalization.words,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Festival name is required'
                          : null,
                      decoration: const InputDecoration(
                        labelText: 'Festival name',
                        hintText: 'e.g. Harvest Street Fair',
                        prefixIcon: Icon(Icons.celebration_outlined),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _dateCtrl,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Please select or enter a date'
                          : null,
                      decoration: InputDecoration(
                        labelText: 'Date',
                        hintText: 'Select date or enter range',
                        prefixIcon: const Icon(Icons.calendar_today_outlined),
                        suffixIcon: IconButton(
                          tooltip: 'Pick date',
                          onPressed: _pickDate,
                          icon: Icon(Icons.date_range, color: colors.primary),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _locationCtrl,
                      textCapitalization: TextCapitalization.words,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Location is required'
                          : null,
                      decoration: const InputDecoration(
                        labelText: 'Location',
                        hintText: 'e.g. Maple Street Square',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Budget & description',
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _budgetCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Budget',
                              hintText: '2000',
                              prefixIcon:
                                  Icon(Icons.account_balance_wallet_outlined),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _guestsCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Guests',
                              hintText: '150',
                              prefixIcon: Icon(Icons.people_outline),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _descriptionCtrl,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Add a brief description'
                          : null,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        hintText:
                            'Outline activities, stalls, timings, and highlights.',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Set as active festival'),
                      subtitle: const Text('Show on the Home overview banner'),
                      value: _setAsActive,
                      onChanged: (value) =>
                          setState(() => _setAsActive = value),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check_circle_outline),
              label: Text(
                _isEditing ? 'Update festival plan' : 'Save festival plan',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
