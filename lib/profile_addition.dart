import 'package:flutter/material.dart';
import 'package:aidbinder/Backened/database.dart';

const List<String> kRelationOptions = <String>[
  'Self',
  'Mother',
  'Father',
  'Sibling',
  'Other',
];

const List<String> kBloodTypeOptions = <String>[
  'A+',
  'A-',
  'B+',
  'B-',
  'AB+',
  'AB-',
  'O+',
  'O-',
  'Unknown',
];

const List<String> kMedTimeOptions = <String>[
  'Morning',
  'Afternoon',
  'Night',
  'Morning & Night',
  'All day',
  'As needed',
];

final RegExp _digitsOnly = RegExp(r'^\d+$');
final RegExp _whitespaceRuns = RegExp(r'\s+');

String _resolveId(Map<String, dynamic>? existing) {
  final raw = existing?['id']?.toString().trim() ?? '';

  if (_digitsOnly.hasMatch(raw)) {
    return raw;
  }

  return DateTime.now().microsecondsSinceEpoch.toString();
}

String _normalizeName(dynamic raw) {
  return (raw?.toString() ?? '')
      .trim()
      .replaceAll(_whitespaceRuns, ' ');
}

String _normalizeRelation(dynamic raw) {
  final candidate = (raw?.toString() ?? '').trim().toLowerCase();

  for (final option in kRelationOptions) {
    if (option.toLowerCase() == candidate) {
      return option;
    }
  }

  return 'Self';
}

String _normalizeBloodType(dynamic raw) {
  final upper = (raw?.toString() ?? '').trim().toUpperCase();

  for (final option in kBloodTypeOptions) {
    if (option.toUpperCase() == upper) {
      return option;
    }
  }

  return 'Unknown';
}

String _normalizeMedTime(dynamic raw) {
  final candidate = (raw?.toString() ?? '').trim().toLowerCase();

  for (final option in kMedTimeOptions) {
    if (option.toLowerCase() == candidate) {
      return option;
    }
  }

  return 'Morning';
}

List<String> _normalizeAllergies(dynamic raw) {
  if (raw is! Iterable) return <String>[];

  final seen = <String>{};
  final result = <String>[];

  for (final item in raw) {
    final cleaned = item?.toString().trim() ?? '';

    if (cleaned.isEmpty) continue;

    if (seen.add(cleaned.toLowerCase())) {
      result.add(cleaned);
    }
  }

  return result;
}

List<Map<String, String>> _normalizeMedications(dynamic raw) {
  if (raw is! Iterable) {
    return <Map<String, String>>[];
  }

  final result = <Map<String, String>>[];

  for (final item in raw) {
    if (item is! Map) continue;

    final medName = item['name']?.toString().trim() ?? '';

    if (medName.isEmpty) continue;

    result.add(<String, String>{
      'name': medName,
      'time': _normalizeMedTime(item['time']),
    });
  }

  return result;
}

/// Plain state holder for the profile add/edit bottom sheet.
class ProfileFormState {
  ProfileFormState({Map<String, dynamic>? existing})
      : id = _resolveId(existing),
        formKey = GlobalKey<FormState>(),
        name = TextEditingController(
          text: _normalizeName(existing?['Name']),
        ),
        age = TextEditingController(
          text: (existing?['Age']?.toString() ?? '').trim(),
        ),
        allergyInput = TextEditingController(),
        medInput = TextEditingController(),
        relation = ValueNotifier<String>(
          _normalizeRelation(existing?['Relation']),
        ),
        bloodType = ValueNotifier<String>(
          _normalizeBloodType(existing?['BloodType']),
        ),
        selectedTime = ValueNotifier<String>('Morning'),
        allergies = ValueNotifier<List<String>>(
          _normalizeAllergies(existing?['Allergies']),
        ),
        meds = ValueNotifier<List<Map<String, String>>>(
          _normalizeMedications(existing?['Medications']),
        ),
        saving = ValueNotifier<bool>(false);

  final String id;

  final GlobalKey<FormState> formKey;

  final TextEditingController name;
  final TextEditingController age;
  final TextEditingController allergyInput;
  final TextEditingController medInput;

  final ValueNotifier<String> relation;
  final ValueNotifier<String> bloodType;
  final ValueNotifier<String> selectedTime;

  final ValueNotifier<List<String>> allergies;

  final ValueNotifier<List<Map<String, String>>> meds;

  final ValueNotifier<bool> saving;

  // Add allergy
  void addAllergy() {
    final text = allergyInput.text.trim();

    allergyInput.clear();

    if (text.isEmpty) return;

    final lower = text.toLowerCase();

    final alreadyExists = allergies.value.any(
      (e) => e.toLowerCase() == lower,
    );

    if (alreadyExists) return;

    final next = List<String>.from(allergies.value)..add(text);

    allergies.value = next;
  }

  // Remove allergy
  void removeAllergy(int index) {
    if (index < 0 || index >= allergies.value.length) return;

    final next = List<String>.from(allergies.value)
      ..removeAt(index);

    allergies.value = next;
  }

  // Add medication
  void addMed() {
    final text = medInput.text.trim();

    medInput.clear();

    if (text.isEmpty) return;

    final next = List<Map<String, String>>.from(meds.value)
      ..add(<String, String>{
        'name': text,
        'time': _normalizeMedTime(selectedTime.value),
      });

    meds.value = next;

    selectedTime.value = 'Morning';
  }

  // Remove medication
  void removeMed(int index) {
    if (index < 0 || index >= meds.value.length) return;

    final next = List<Map<String, String>>.from(meds.value)
      ..removeAt(index);

    meds.value = next;
  }

  // Convert form data into database payload
  Map<String, dynamic> toPayload() {
    final normalizedName = _normalizeName(name.text);

    final normalizedAge = int.parse(age.text.trim()).toString();

    return <String, dynamic>{
      'id': id,
      'Name': normalizedName,
      'Age': normalizedAge,
      'Relation': _normalizeRelation(relation.value),
      'BloodType': _normalizeBloodType(bloodType.value),
      'Allergies': _normalizeAllergies(allergies.value),
      'Medications': _normalizeMedications(meds.value),
    };
  }

  // Dispose controllers and notifiers
  void dispose() {
    name.dispose();
    age.dispose();
    allergyInput.dispose();
    medInput.dispose();

    relation.dispose();
    bloodType.dispose();
    selectedTime.dispose();
    allergies.dispose();
    meds.dispose();
    saving.dispose();
  }
}

/// Opens the profile creation or editing bottom sheet.
Future<void> openProfileSheet(
  BuildContext context, {
  Map<String, dynamic>? existing,
}) async {
  if (existing != null) {
    final unlocked = await Vault.unlockEdit();

    if (!unlocked || !context.mounted) return;
  }

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => ProfileFormView(
      existing: existing,
      isEdit: existing != null,
    ),
  );
}

/// Stateful form UI so ProfileFormState lives and disposes with the route.
class ProfileFormView extends StatefulWidget {
  const ProfileFormView({
    super.key,
    this.existing,
    this.isEdit = false,
  });

  final Map<String, dynamic>? existing;

  final bool isEdit;

  @override
  State<ProfileFormView> createState() => _ProfileFormViewState();
}

class _ProfileFormViewState extends State<ProfileFormView> {
  late final ProfileFormState state;

  @override
  void initState() {
    super.initState();

    state = ProfileFormState(existing: widget.existing);
  }

  @override
  void dispose() {
    state.dispose();

    super.dispose();
  }

  // Name validation
  String? _validateName(String? value) {
    if (_normalizeName(value).isEmpty) {
      return 'Name is required';
    }

    return null;
  }

  // Age validation
  String? _validateAge(String? value) {
    final text = (value ?? '').trim();

    if (text.isEmpty) {
      return 'Age is required';
    }

    final parsed = int.tryParse(text);

    if (parsed == null || parsed < 0 || parsed > 130) {
      return 'Enter a valid age (0–130)';
    }

    return null;
  }

  // Save profile
  Future<void> _handleSave(BuildContext context) async {
    if (state.saving.value) return;

    if (!(state.formKey.currentState?.validate() ?? false)) {
      return;
    }

    state.saving.value = true;

    try {
      state.addAllergy();
      state.addMed();

      await Vault.upsert(
        state.id,
        state.toPayload(),
      );

      if (mounted && context.mounted) {
        Navigator.of(context).pop();
      }
    } catch (error) {
      if (mounted) {
        state.saving.value = false;
      }

      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.viewInsetsOf(context).bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: state.formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              // Title
              Text(
                widget.isEdit ? 'Edit Profile' : 'Add Profile',
                style: theme.textTheme.titleLarge,
              ),

              const SizedBox(height: 16),

              // Name
              TextFormField(
                controller: state.name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                ),
                validator: _validateName,
              ),

              const SizedBox(height: 12),

              // Age
              TextFormField(
                controller: state.age,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Age',
                  border: OutlineInputBorder(),
                ),
                validator: _validateAge,
              ),

              const SizedBox(height: 12),

              // Relation dropdown
              ValueListenableBuilder<String>(
                valueListenable: state.relation,
                builder: (context, currentRelation, _) {
                  return DropdownButtonFormField<String>(
                    initialValue: currentRelation,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Relation',
                      border: OutlineInputBorder(),
                    ),
                    items: kRelationOptions
                        .map(
                          (option) => DropdownMenuItem<String>(
                            value: option,
                            child: Text(option),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        state.relation.value = value;
                      }
                    },
                  );
                },
              ),

              const SizedBox(height: 12),

              // Blood type dropdown
              ValueListenableBuilder<String>(
                valueListenable: state.bloodType,
                builder: (context, currentBloodType, _) {
                  return DropdownButtonFormField<String>(
                    initialValue: currentBloodType,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Blood Type',
                      border: OutlineInputBorder(),
                    ),
                    items: kBloodTypeOptions
                        .map(
                          (option) => DropdownMenuItem<String>(
                            value: option,
                            child: Text(option),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        state.bloodType.value = value;
                      }
                    },
                  );
                },
              ),

              const SizedBox(height: 16),

              // Allergies list
              ValueListenableBuilder<List<String>>(
                valueListenable: state.allergies,
                builder: (context, items, _) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Allergies (${items.length})',
                        style: theme.textTheme.titleSmall,
                      ),

                      if (items.isNotEmpty) ...[
                        const SizedBox(height: 8),

                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            for (var i = 0; i < items.length; i++)
                              Chip(
                                label: Text(items[i]),
                                onDeleted: () {
                                  state.removeAllergy(i);
                                },
                              ),
                          ],
                        ),
                      ],
                    ],
                  );
                },
              ),

              const SizedBox(height: 8),

              // Add allergy input
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: state.allergyInput,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'Add allergy',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) {
                        state.addAllergy();
                      },
                    ),
                  ),

                  const SizedBox(width: 8),

                  IconButton(
                    onPressed: state.addAllergy,
                    icon: const Icon(Icons.add),
                    tooltip: 'Add allergy',
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Medications list
              ValueListenableBuilder<List<Map<String, String>>>(
                valueListenable: state.meds,
                builder: (context, items, _) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Medications (${items.length})',
                        style: theme.textTheme.titleSmall,
                      ),

                      if (items.isNotEmpty) ...[
                        const SizedBox(height: 8),

                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            for (var i = 0; i < items.length; i++)
                              Chip(
                                label: Text(
                                  '${items[i]['name'] ?? ''} · '
                                  '${items[i]['time'] ?? 'Morning'}',
                                ),
                                onDeleted: () {
                                  state.removeMed(i);
                                },
                              ),
                          ],
                        ),
                      ],
                    ],
                  );
                },
              ),

              const SizedBox(height: 8),

              // Add medication input and timing
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: state.medInput,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'Medication',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) {
                        state.addMed();
                      },
                    ),
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    flex: 2,
                    child: ValueListenableBuilder<String>(
                      valueListenable: state.selectedTime,
                      builder: (context, currentTime, _) {
                        return DropdownButtonFormField<String>(
                          key: ValueKey<String>(currentTime),
                          initialValue: currentTime,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Time',
                            border: OutlineInputBorder(),
                          ),
                          items: kMedTimeOptions
                              .map(
                                (option) => DropdownMenuItem<String>(
                                  value: option,
                                  child: Text(
                                    option,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              state.selectedTime.value = value;
                            }
                          },
                        );
                      },
                    ),
                  ),

                  IconButton(
                    onPressed: state.addMed,
                    icon: const Icon(Icons.check),
                    tooltip: 'Add medication',
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Save button
              ValueListenableBuilder<bool>(
                valueListenable: state.saving,
                builder: (context, isSaving, _) {
                  return FilledButton(
                    onPressed: isSaving
                        ? null
                        : () => _handleSave(context),
                    child: Text(
                      isSaving ? 'Saving...' : 'Save',
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}