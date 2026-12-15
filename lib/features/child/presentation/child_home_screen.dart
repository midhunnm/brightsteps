import 'package:material_ui/material_ui.dart';

class ChildHomeScreen extends StatelessWidget {
  const ChildHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Child Home')),
      body: const Center(child: Text('Child Home - coming soon')),
    );
  }
}