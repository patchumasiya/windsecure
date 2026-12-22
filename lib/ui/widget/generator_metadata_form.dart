import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:windsecure/features/scanner/domain/entities/software_signature.dart';

class GeneratorMetadataForm extends StatefulWidget {
  final bool isBusy;
  final void Function({
    required String directoryPath,
    required String softwareName,
    required String cveId,
    required VulnerabilitySeverity severity,
    required String affectedVersion,
    required String description,
    required String remediation,
    required bool includeSha256,
    required double minMatchRatio,
  }) onGenerate;

  const GeneratorMetadataForm({
    super.key,
    required this.isBusy,
    required this.onGenerate,
  });

  @override
  State<GeneratorMetadataForm> createState() => _GeneratorMetadataFormState();
}

class _GeneratorMetadataFormState extends State<GeneratorMetadataForm> {
  final _dirController = TextEditingController();
  final _nameController = TextEditingController();
  final _cveController = TextEditingController();
  final _versionController = TextEditingController(text: '1.0.0');
  final _descController = TextEditingController();
  final _remediationController = TextEditingController();

  VulnerabilitySeverity _severity = VulnerabilitySeverity.high;
  bool _includeSha256 = true;
  double _minMatchRatio = 1.0;

  @override
  void dispose() {
    _dirController.dispose();
    _nameController.dispose();
    _cveController.dispose();
    _versionController.dispose();
    _descController.dispose();
    _remediationController.dispose();
    super.dispose();
  }

  Future<void> _pickFolder() async {
    final path = await FilePicker.pickDirectory();
    if (path == null || !mounted) {
      return;
    }
    _dirController.text = path.toFilePath();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _dirController,
                decoration: const InputDecoration(
                  labelText: 'Dossier modèle de référence',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 10),
            OutlinedButton.icon(
              onPressed: widget.isBusy ? null : _pickFolder,
              icon: const Icon(Icons.folder_open),
              label: const Text('Parcourir'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nom du logiciel',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _cveController,
                decoration: const InputDecoration(
                  labelText: 'CVE ID (ex. CVE-2026-1234)',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _versionController,
                decoration: const InputDecoration(
                  labelText: 'Version affectée',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<VulnerabilitySeverity>(
                initialValue: _severity,
                decoration: const InputDecoration(
                  labelText: 'Gravité',
                  border: OutlineInputBorder(),
                ),
                items: VulnerabilitySeverity.values
                    .map(
                      (s) => DropdownMenuItem(
                        value: s,
                        child: Text(s.name.toUpperCase()),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _severity = value);
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _descController,
          decoration: const InputDecoration(
            labelText: 'Description',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _remediationController,
          decoration: const InputDecoration(
            labelText: 'Remédiation recommandée',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          value: _includeSha256,
          onChanged: (v) => setState(() => _includeSha256 = v),
          title: const Text('Inclure les empreintes SHA-256 des fichiers'),
          contentPadding: EdgeInsets.zero,
        ),
        Row(
          children: [
            const Text('Seuil de correspondance : '),
            Expanded(
              child: Slider(
                value: _minMatchRatio,
                onChanged: (v) => setState(() => _minMatchRatio = v),
              ),
            ),
            Text('${(_minMatchRatio * 100).toStringAsFixed(0)}%'),
          ],
        ),
        const SizedBox(height: 10),
        FilledButton.icon(
          onPressed: widget.isBusy
              ? null
              : () => widget.onGenerate(
                    directoryPath: _dirController.text,
                    softwareName: _nameController.text,
                    cveId: _cveController.text,
                    severity: _severity,
                    affectedVersion: _versionController.text,
                    description: _descController.text,
                    remediation: _remediationController.text,
                    includeSha256: _includeSha256,
                    minMatchRatio: _minMatchRatio,
                  ),
          icon: const Icon(Icons.auto_fix_high),
          label: const Text('Générer la signature JSON'),
        ),
      ],
    );
  }
}