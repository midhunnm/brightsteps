import 'package:material_ui/material_ui.dart';

import '../features/authentication/presentation/login_screen.dart';
import '../features/authentication/presentation/register_screen.dart';
import '../features/parent/presentation/parent_home_screen.dart';
import '../features/child/presentation/child_home_screen.dart';
import '../features/questionnaire/presentation/questionnaire_screen.dart';
import '../features/assessment/presentation/assessment_screen.dart';
import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/reports/presentation/reports_screen.dart';
import '../core/widgets/splash_screen.dart';

class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const parentHome = '/parent';
  static const childHome = '/child';
  static const questionnaire = '/questionnaire';
  static const assessment = '/assessment';
  static const dashboard = '/dashboard';
  static const reports = '/reports';

  static final Map<String, WidgetBuilder> routes = {
    splash: (_) => const SplashScreen(),
    login: (_) => const LoginScreen(),
    register: (_) => const RegisterScreen(),
    parentHome: (_) => const ParentHomeScreen(),
    childHome: (_) => const ChildHomeScreen(),
    assessment: (_) => const AssessmentScreen(),
    dashboard: (_) => const DashboardScreen(),
    reports: (_) => const ReportsScreen(),
  };

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    if (settings.name == questionnaire) {
      final age = settings.arguments as int;

      return MaterialPageRoute(
        builder: (_) => QuestionnaireScreen(childAge: age),
        settings: settings,
      );
    }

    return null;
  }
}