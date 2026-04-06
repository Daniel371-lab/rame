import 'package:flutter/material.dart';
import '../models/reminder_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_translations.dart';

class NewReminderScreen extends StatefulWidget {
  final ReminderModel? reminder;

  const NewReminderScreen({super.key, this.reminder});

  @override
  State<NewReminderScreen> createState() => _NewReminderScreenState();
}

class _NewReminderScreenState extends State<NewReminderScreen> {
  final _titleController = TextEditingController();
  ReminderType _type = ReminderType.once;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  TimeOfDay? _endTime;
  int _intervalMinutes = 60;
  bool _repeatDaily = false;

  List<Map<String, dynamic>> get _intervalOptions => [
    {'label': t('interval_30', context), 'value': 30},
    {'label': t('interval_45', context), 'value': 45},
    {'label': t('interval_60', context), 'value': 60},
    {'label': t('interval_90', context), 'value': 90},
    {'label': t('interval_120', context), 'value': 120},
    {'label': t('interval_180', context), 'value': 180},
    {'label': t('interval_240', context), 'value': 240},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.reminder != null) {
      _titleController.text = widget.reminder!.title;
      _type = widget.reminder!.type;
      _selectedDate = widget.reminder!.dateTime;
      _selectedTime = TimeOfDay.fromDateTime(widget.reminder!.dateTime);
      _intervalMinutes = widget.reminder!.intervalMinutes ?? 60;
      _repeatDaily = widget.reminder!.repeatDaily;
      if (widget.reminder!.intervalEnd != null) {
        _endTime = TimeOfDay.fromDateTime(widget.reminder!.intervalEnd!);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.primary,
            onPrimary: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime({bool isEnd = false}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isEnd
          ? (_endTime ?? TimeOfDay.now())
          : (_selectedTime ?? TimeOfDay.now()),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.primary,
            onPrimary: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        if (isEnd) {
          _endTime = picked;
        } else {
          _selectedTime = picked;
        }
      });
    }
  }

  String _formatDate(DateTime date) {
    final months = t('months_short', context).split('|');
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatTime(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  void _save() {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t('reminder_title_required', context))),
      );
      return;
    }

    if (_type != ReminderType.daily && _selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t('reminder_date_required', context))),
      );
      return;
    }

    if (_selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t('reminder_time_required', context))),
      );
      return;
    }

    final now = DateTime.now();
    final baseDate =
        _type == ReminderType.daily ? now : _selectedDate!;

    final dateTime = DateTime(
      baseDate.year,
      baseDate.month,
      baseDate.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    DateTime? intervalEnd;
    if (_type == ReminderType.interval && _endTime != null) {
      intervalEnd = DateTime(
        baseDate.year,
        baseDate.month,
        baseDate.day,
        _endTime!.hour,
        _endTime!.minute,
      );
    }

    final reminder = ReminderModel(
      id: widget.reminder?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      dateTime: dateTime,
      isCompleted: widget.reminder?.isCompleted ?? false,
      createdAt: widget.reminder?.createdAt ?? DateTime.now(),
      type: _type,
      intervalMinutes:
          _type == ReminderType.interval ? _intervalMinutes : null,
      intervalEnd: intervalEnd,
      repeatDaily: _repeatDaily,
    );

    Navigator.pop(context, reminder);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.reminder != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isEditing
              ? t('edit_reminder', context)
              : t('new_reminder', context),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _save,
            child: Text(
              t('save', context),
              style: const TextStyle(
                color: AppColors.gold,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t('title', context),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                hintText: t('reminder_hint', context),
                hintStyle:
                    const TextStyle(color: AppColors.textMuted),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                      color: AppColors.primary, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              t('reminder_type', context),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _TypeButton(
                  label: t('reminder_once', context),
                  isSelected: _type == ReminderType.once,
                  onTap: () =>
                      setState(() => _type = ReminderType.once),
                ),
                const SizedBox(width: 8),
                _TypeButton(
                  label: t('reminder_interval', context),
                  isSelected: _type == ReminderType.interval,
                  onTap: () =>
                      setState(() => _type = ReminderType.interval),
                ),
                const SizedBox(width: 8),
                _TypeButton(
                  label: t('reminder_daily', context),
                  isSelected: _type == ReminderType.daily,
                  onTap: () =>
                      setState(() => _type = ReminderType.daily),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (_type != ReminderType.daily) ...[
              Text(
                t('date', context),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _pickDate,
                child: _PickerTile(
                  icon: Icons.calendar_today_outlined,
                  label: _selectedDate != null
                      ? _formatDate(_selectedDate!)
                      : t('pick_date', context),
                  hasValue: _selectedDate != null,
                  onClear: () =>
                      setState(() => _selectedDate = null),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              _type == ReminderType.interval
                  ? t('start_time', context)
                  : t('time', context),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () => _pickTime(),
              child: _PickerTile(
                icon: Icons.access_time_outlined,
                label: _selectedTime != null
                    ? _formatTime(_selectedTime!)
                    : t('pick_time', context),
                hasValue: _selectedTime != null,
                onClear: () =>
                    setState(() => _selectedTime = null),
              ),
            ),
            if (_type == ReminderType.interval) ...[
              const SizedBox(height: 16),
              Text(
                t('interval', context),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: DropdownButton<int>(
                  value: _intervalMinutes,
                  isExpanded: true,
                  underline: const SizedBox(),
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                  items: _intervalOptions
                      .map((o) => DropdownMenuItem<int>(
                            value: o['value'] as int,
                            child: Text(o['label'] as String),
                          ))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _intervalMinutes = val);
                    }
                  },
                ),
              ),
              const SizedBox(height: 16),
              Text(
                t('end_time_optional', context),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => _pickTime(isEnd: true),
                child: _PickerTile(
                  icon: Icons.access_time_outlined,
                  label: _endTime != null
                      ? _formatTime(_endTime!)
                      : t('pick_end_time', context),
                  hasValue: _endTime != null,
                  onClear: () => setState(() => _endTime = null),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: _repeatDaily
                      ? AppColors.primary.withOpacity(0.08)
                      : AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _repeatDaily
                        ? AppColors.primary
                        : AppColors.border,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.repeat_rounded,
                        color: AppColors.primary, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        t('repeat_daily', context),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Switch(
                      value: _repeatDaily,
                      onChanged: (val) =>
                          setState(() => _repeatDaily = val),
                      activeColor: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ],
            if (_type == ReminderType.daily) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline,
                        color: AppColors.primary, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        t('daily_reminder_info', context),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.primaryDeep,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TypeButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TypeButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary
                : AppColors.primaryLight,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color:
                  isSelected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool hasValue;
  final VoidCallback? onClear;

  const _PickerTile({
    required this.icon,
    required this.label,
    required this.hasValue,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: hasValue
            ? AppColors.primary.withOpacity(0.08)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: hasValue ? AppColors.primary : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color:
                hasValue ? AppColors.primary : AppColors.textMuted,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: hasValue
                    ? AppColors.textPrimary
                    : AppColors.textMuted,
              ),
            ),
          ),
          if (hasValue && onClear != null)
            GestureDetector(
              onTap: onClear,
              child: const Icon(Icons.close,
                  color: AppColors.textMuted, size: 18),
            ),
        ],
      ),
    );
  }
}