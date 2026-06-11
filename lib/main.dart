import 'package:dataleon_flutter/dataleon_flutter.dart';
import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Test Dataleon SDK',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
        ),
        useMaterial3: true,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  String _lastStatus = 'Aucune vérification lancée';

  // Remplace ces deux valeurs par une vraie session Dataleon.
  final DataleonConfig _config = DataleonConfig(
    sessionId: 'YOUR_SESSION_ID',
    token: 'YOUR_JWT_TOKEN',
    accountTenant: 'YOUR_ACCOUNT_TENANT'
  );

  void _openDataleonSdk() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DataleonFlowScreen(
          config: _config,
          title: 'Vérification d’identité',
          onResult: _handleDataleonResult,
        ),
      ),
    );
  }

  void _handleDataleonResult(DataleonResult result) {
    if (!mounted) return;

    setState(() {
      _lastStatus = result.status.value;
    });

    switch (result.status) {
      case DataleonStatus.finished:
        Navigator.of(context).maybePop();
        _showMessage('Vérification terminée');
        break;

      case DataleonStatus.canceled:
        Navigator.of(context).maybePop();
        _showMessage('Vérification annulée');
        break;

      case DataleonStatus.failed:
      case DataleonStatus.error:
        _showMessage(result.error ?? 'Une erreur est survenue');
        break;

      default:
        break;
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Dataleon SDK'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton(
                onPressed: _openDataleonSdk,
                child: const Text(
                  'Lancer la vérification d’identité',
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Dernier statut : $_lastStatus',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}