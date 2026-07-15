import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'firebase_options.dart';
import 'models/user_model.dart';
import 'providers/auth_provider.dart';
import 'widgets/app_theme.dart';
import 'screens/login_screen.dart';
import 'screens/owner/owner_home.dart';
import 'screens/warehouse/warehouse_home.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const JVictorApp());
}

class JVictorApp extends StatelessWidget {
  const JVictorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => AuthProvider())],
      child: MaterialApp(
        title: 'JVictor Marketing DSS',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        home: const _AppGate(),
      ),
    );
  }
}


class _AppGate extends StatelessWidget {
  const _AppGate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    
    if (auth.loading) {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: AppTheme.heroGradient),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 160,
                  height: 100,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.20),
                      width: 1.5,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: OverflowBox(
                      maxWidth: 150,
                      maxHeight: 250,
                      child: Image.asset(
                        'assets/images/jvictorLogo.png',
                        width: 140,
                        height: 220,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                const SpinKitThreeBounce(color: Colors.white, size: 22),
              ],
            ),
          ),
        ),
      );
    }

    
    if (auth.currentUser == null) {
      return const LoginScreen();
    }

    
    return switch (auth.currentUser!.role) {
      UserRole.owner => const OwnerHome(),
      UserRole.warehouse => const WarehouseHome(),
    };
  }
}
