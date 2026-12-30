import 'package:aidbinder/homeListView.dart';
import 'package:aidbinder/settings.dart';
import 'package:material_ui/material_ui.dart';

class Homescreen extends StatelessWidget {
  const Homescreen({super.key});

  @override
  Widget build(BuildContext context) {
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
