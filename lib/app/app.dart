import 'package:material_ui/material_ui.dart';

import 'routes.dart';
import 'theme.dart';

class BrightStepsApp extends StatelessWidget {
  const BrightStepsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BrightSteps',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRoutes.splash,
      routes: AppRoutes.routes,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
