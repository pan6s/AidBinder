import 'package:aidbinder/Backened/database.dart';
import 'package:aidbinder/profile_addition.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

class Settings extends StatelessWidget {
  const Settings({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              GestureDetector(
                onDoubleTap: () {},
                onTap: () => openProfileSheet(context),
                child: Container(
                  padding: EdgeInsets.all(10),
                  height: 50,
                  width: .infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50.withAlpha(255),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [BoxShadow(blurRadius: 0.7, spreadRadius: 0.5)],
                  ),
                  child: Row(
                    mainAxisAlignment: .spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 0, 0, 0),
                        child: Text(
                          "Add Profile",
                          style: TextStyle(fontSize: 20, fontWeight: .w500),
                          textAlign: .justify,
                        ),
                      ),
                      Icon(Icons.keyboard_arrow_right_sharp),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),
              GestureDetector(
                onDoubleTap: () {},
                onTap: () => showLicensePage(
                  context: context,
                  applicationIcon: Image.asset(
                    "assets/images/Icon.png",
                    width: 48,
                    height: 48,
                  ),
                  applicationName: "AidBinder",
                ),
                child: Container(
                  padding: EdgeInsets.all(10),
                  height: 50,
                  width: .infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50.withAlpha(255),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [BoxShadow(blurRadius: 0.7, spreadRadius: 0.5)],
                  ),
                  child: Row(
                    mainAxisAlignment: .spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 0, 0, 0),
                        child: Text(
                          "Open-Source Licenses",
                          style: TextStyle(fontSize: 20, fontWeight: .w500),
                          textAlign: .justify,
                        ),
                      ),
                      Icon(Icons.keyboard_arrow_right_sharp),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),
              const Padding(
                padding: EdgeInsets.only(left: 4, bottom: 8),
                child: Text(
                  "DANGER ZONE",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              SizedBox(height: 15),
              GestureDetector(
                onDoubleTap: () {},
                onTap: () => _confirmwipe(context),
                child: Container(
                  padding: EdgeInsets.all(10),
                  height: 50,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.red.shade300, width: 1.2),
                  ),
                  child: Row(
                    mainAxisAlignment: .spaceBetween,
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(8, 0, 0, 0),
                        child: Text(
                          "Wipe Data",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: .w600,
                            color: Colors.red.shade700,
                          ),
                          textAlign: .justify,
                        ),
                      ),
                      Icon(Icons.delete_forever, color: Colors.red.shade700),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 30),
              FutureBuilder<PackageInfo>(
                future: PackageInfo.fromPlatform(),
                builder: (context, snapshot) {
                  final version = snapshot.data?.version ?? '';
                  return Text(
                    version.isEmpty ? 'AIDBINDER' : 'AIDBINDER v$version',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade600,
                      letterSpacing: 0.5,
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

Future<void> _confirmwipe(BuildContext context) async {
  bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: Colors.red),
          SizedBox(width: 8),
          Text("Wipe your Data?"),
        ],
      ),
      content: Text(
        "This will permanently delete all saved profiles. This action cannot be undone.",
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.red),
          child: Text("Wipe All"),
          onPressed: () => Navigator.of(dialogContext).pop(true),
        ),
      ],
    ),
  );
  if (confirmed != true) return;
  final bool authenticated = await Vault.WipeAuth();
  if (!authenticated) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Authentication failed. Data was not wiped.'),
        ),
      );
    }
    return;
  }

  await Vault.wipe();

  if (context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('All data has been wiped')));
  }
}
