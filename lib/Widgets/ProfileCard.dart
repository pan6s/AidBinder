import 'package:aidbinder/Backened/database.dart';
import 'package:aidbinder/profile_addition.dart';
import 'package:material_ui/material_ui.dart';

class Profilecard extends StatelessWidget {
  final String id;
  final String bloodType;
  final String name;
  final String relationship;
  final String age;
  final List<String> allergies;
  final List<Map<String, String>> medications;

  const Profilecard({
    required this.id,
    super.key,
    required this.name,
    required this.relationship,
    required this.bloodType,
    required this.age,
    required this.medications,
    required this.allergies,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(15, 15, 15, 0),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 4,
            offset: Offset(0, 4),
          ),
        ],
      ),

      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .start,
        children: [
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              Text(
                name,
                style: TextStyle(fontSize: 25, fontWeight: .w700),
                textAlign: .start,
              ),
              Align(
                alignment: AlignmentGeometry.centerEnd,
                child: Container(
                  padding: EdgeInsets.fromLTRB(7, 3, 7, 3),
                  height: 25,
                  decoration: BoxDecoration(
                    color: Colors.redAccent.shade100,
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: Text(
                    "$bloodType Blood",
                    textAlign: .center,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: .w700,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Text("Age: $age • $relationship"),
          SizedBox(height: 3),
          if (allergies.isNotEmpty)
            Padding(
              padding: EdgeInsets.fromLTRB(0, 7, 0, 0),
              child: Text(
                "Allergies",
                style: TextStyle(fontWeight: .w600, fontSize: 15),
              ),
            ),

          if (allergies.isNotEmpty)
            Padding(
              padding: EdgeInsets.fromLTRB(10, 5, 0, 0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.yellow.shade200.withAlpha(160),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(3, 2, 3, 6),
                  child: Wrap(
                    children: [
                      Text(
                        allergies.join(" , "),
                        textAlign: .center,
                        style: TextStyle(
                          color: Colors.orange.shade500,
                          fontSize: 15,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (medications.isNotEmpty)
            Padding(
              padding: EdgeInsets.fromLTRB(0, 9, 0, 0),
              child: Text(
                "Medications",
                style: TextStyle(fontWeight: .w600, fontSize: 15),
              ),
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(10, 5, 0, 0),
            child: Column(
              crossAxisAlignment: .start,
              spacing: 10,
              children: [
                for (var item in medications)
                  Container(
                    padding: EdgeInsets.fromLTRB(9, 3, 9, 3),
                    decoration: BoxDecoration(
                      color: Colors.lightBlue.shade100.withAlpha(150),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(
                      "${item['name'] ?? ''} - ${item['time'] ?? ''}",
                    ),
                  ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                alignment: Alignment.topRight,
                padding: EdgeInsets.all(0),
                color: Colors.grey,
                hoverColor: Colors.black,
                tooltip: "Edit",
                icon: Icon(Icons.edit),
                onPressed: () => openProfileSheet(
                  context,
                  existing: <String, dynamic>{
                    'id': id,
                    'Name': name,
                    'Age': age,
                    'Relation': relationship,
                    'BloodType': bloodType,
                    'Allergies': allergies,
                    'Medications': medications,
                  },
                ),
              ),
              IconButton(
                icon: Icon(Icons.delete),

                onPressed: () async {
                  if (await Vault.unlockEdit()) {
                    if (!Vault.isOpen) return;
                    await Vault.remove(id);
                  }
                },
                alignment: Alignment.topRight,
                padding: EdgeInsets.all(0),
                color: Colors.grey,
                hoverColor: Colors.black,
                tooltip: "Delete Entry",
              ),
            ],
          ),
        ],
      ),
    );
  }
}
