import 'package:flutter/material.dart';
import 'package:identifier_symptoms/app/symptom_trace_shell.dart';
import 'package:identifier_symptoms/features/database/symptom_knowledge_base.dart';

class StartupGate extends StatefulWidget {
  const StartupGate({super.key});

  @override
  State<StartupGate> createState() => _StartupGateState();
}

class _StartupGateState extends State<StartupGate> {
  late final Future<void> _startupFuture = SymptomDatabaseRepository.instance
      .prepare();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _startupFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          return const SymptomTraceShell();
        }

        return const _StartupSplash();
      },
    );
  }
}

class _StartupSplash extends StatelessWidget {
  const _StartupSplash();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF8),
      body: SafeArea(
        child: Center(
          child: Image.asset(
            'assets/branding/startup_hero.png',
            width: 280,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
