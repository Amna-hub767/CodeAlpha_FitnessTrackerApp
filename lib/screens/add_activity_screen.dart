import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/activity.dart';

class AddActivityScreen extends StatefulWidget {
  final Activity? activity;

  const AddActivityScreen({
    super.key,
    this.activity,
  });

  @override
  State<AddActivityScreen> createState() => _AddActivityScreenState();
}

class _AddActivityScreenState extends State<AddActivityScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _durationController = TextEditingController();
  final _caloriesController = TextEditingController();

  final List<String> categories = [
    'Running',
    'Walking',
    'Cycling',
    'Gym',
    'Yoga',
    'Swimming',
    'Workout',
  ];

  String selectedCategory = 'Running';
  DateTime selectedDate = DateTime.now();

  bool get isEditing => widget.activity != null;

  @override
  void initState() {
    super.initState();

    if (isEditing) {
      final activity = widget.activity!;

      _titleController.text = activity.title;
      _durationController.text = activity.duration.toString();
      _caloriesController.text = activity.calories.toString();
      selectedCategory = activity.category;
      selectedDate = activity.date;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _durationController.dispose();
    _caloriesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> _saveActivity() async {
    if (!_formKey.currentState!.validate()) return;

    final activity = Activity(
      id: widget.activity?.id,
      title: _titleController.text.trim(),
      category: selectedCategory,
      duration: int.parse(_durationController.text.trim()),
      calories: int.parse(_caloriesController.text.trim()),
      date: selectedDate,
    );

    if (isEditing) {
      await DatabaseHelper.instance.updateActivity(activity);
    } else {
      await DatabaseHelper.instance.insertActivity(activity);
    }

    if (!mounted) return;

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Activity' : 'Add Activity',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Activity Name',
                  prefixIcon: Icon(Icons.fitness_center),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter activity name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category),
                ),
                items: categories
                    .map(
                      (category) => DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedCategory = value!;
                  });
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _durationController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Duration (minutes)',
                  prefixIcon: Icon(Icons.timer),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Enter duration';
                  }

                  if (int.tryParse(value) == null) {
                    return 'Enter valid number';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _caloriesController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Calories Burned',
                  prefixIcon: Icon(Icons.local_fire_department),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Enter calories';
                  }

                  if (int.tryParse(value) == null) {
                    return 'Enter valid number';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              Card(
                child: ListTile(
                  leading: const Icon(Icons.calendar_month),
                  title: const Text('Activity Date'),
                  subtitle: Text(
                    '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                  ),
                  trailing: ElevatedButton(
                    onPressed: _pickDate,
                    child: const Text('Select'),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: _saveActivity,
                  icon: const Icon(Icons.save),
                  label: Text(
                    isEditing ? 'Update Activity' : 'Save Activity',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}