import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/theme.dart';
import 'core/utils/calorie_calc.dart';
import 'core/utils/date_utils.dart';
import 'core/widgets/panel.dart';
import 'data/models/daily_goals.dart';
import 'data/models/user_profile.dart';
import 'data/repos/auth_repo.dart';
import 'data/repos/profile_repo.dart';

// TODO(Seçkin): save the profile to users/{uid} in Firestore and add the
// language setting. For now ProfileRepository keeps it in memory.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _signOut(BuildContext context) async {
    // Close every page above the home first; AuthGate then shows login.
    Navigator.of(context).popUntil((route) => route.isFirst);
    await AuthRepository.instance.signOut();
  }

  Future<void> _editProfile(BuildContext context) async {
    final repo = ProfileRepository.instance;
    final updated = await showModalBottomSheet<UserProfile>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _EditProfileSheet(profile: repo.profile),
    );
    if (updated == null) return;
    repo.update(updated);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Profile updated')));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final user = AuthRepository.instance.currentUser;
    final repo = ProfileRepository.instance;
    const goals = DailyGoals.defaults;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListenableBuilder(
        listenable: repo,
        builder: (context, _) {
          final profile = repo.profile;
          final bmr = bmrMifflinStJeor(
            male: profile.male,
            weightKg: profile.weightKg,
            heightCm: profile.heightCm,
            age: profile.age,
          );

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              _HeaderCard(
                profile: profile,
                email: user?.email ?? '-',
                onEdit: () => _editProfile(context),
              ),
              const SizedBox(height: 24),
              const SectionTitle('Body'),
              const SizedBox(height: 10),
              IntrinsicHeight(
                child: Row(
                  spacing: 12,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _StatTile(
                        icon: Icons.monitor_weight_outlined,
                        label: 'Weight',
                        value: formatAmount(profile.weightKg),
                        unit: 'kg',
                      ),
                    ),
                    Expanded(
                      child: _StatTile(
                        icon: Icons.height,
                        label: 'Height',
                        value: formatAmount(profile.heightCm),
                        unit: 'cm',
                      ),
                    ),
                    Expanded(
                      child: _StatTile(
                        icon: Icons.speed,
                        label: 'BMI',
                        value: profile.bmi.toStringAsFixed(1),
                        unit: profile.bmiLabel,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Panel(
                child: _InfoRow(
                  icon: Icons.bedtime_outlined,
                  label: 'Resting burn (BMR)',
                  value: '${bmr.round()} kcal / day',
                ),
              ),
              const SizedBox(height: 24),
              const SectionTitle('Daily goals'),
              const SizedBox(height: 10),
              Panel(
                child: Column(
                  spacing: 14,
                  children: [
                    _InfoRow(
                      icon: Icons.restaurant,
                      label: 'Calories to eat',
                      value: '${goals.intakeKcal} kcal',
                    ),
                    _InfoRow(
                      icon: Icons.local_fire_department,
                      label: 'Calories to burn',
                      value: '${goals.burnKcal} kcal',
                    ),
                    _InfoRow(
                      icon: Icons.directions_walk,
                      label: 'Steps',
                      value: '${goals.steps}',
                    ),
                    _InfoRow(
                      icon: Icons.egg_alt_outlined,
                      label: 'Protein · Carbs · Fat',
                      value:
                          '${goals.proteinG} · ${goals.carbG} · '
                          '${goals.fatG} g',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const SectionTitle('Account'),
              const SizedBox(height: 10),
              Panel(
                child: _InfoRow(
                  icon: Icons.mail_outline,
                  label: 'E-mail',
                  value: user?.email ?? '-',
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => _signOut(context),
                icon: const Icon(Icons.logout),
                label: const Text('Sign out'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  foregroundColor: colors.error,
                  side: BorderSide(color: colors.error.withValues(alpha: 0.5)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Avatar with the first letter of the name, name, e-mail and an edit button.
class _HeaderCard extends StatelessWidget {
  const _HeaderCard({
    required this.profile,
    required this.email,
    required this.onEdit,
  });

  final UserProfile profile;
  final String email;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final initial = profile.name.trim().isEmpty
        ? '?'
        : profile.name.trim()[0].toUpperCase();

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              // Same lime -> mint gradient as the app logo.
              Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.lime, AppColors.mint],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.lime.withValues(alpha: 0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  initial,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: colors.onPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Tag(
                icon: profile.male ? Icons.male : Icons.female,
                text: profile.male ? 'Male' : 'Female',
              ),
              _Tag(icon: Icons.cake_outlined, text: '${profile.age} years'),
            ],
          ),
          const SizedBox(height: 14),
          FilledButton.tonalIcon(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit profile'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: colors.primary),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: colors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Small card with an icon, a label and a big number (like the menu cards).
class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
  });

  final IconData icon;
  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: colors.primary),
          const SizedBox(height: 10),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text(
            unit,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [
        Icon(icon, size: 20, color: colors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 14, color: colors.onSurfaceVariant),
          ),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

/// Bottom sheet form; pops the edited profile, or nothing on cancel.
class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({required this.profile});

  final UserProfile profile;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.name);
  late final _age = TextEditingController(text: '${widget.profile.age}');
  late final _height = TextEditingController(
    text: formatAmount(widget.profile.heightCm),
  );
  late final _weight = TextEditingController(
    text: formatAmount(widget.profile.weightKg),
  );
  late bool _male = widget.profile.male;

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  /// Accepts both "82.5" and "82,5".
  static double? _parse(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.'));

  /// Validator for a number between [min] and [max].
  static FormFieldValidator<String> _range(num min, num max) {
    return (text) {
      final value = _parse(text ?? '');
      if (value == null || value < min || value > max) {
        return 'Enter $min - $max';
      }
      return null;
    };
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      widget.profile.copyWith(
        name: _name.text.trim(),
        male: _male,
        age: _parse(_age.text)!.round(),
        heightCm: _parse(_height.text),
        weightKg: _parse(_weight.text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(borderRadius: BorderRadius.circular(12));
    final decimal = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))];

    return Padding(
      // Keeps the form above the keyboard.
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            const Text(
              'Edit profile',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: 'Name',
                prefixIcon: const Icon(Icons.person_outline),
                border: border,
              ),
              validator: (text) =>
                  (text ?? '').trim().isEmpty ? 'Enter your name' : null,
            ),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: true,
                  label: Text('Male'),
                  icon: Icon(Icons.male),
                ),
                ButtonSegment(
                  value: false,
                  label: Text('Female'),
                  icon: Icon(Icons.female),
                ),
              ],
              selected: {_male},
              onSelectionChanged: (value) =>
                  setState(() => _male = value.first),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _age,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: 'Age',
                      border: border,
                    ),
                    validator: _range(10, 100),
                  ),
                ),
                Expanded(
                  child: TextFormField(
                    controller: _height,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: decimal,
                    decoration: InputDecoration(
                      labelText: 'Height',
                      suffixText: 'cm',
                      border: border,
                    ),
                    validator: _range(100, 250),
                  ),
                ),
                Expanded(
                  child: TextFormField(
                    controller: _weight,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: decimal,
                    decoration: InputDecoration(
                      labelText: 'Weight',
                      suffixText: 'kg',
                      border: border,
                    ),
                    validator: _range(30, 300),
                  ),
                ),
              ],
            ),
            FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
