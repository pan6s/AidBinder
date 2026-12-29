import 'package:aidbinder/Backened/database.dart';
import 'package:aidbinder/Widgets/ProfileCard.dart';
import 'package:material_ui/material_ui.dart';

class Homelistview extends StatelessWidget {
  const Homelistview({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ValueListenableBuilder<List<Map<String, dynamic>>>(
        valueListenable: Vault.profiles,
        builder: (context, items, child) {
          if (items.isEmpty) {
            return const Center(child: Text('No profiles yet'));
          }
          return ListView.separated(
            shrinkWrap: true,
            itemCount: items.length,
            separatorBuilder: (context, index) => SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = items[index];
              return Profilecard(
                id: item['id']?.toString() ?? '',
                name: item['Name']?.toString() ?? '',
                age: item['Age']?.toString() ?? '',
                relationship: item['Relation']?.toString() ?? '',
                bloodType: item['BloodType']?.toString() ?? '',
                medications:
                    item['Medications'] as List<Map<String, String>>? ??
                    const <Map<String, String>>[],
                allergies:
                    item['Allergies'] as List<String>? ?? const <String>[],
              );
            },
          );
        },
      ),
    );
  }
}
