import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:identifier_symptoms/features/database/symptom_knowledge_base.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class SymptomFileTransfer {
  SymptomFileTransfer({required this.repository});

  final SymptomDatabaseRepository repository;

  Future<File> exportToJsonFile({bool userOnly = true}) async {
    final bundle = await repository.exportBundle(userOnly: userOnly);
    final directory = await getApplicationDocumentsDirectory();
    final timestamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '')
        .replaceAll('.', '');
    final file = File(
      p.join(directory.path, 'identifier_symptoms_export_$timestamp.json'),
    );
    return file.writeAsString(bundle.toPrettyJson(), flush: true);
  }

  Future<void> shareExport({
    bool userOnly = true,
    String shareText = 'Symptom Trace knowledge export',
  }) async {
    final file = await exportToJsonFile(userOnly: userOnly);
    await SharePlus.instance.share(
      ShareParams(
        text: shareText,
        files: [XFile(file.path, mimeType: 'application/json')],
      ),
    );
  }

  Future<int?> pickAndImportJsonFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json'],
      withData: false,
    );
    final path = result?.files.single.path;
    if (path == null) return null;

    final content = await File(path).readAsString();
    final bundle = KnowledgeExportBundle.fromJsonString(content);
    return repository.importBundle(bundle);
  }
}
