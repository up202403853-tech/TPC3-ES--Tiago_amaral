import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

// Import your app's main entry point
// import 'package:fieldify/main.dart' as app;

/// Acceptance Test – Fieldify
/// User Story: US2 – User Login
///
/// Title: User Login
/// Statement:
///   As a registered user,
///   I want to log in with my email and password,
///   So that I can access my personalised dashboard.
///
/// Normal Scenario (Happy Path):
///   Given the user is on the Login screen
///   When they enter valid credentials and tap Login
///   Then they are navigated to the Home/Dashboard screen
///
/// Exceptional Scenario (Error Path):
///   Given the user is on the Login screen
///   When they enter invalid credentials and tap Login
///   Then an error message is displayed and they remain on the Login screen

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Acceptance Test – US2: User Login', () {
    // -----------------------------------------------------------------------
    // Scenario 1 – Normal / Happy Path
    // -----------------------------------------------------------------------
    testWidgets(
      'Given valid credentials, When user taps Login, Then navigates to Dashboard',
      (WidgetTester tester) async {
        // ARRANGE – launch the app
        // app.main();
        // await tester.pumpAndSettle();

        // For demonstration without a running backend, we build a minimal
        // widget tree that mirrors the real login screen behaviour.
        await tester.pumpWidget(
          MaterialApp(
            routes: {
              '/': (_) => const _MockLoginScreen(),
              '/dashboard': (_) => const _MockDashboardScreen(),
            },
            initialRoute: '/',
          ),
        );
        await tester.pumpAndSettle();

        // ACT – verify we start on the Login screen
        expect(find.text('Login'), findsWidgets);
        expect(find.byKey(const Key('email_field')), findsOneWidget);
        expect(find.byKey(const Key('password_field')), findsOneWidget);

        // Enter valid credentials
        await tester.enterText(
          find.byKey(const Key('email_field')),
          'technician@fieldify.com',
        );
        await tester.enterText(
          find.byKey(const Key('password_field')),
          'ValidPass123!',
        );

        // Tap the Login button
        await tester.tap(find.byKey(const Key('login_button')));
        await tester.pumpAndSettle();

        // ASSERT – user lands on Dashboard
        expect(find.text('Dashboard'), findsOneWidget);
        expect(find.text('Login'), findsNothing);
      },
    );

    // -----------------------------------------------------------------------
    // Scenario 2 – Exceptional / Error Path
    // -----------------------------------------------------------------------
    testWidgets(
      'Given invalid credentials, When user taps Login, Then error message shown',
      (WidgetTester tester) async {
        // ARRANGE
        await tester.pumpWidget(
          MaterialApp(
            routes: {
              '/': (_) => const _MockLoginScreen(),
              '/dashboard': (_) => const _MockDashboardScreen(),
            },
            initialRoute: '/',
          ),
        );
        await tester.pumpAndSettle();

        // ACT – enter wrong password
        await tester.enterText(
          find.byKey(const Key('email_field')),
          'technician@fieldify.com',
        );
        await tester.enterText(
          find.byKey(const Key('password_field')),
          'wrongpassword',
        );

        await tester.tap(find.byKey(const Key('login_button')));
        await tester.pumpAndSettle();

        // ASSERT – still on Login, error visible
        expect(find.text('Invalid email or password.'), findsOneWidget);
        expect(find.text('Dashboard'), findsNothing);
      },
    );

    // -----------------------------------------------------------------------
    // Scenario 3 – Edge Case: empty fields
    // -----------------------------------------------------------------------
    testWidgets(
      'Given empty fields, When user taps Login, Then validation errors shown',
      (WidgetTester tester) async {
        // ARRANGE
        await tester.pumpWidget(
          MaterialApp(
            routes: {
              '/': (_) => const _MockLoginScreen(),
              '/dashboard': (_) => const _MockDashboardScreen(),
            },
            initialRoute: '/',
          ),
        );
        await tester.pumpAndSettle();

        // ACT – tap Login without filling anything
        await tester.tap(find.byKey(const Key('login_button')));
        await tester.pumpAndSettle();

        // ASSERT – form validation messages appear
        expect(find.text('Email is required.'), findsOneWidget);
        expect(find.text('Password is required.'), findsOneWidget);
      },
    );
  });
}

// ---------------------------------------------------------------------------
// Mock widgets – replace these with your real app screens
// ---------------------------------------------------------------------------

class _MockLoginScreen extends StatefulWidget {
  const _MockLoginScreen();

  @override
  State<_MockLoginScreen> createState() => _MockLoginScreenState();
}

class _MockLoginScreenState extends State<_MockLoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _emailError;
  String? _passwordError;
  String? _authError;

  static const _validEmail = 'technician@fieldify.com';
  static const _validPassword = 'ValidPass123!';

  void _handleLogin() {
    setState(() {
      _emailError = null;
      _passwordError = null;
      _authError = null;
    });

    bool valid = true;

    if (_emailController.text.isEmpty) {
      setState(() => _emailError = 'Email is required.');
      valid = false;
    }
    if (_passwordController.text.isEmpty) {
      setState(() => _passwordError = 'Password is required.');
      valid = false;
    }

    if (!valid) return;

    if (_emailController.text == _validEmail &&
        _passwordController.text == _validPassword) {
      Navigator.pushReplacementNamed(context, '/dashboard');
    } else {
      setState(() => _authError = 'Invalid email or password.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              key: const Key('email_field'),
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'Email',
                errorText: _emailError,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('password_field'),
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Password',
                errorText: _passwordError,
              ),
            ),
            const SizedBox(height: 8),
            if (_authError != null)
              Text(
                _authError!,
                style: const TextStyle(color: Colors.red),
              ),
            const SizedBox(height: 24),
            ElevatedButton(
              key: const Key('login_button'),
              onPressed: _handleLogin,
              child: const Text('Login'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MockDashboardScreen extends StatelessWidget {
  const _MockDashboardScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Dashboard')),
    );
  }
}
