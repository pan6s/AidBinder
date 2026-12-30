import 'package:aidbinder/homeListView.dart';
import 'package:aidbinder/Backened/services.dart';
import 'package:aidbinder/settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class Homescreen extends StatelessWidget {
  const Homescreen({super.key});

  static bool _checked = false;

  Future<void> _showUpdateDialog(BuildContext context) async {
    final hasUpdate = await OTa().AlertPopup();
    if (!hasUpdate) {
      if (context.mounted) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('No Update Available')));
        }
      }
      return;
    }
    if (context.mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("New Version Available"),
          content: SelectableText(
            "A new version is available. Go to this URL to download:\n\n$download_url",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () async {
                await launchUrl(
                  Uri.parse(download_url),
                  mode: LaunchMode.externalApplication,
                );
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text("Open URL"),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_checked) {
      _checked = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showUpdateDialog(context);
      });
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            mainAxisAlignment: .center,
            crossAxisAlignment: .center,
            children: [
              Image.asset(
                "assets/images/Icon.png",
                height: 30,
                width: 30,
                fit: .contain,
              ),
              SizedBox(width: 10),
              Text(
                "AidBinder",
                textAlign: .start,
                style: TextStyle(fontWeight: .w600, fontSize: 24.5),
              ),
            ],
          ),
          centerTitle: true,
        ),
        bottomNavigationBar: Material(
          color: Colors.white,
          child: TabBar(
            indicatorColor: Color(0xFFE51A24),
            labelColor: Color(0xFFE51A24),
            unselectedLabelColor: Color(0xFF6B7280),
            tabs: [
              Tab(icon: Icon(Icons.home), text: "Home"),
              Tab(icon: Icon(Icons.settings), text: "Settings"),
            ],
          ),
        ),
        body: TabBarView(children: [Homelistview(), Settings()]),
      ),
    );
  }
}
