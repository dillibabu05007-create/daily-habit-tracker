import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/habit_provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_images.dart';
import '../../utils/validators.dart';
import '../../models/habit_model.dart';

class AddHabitScreen extends StatefulWidget {
  final HabitModel? habitToEdit;
  const AddHabitScreen({super.key, this.habitToEdit});

  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  
  late String _selectedCategory;
  late Color _selectedColor;
  late IconData _selectedIcon;
  late TimeOfDay _selectedTime;

  final List<String> _categories = ['Health', 'Work', 'Personal', 'Social', 'Finance'];
  final List<IconData> _icons = [
    Icons.fitness_center_rounded, Icons.book_rounded, Icons.code_rounded,
    Icons.self_improvement_rounded, Icons.water_drop_rounded, Icons.smoke_free_rounded,
    Icons.bed_rounded, Icons.restaurant_rounded, Icons.palette_rounded, Icons.savings_rounded,
  ];

  @override
  void initState() {
    super.initState();
    final habit = widget.habitToEdit;
    _titleController = TextEditingController(text: habit?.title ?? '');
    _selectedCategory = habit?.category ?? 'Health';
    _selectedColor = habit != null ? Color(habit.colorValue) : AppColors.habitColors[0];
    _selectedIcon = habit != null ? IconData(habit.iconCodePoint, fontFamily: 'MaterialIcons') : Icons.fitness_center_rounded;
    
    if (habit != null) {
      try {
        final timeParts = habit.reminderTime.split(' ');
        final hm = timeParts[0].split(':');
        int hour = int.parse(hm[0]);
        int minute = int.parse(hm[1]);
        if (timeParts[1] == 'PM' && hour < 12) hour += 12;
        if (timeParts[1] == 'AM' && hour == 12) hour = 0;
        _selectedTime = TimeOfDay(hour: hour, minute: minute);
      } catch (e) {
        _selectedTime = const TimeOfDay(hour: 8, minute: 0);
      }
    } else {
      _selectedTime = const TimeOfDay(hour: 8, minute: 0);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _saveHabit() async {
    if (_formKey.currentState!.validate()) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final habitProvider = Provider.of<HabitProvider>(context, listen: false);

      if (authProvider.user != null) {
        if (widget.habitToEdit == null) {
          habitProvider.addHabit(
            userId: authProvider.user!.uid,
            title: _titleController.text.trim(),
            category: _selectedCategory,
            colorValue: _selectedColor.value,
            iconCodePoint: _selectedIcon.codePoint,
            reminderTime: _selectedTime.format(context),
          );
        } else {
          final updatedHabit = widget.habitToEdit!.copyWith(
            title: _titleController.text.trim(),
            category: _selectedCategory,
            colorValue: _selectedColor.value,
            iconCodePoint: _selectedIcon.codePoint,
            reminderTime: _selectedTime.format(context),
          );
          await habitProvider.updateHabit(updatedHabit);
        }
        
        if (mounted) {
          Navigator.pop(context);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEdit = widget.habitToEdit != null;

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            stretch: true,
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                isEdit ? 'Modify Goal' : 'New Goal',
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: Colors.white),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    AppImages.getCategoryImageUrl(_selectedCategory),
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.black54, Colors.transparent],
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              if (isEdit)
                IconButton(
                  icon: const Icon(Icons.delete_sweep_rounded, color: Colors.white, size: 28),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        title: const Text('Delete Goal?'),
                        content: const Text('Are you sure you want to remove this habit? This action cannot be undone.'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('NO', style: TextStyle(color: Colors.grey)),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('YES', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    );
                    
                    if (confirm == true && mounted) {
                      await Provider.of<HabitProvider>(context, listen: false).deleteHabit(widget.habitToEdit!.id);
                      if (mounted) Navigator.pop(context);
                    }
                  },
                ),
              TextButton(
                onPressed: _saveHabit,
                child: const Text('SAVE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
              ),
              const SizedBox(width: 8),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            sliver: SliverToBoxAdapter(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _titleController,
                      autofocus: !isEdit,
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                      decoration: const InputDecoration(
                        hintText: 'I will...',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                      ),
                      validator: (v) => Validators.validateRequired(v, 'Title'),
                    ),
                    const Divider(height: 32),
                    _buildSectionTitle('CHOOSE CATEGORY'),
                    const SizedBox(height: 16),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _categories.map((cat) => Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: ChoiceChip(
                            label: Text(cat),
                            selected: _selectedCategory == cat,
                            onSelected: (selected) => selected ? setState(() => _selectedCategory = cat) : null,
                            selectedColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            labelStyle: TextStyle(
                              color: _selectedCategory == cat ? Colors.white : theme.textTheme.bodyLarge?.color,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )).toList(),
                      ),
                    ),
                    const SizedBox(height: 32),
                    _buildSectionTitle('COLOR THEME'),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 48,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: AppColors.habitColors.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 16),
                        itemBuilder: (context, index) {
                          final color = AppColors.habitColors[index];
                          final isSelected = _selectedColor == color;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedColor = color),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 48,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                border: isSelected ? Border.all(color: theme.textTheme.bodyLarge!.color!, width: 3) : null,
                                boxShadow: isSelected ? [BoxShadow(color: color.withOpacity(0.4), blurRadius: 10)] : null,
                              ),
                              child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 24) : null,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 32),
                    _buildSectionTitle('SELECT ICON'),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: _icons.map((icon) => GestureDetector(
                        onTap: () => setState(() => _selectedIcon = icon),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _selectedIcon == icon ? AppColors.primary.withOpacity(0.1) : theme.cardTheme.color,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: _selectedIcon == icon ? AppColors.primary : Colors.transparent, width: 2),
                          ),
                          child: Icon(icon, color: _selectedIcon == icon ? AppColors.primary : Colors.grey.shade400, size: 30),
                        ),
                      )).toList(),
                    ),
                    const SizedBox(height: 32),
                    _buildSectionTitle('REMINDER TIME'),
                    const SizedBox(height: 16),
                    ListTile(
                      onTap: () async {
                        final time = await showTimePicker(context: context, initialTime: _selectedTime);
                        if (time != null) setState(() => _selectedTime = time);
                      },
                      tileColor: theme.cardTheme.color,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      leading: const Icon(Icons.alarm_rounded, color: AppColors.primary, size: 28),
                      title: Text(_selectedTime.format(context), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
                      trailing: const Icon(Icons.edit_calendar_rounded, color: AppColors.primary),
                    ),
                    const SizedBox(height: 60),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: AppColors.textSecondary, letterSpacing: 2));
  }
}
