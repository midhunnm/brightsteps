import 'package:material_ui/material_ui.dart';

class ParentHomeScreen extends StatelessWidget {
  const ParentHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Parent Home')),
      body: const Center(child: Text('Parent Home - coming soon')),
    );
  }
}