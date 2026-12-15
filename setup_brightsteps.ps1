# BrightSteps - Flutter project scaffold (Windows PowerShell)
# Run from the folder where you want the project (e.g. C:\...\brightstep):
#   powershell -ExecutionPolicy Bypass -File .\setup_brightsteps.ps1
# Then: flutter pub get ; flutter run

$ErrorActionPreference = 'Stop'

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    Write-Host "Flutter SDK not found. Install it first: https://docs.flutter.dev/get-started/install" -ForegroundColor Red
    exit 1
}

# 1. Create the Flutter project in the current folder
if (-not (Test-Path 'pubspec.yaml')) {
    flutter create . --org com.brightsteps --project-name brightsteps
}

# Helper: write UTF-8 (no BOM), creating parent folders
function Write-File($Path, $Content) {
    $dir = Split-Path $Path -Parent
    if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    $full = Join-Path (Get-Location) $Path
    [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false)))
}

# 2. Folder structure
$dirs = @(
    'lib/app',
    'lib/core/constants', 'lib/core/utils', 'lib/core/widgets', 'lib/core/services', 'lib/core/errors',
    'lib/shared/models', 'lib/shared/widgets',
    'lib/features/games/attention', 'lib/features/games/dyslexia', 'lib/features/games/dyscalculia'
)
foreach ($f in 'authentication','parent','child','questionnaire','assessment','dashboard','reports') {
    foreach ($l in 'data','domain','presentation') { $dirs += "lib/features/$f/$l" }
}
foreach ($d in $dirs) { New-Item -ItemType Directory -Path $d -Force | Out-Null }

# 3. main.dart
Write-File 'lib/main.dart' @'
import 'package:flutter/material.dart';
import 'app/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BrightStepsApp());
}
'@

# 4. app/app.dart
Write-File 'lib/app/app.dart' @'
import 'package:flutter/material.dart';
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
    );
  }
}
'@

# 5. app/routes.dart
Write-File 'lib/app/routes.dart' @'
import 'package:flutter/material.dart';
import '../features/authentication/presentation/login_screen.dart';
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
  static const parentHome = '/parent';
  static const childHome = '/child';
  static const questionnaire = '/questionnaire';
  static const assessment = '/assessment';
  static const dashboard = '/dashboard';
  static const reports = '/reports';

  static final Map<String, WidgetBuilder> routes = {
    splash: (_) => const SplashScreen(),
    login: (_) => const LoginScreen(),
    parentHome: (_) => const ParentHomeScreen(),
    childHome: (_) => const ChildHomeScreen(),
    questionnaire: (_) => const QuestionnaireScreen(),
    assessment: (_) => const AssessmentScreen(),
    dashboard: (_) => const DashboardScreen(),
    reports: (_) => const ReportsScreen(),
  };
}
'@

# 6. app/theme.dart
Write-File 'lib/app/theme.dart' @'
import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(centerTitle: true),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      );
}
'@

# 7. core
Write-File 'lib/core/constants/app_colors.dart' @'
import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF4F7CFF);
  static const secondary = Color(0xFFFFB84D);
  static const background = Color(0xFFF7F9FF);
  static const success = Color(0xFF4CAF50);
  static const error = Color(0xFFE53935);
}
'@

Write-File 'lib/core/constants/app_strings.dart' @'
class AppStrings {
  static const appName = 'BrightSteps';
  static const tagline = 'Early screening for ADHD, dyslexia & dysgraphia';
}
'@

Write-File 'lib/core/utils/validators.dart' @'
class Validators {
  static String? email(String? v) {
    if (v == null || v.isEmpty) return 'Email is required';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v);
    return ok ? null : 'Enter a valid email';
  }

  static String? password(String? v) {
    if (v == null || v.length < 6) return 'Minimum 6 characters';
    return null;
  }
}
'@

Write-File 'lib/core/errors/failures.dart' @'
abstract class Failure {
  final String message;
  const Failure(this.message);
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Server error']);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection']);
}

class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Authentication failed']);
}
'@

Write-File 'lib/core/services/api_service.dart' @'
/// Placeholder for HTTP / backend client (Firebase, REST, etc.)
class ApiService {
  // TODO: configure base URL and client
}
'@

Write-File 'lib/core/widgets/splash_screen.dart' @'
import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../constants/app_strings.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) Navigator.pushReplacementNamed(context, AppRoutes.login);
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.child_care, size: 80),
            SizedBox(height: 16),
            Text(AppStrings.appName,
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text(AppStrings.tagline, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
'@

# 8. shared
Write-File 'lib/shared/models/child_profile.dart' @'
class ChildProfile {
  final String id;
  final String name;
  final int age;

  const ChildProfile({required this.id, required this.name, required this.age});
}
'@

Write-File 'lib/shared/widgets/primary_button.dart' @'
import 'package:flutter/material.dart';

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const PrimaryButton({super.key, required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(onPressed: onPressed, child: Text(label));
  }
}
'@

# 9. Placeholder screens
function New-Screen($Path, $Cls, $Title) {
    Write-File $Path @"
import 'package:flutter/material.dart';

class $Cls extends StatelessWidget {
  const $Cls({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('$Title')),
      body: const Center(child: Text('$Title - coming soon')),
    );
  }
}
"@
}

New-Screen 'lib/features/parent/presentation/parent_home_screen.dart' 'ParentHomeScreen' 'Parent Home'
New-Screen 'lib/features/child/presentation/child_home_screen.dart' 'ChildHomeScreen' 'Child Home'
New-Screen 'lib/features/questionnaire/presentation/questionnaire_screen.dart' 'QuestionnaireScreen' 'Questionnaire'
New-Screen 'lib/features/assessment/presentation/assessment_screen.dart' 'AssessmentScreen' 'Assessment'
New-Screen 'lib/features/dashboard/presentation/dashboard_screen.dart' 'DashboardScreen' 'Dashboard'
New-Screen 'lib/features/reports/presentation/reports_screen.dart' 'ReportsScreen' 'Reports'

# 10. Login screen
Write-File 'lib/features/authentication/presentation/login_screen.dart' @'
import 'package:flutter/material.dart';
import '../../../app/routes.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/primary_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      // TODO: call auth repository
      Navigator.pushReplacementNamed(context, AppRoutes.parentHome);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextFormField(
                controller: _email,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: Validators.email,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _password,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
                validator: Validators.password,
              ),
              const SizedBox(height: 24),
              PrimaryButton(label: 'Login', onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
'@

# 11. Game stubs
Write-File 'lib/features/games/attention/attention_game_screen.dart' @'
import 'package:flutter/material.dart';

/// ADHD / attention screening game(s) go here.
class AttentionGameScreen extends StatelessWidget {
  const AttentionGameScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: Text('Attention Game')));
}
'@

Write-File 'lib/features/games/dyslexia/dyslexia_game_screen.dart' @'
import 'package:flutter/material.dart';

/// Dyslexia / dysgraphia screening game(s) go here.
class DyslexiaGameScreen extends StatelessWidget {
  const DyslexiaGameScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: Text('Dyslexia Game')));
}
'@

Write-File 'lib/features/games/dyscalculia/dyscalculia_game_screen.dart' @'
import 'package:flutter/material.dart';

/// Dyscalculia screening game(s) go here.
class DyscalculiaGameScreen extends StatelessWidget {
  const DyscalculiaGameScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: Text('Dyscalculia Game')));
}
'@

# 12. Replace default widget test
Write-File 'test/widget_test.dart' @'
import 'package:flutter_test/flutter_test.dart';
import 'package:brightsteps/app/app.dart';

void main() {
  testWidgets('App boots to splash', (tester) async {
    await tester.pumpWidget(const BrightStepsApp());
    expect(find.text('BrightSteps'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });
}
'@

# 13. Keep empty folders in git
foreach ($d in $dirs) {
    if (-not (Get-ChildItem $d -Force | Select-Object -First 1)) {
        New-Item -ItemType File -Path (Join-Path $d '.gitkeep') | Out-Null
    }
}

Write-Host ""
Write-Host "BrightSteps scaffold ready." -ForegroundColor Green
Write-Host "Next: flutter pub get ; flutter run"
