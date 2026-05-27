import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:identifier_symptoms/l10n/localization_extensions.dart';
import 'package:identifier_symptoms/features/database/symptom_knowledge_base.dart';

class UploadSymptomPage extends StatefulWidget {
  const UploadSymptomPage({super.key});

  @override
  State<UploadSymptomPage> createState() => _UploadSymptomPageState();
}

class _UploadSymptomPageState extends State<UploadSymptomPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController(text: '腰骶部多毛');
  final _symptomController = TextEditingController(
    text: '腰椎附近汗毛异常旺盛，边界比较集中，没有明显疼痛。',
  );
  final _causeController = TextEditingController(text: '先天存在、近期变明显');
  final _warningController = TextEditingController(text: '麻木、疼痛、行走异常');
  final _keywordController = TextEditingController(text: '腰椎汗毛旺盛、腰骶部多毛');
  final _contributorController = TextEditingController(text: '本地用户');
  final _referenceLinksController = TextEditingController();
  final SymptomDatabaseRepository _repository =
      SymptomDatabaseRepository.instance;

  SymptomCategory _category = SymptomCategory.spineSkin;
  ConditionType _conditionType = ConditionType.symptomPattern;
  BodySystem _bodySystem = BodySystem.skinSpine;
  UrgencyLevel _urgency = UrgencyLevel.soon;
  List<String> _imagePaths = const [];

  @override
  void dispose() {
    _titleController.dispose();
    _symptomController.dispose();
    _causeController.dispose();
    _warningController.dispose();
    _keywordController.dispose();
    _contributorController.dispose();
    _referenceLinksController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final result = await FilePicker.pickFiles(
      type: FileType.image,
      allowMultiple: true,
      withData: false,
    );
    final paths = result?.paths.whereType<String>().toList();
    if (paths == null || paths.isEmpty) return;

    setState(() {
      _imagePaths = [..._imagePaths, ...paths].take(4).toList();
    });
  }

  Future<void> _saveDraft() async {
    if (!_formKey.currentState!.validate()) return;

    final strings = context.l10n;
    final now = DateTime.now();
    final item = KnowledgeItem(
      id: 'user_${now.microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      category: _category,
      conditionType: _conditionType,
      bodySystem: _bodySystem,
      urgency: _urgency,
      summary: _symptomController.text.trim(),
      keywords: _splitKeywords(_keywordController.text),
      commonSymptoms: _splitKeywords(_symptomController.text),
      redFlags: _splitKeywords(_warningController.text),
      possibleCauses: _splitKeywords(_causeController.text),
      selfCare: strings.continueObserve,
      reason: strings.symptomAndTrigger(
        _symptomController.text.trim(),
        _causeController.text.trim(),
      ),
      nextStep: _warningController.text.trim().isEmpty
          ? strings.continueObserve
          : strings.warningPrefix(_warningController.text.trim()),
      source: KnowledgeSource.user,
      referenceLinks: _splitReferenceLinks(_referenceLinksController.text),
      contributorName: _contributorController.text.trim(),
      imagePaths: _imagePaths,
      createdAt: now,
      updatedAt: now,
    );
    await _repository.saveUserItem(item);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(strings.savedToLocalDatabase)));
  }

  List<String> _splitKeywords(String text) {
    return text
        .split(RegExp(r'[、,，。；;\s]+'))
        .map((keyword) => keyword.trim())
        .where((keyword) => keyword.isNotEmpty)
        .toSet()
        .toList();
  }

  List<String> _splitReferenceLinks(String text) {
    return text
        .split(RegExp(r'[\n,，\s]+'))
        .map((link) => link.trim())
        .where(
          (link) => link.startsWith('http://') || link.startsWith('https://'),
        )
        .toSet()
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return SafeArea(
      child: Form(
        key: _formKey,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              title: Text(strings.uploadSymptom),
              floating: true,
              actions: [
                IconButton(
                  onPressed: _saveDraft,
                  tooltip: strings.save,
                  icon: const Icon(Icons.check_rounded),
                ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              sliver: SliverList.list(
                children: [
                  _UploadIntroCard(imageCount: _imagePaths.length),
                  const SizedBox(height: 14),
                  _SectionTitle(
                    title: strings.symptomInfo,
                    action: TextButton.icon(
                      onPressed: _saveDraft,
                      icon: const Icon(Icons.save_outlined),
                      label: Text(strings.draft),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _TextInput(
                    label: strings.conditionName,
                    controller: _titleController,
                    validatorText: strings.conditionNameRequired,
                  ),
                  const SizedBox(height: 12),
                  _CategorySelector(
                    value: _category,
                    onChanged: (category) {
                      setState(() => _category = category);
                    },
                  ),
                  const SizedBox(height: 12),
                  _ConditionTypeSelector(
                    value: _conditionType,
                    onChanged: (type) {
                      setState(() => _conditionType = type);
                    },
                  ),
                  const SizedBox(height: 12),
                  _BodySystemSelector(
                    value: _bodySystem,
                    onChanged: (system) {
                      setState(() => _bodySystem = system);
                    },
                  ),
                  const SizedBox(height: 12),
                  _UrgencySelector(
                    value: _urgency,
                    onChanged: (urgency) {
                      setState(() => _urgency = urgency);
                    },
                  ),
                  const SizedBox(height: 12),
                  _TextInput(
                    label: strings.symptomDescription,
                    controller: _symptomController,
                    minLines: 5,
                    validatorText: strings.symptomDescriptionRequired,
                  ),
                  const SizedBox(height: 12),
                  _TextInput(
                    label: strings.possibleTrigger,
                    controller: _causeController,
                    minLines: 3,
                  ),
                  const SizedBox(height: 12),
                  _TextInput(
                    label: strings.warningSigns,
                    controller: _warningController,
                    minLines: 3,
                  ),
                  const SizedBox(height: 12),
                  _TextInput(
                    label: strings.keywords,
                    controller: _keywordController,
                    helperText: strings.keywordsHelper,
                  ),
                  const SizedBox(height: 12),
                  _TextInput(
                    label: strings.contributorName,
                    controller: _contributorController,
                    helperText: strings.contributorNameHelper,
                  ),
                  const SizedBox(height: 12),
                  _TextInput(
                    label: strings.referenceLinks,
                    controller: _referenceLinksController,
                    minLines: 3,
                    helperText: strings.referenceLinksHelper,
                  ),
                  const SizedBox(height: 20),
                  _SectionTitle(title: strings.symptomImages),
                  const SizedBox(height: 10),
                  _ImageGrid(imagePaths: _imagePaths, onAddImage: _pickImages),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: _saveDraft,
                    icon: const Icon(Icons.cloud_upload_outlined),
                    label: Text(strings.submitToLocalReview),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UploadIntroCard extends StatelessWidget {
  const _UploadIntroCard({required this.imageCount});

  final int imageCount;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE3ECE9)),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFFE0F1EB),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.edit_note_rounded,
              color: Color(0xFF2E7D6B),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.editSearchableSymptom,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  strings.imageSlotSummary(imageCount),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF66736F),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        if (action != null) action!,
      ],
    );
  }
}

class _TextInput extends StatelessWidget {
  const _TextInput({
    required this.label,
    required this.controller,
    this.minLines = 1,
    this.validatorText,
    this.helperText,
  });

  final String label;
  final TextEditingController controller;
  final int minLines;
  final String? validatorText;
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      minLines: minLines,
      maxLines: minLines + 3,
      validator: validatorText == null
          ? null
          : (value) {
              if (value == null || value.trim().isEmpty) return validatorText;
              return null;
            },
      decoration: InputDecoration(labelText: label, helperText: helperText),
    );
  }
}

class _CategorySelector extends StatelessWidget {
  const _CategorySelector({required this.value, required this.onChanged});

  final SymptomCategory value;
  final ValueChanged<SymptomCategory> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return DropdownButtonFormField<SymptomCategory>(
      initialValue: value,
      decoration: InputDecoration(labelText: strings.clueCategory),
      items: [
        for (final category in SymptomCategory.values)
          DropdownMenuItem(
            value: category,
            child: Text(strings.categoryLabel(category.name)),
          ),
      ],
      onChanged: (category) {
        if (category == null) return;
        onChanged(category);
      },
    );
  }
}

class _ConditionTypeSelector extends StatelessWidget {
  const _ConditionTypeSelector({required this.value, required this.onChanged});

  final ConditionType value;
  final ValueChanged<ConditionType> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return DropdownButtonFormField<ConditionType>(
      initialValue: value,
      decoration: InputDecoration(labelText: strings.conditionType),
      items: [
        for (final type in ConditionType.values)
          DropdownMenuItem(
            value: type,
            child: Text(strings.conditionTypeLabel(type.name)),
          ),
      ],
      onChanged: (type) {
        if (type == null) return;
        onChanged(type);
      },
    );
  }
}

class _BodySystemSelector extends StatelessWidget {
  const _BodySystemSelector({required this.value, required this.onChanged});

  final BodySystem value;
  final ValueChanged<BodySystem> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return DropdownButtonFormField<BodySystem>(
      initialValue: value,
      decoration: InputDecoration(labelText: strings.bodySystem),
      items: [
        for (final system in BodySystem.values)
          DropdownMenuItem(
            value: system,
            child: Text(strings.bodySystemLabel(system.name)),
          ),
      ],
      onChanged: (system) {
        if (system == null) return;
        onChanged(system);
      },
    );
  }
}

class _UrgencySelector extends StatelessWidget {
  const _UrgencySelector({required this.value, required this.onChanged});

  final UrgencyLevel value;
  final ValueChanged<UrgencyLevel> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return DropdownButtonFormField<UrgencyLevel>(
      initialValue: value,
      decoration: InputDecoration(labelText: strings.urgencyLevel),
      items: [
        for (final urgency in UrgencyLevel.values)
          DropdownMenuItem(
            value: urgency,
            child: Text(strings.urgencyLabel(urgency.name)),
          ),
      ],
      onChanged: (urgency) {
        if (urgency == null) return;
        onChanged(urgency);
      },
    );
  }
}

class _ImageGrid extends StatelessWidget {
  const _ImageGrid({required this.imagePaths, required this.onAddImage});

  final List<String> imagePaths;
  final Future<void> Function() onAddImage;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final imageCount = imagePaths.length;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: imageCount < 4 ? imageCount + 1 : imageCount,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.28,
      ),
      itemBuilder: (context, index) {
        final isAddTile = index == imageCount && imageCount < 4;
        if (isAddTile) {
          return _ImageTile(
            icon: Icons.add_a_photo_outlined,
            title: strings.addImage,
            subtitle: strings.albumOrCamera,
            onTap: () {
              onAddImage();
            },
          );
        }

        return _ImageTile(
          icon: Icons.image_rounded,
          title: strings.symptomImageNumber(index + 1),
          subtitle: imagePaths[index].split('/').last,
          onTap: () {},
        );
      },
    );
  }
}

class _ImageTile extends StatelessWidget {
  const _ImageTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF4F8F6),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFDDE9E5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: const Color(0xFF2E7D6B)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF66736F),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
