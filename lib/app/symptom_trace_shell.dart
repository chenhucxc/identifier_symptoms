import 'package:flutter/material.dart';
import 'package:identifier_symptoms/l10n/localization_extensions.dart';
import 'package:identifier_symptoms/features/database/database_page.dart';
import 'package:identifier_symptoms/features/home/home_page.dart';
import 'package:identifier_symptoms/features/upload/upload_symptom_page.dart';
import 'package:identifier_symptoms/features/user/user_page.dart';

class SymptomTraceShell extends StatefulWidget {
  const SymptomTraceShell({super.key});

  @override
  State<SymptomTraceShell> createState() => _SymptomTraceShellState();
}

class _SymptomTraceShellState extends State<SymptomTraceShell> {
  int _currentIndex = 0;
  int _databaseRefreshRevision = 0;

  void _refreshDatabasePage() {
    setState(() {
      _databaseRefreshRevision += 1;
    });
  }

  void _openDatabasePage() {
    setState(() {
      _currentIndex = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomePage(
            refreshRevision: _databaseRefreshRevision,
            onKnowledgeUpdated: _refreshDatabasePage,
            onOpenDatabase: _openDatabasePage,
          ),
          const UploadSymptomPage(),
          DatabasePage(refreshRevision: _databaseRefreshRevision),
          UserPage(
            refreshRevision: _databaseRefreshRevision,
            onKnowledgeUpdated: _refreshDatabasePage,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.manage_search_outlined),
            selectedIcon: const Icon(Icons.manage_search),
            label: strings.home,
          ),
          NavigationDestination(
            icon: const Icon(Icons.add_photo_alternate_outlined),
            selectedIcon: const Icon(Icons.add_photo_alternate),
            label: strings.upload,
          ),
          NavigationDestination(
            icon: const Icon(Icons.storage_outlined),
            selectedIcon: const Icon(Icons.storage),
            label: strings.database,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: strings.profile,
          ),
        ],
      ),
    );
  }
}
