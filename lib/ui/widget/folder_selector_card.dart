import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:windsecure/features/viewmodel/scanner_view_model.dart';
import 'package:windsecure/features/viewmodel/sync_view_model.dart';


class FolderSelectorCard extends StatefulWidget {
  const FolderSelectorCard({super.key});

  @override
  State<FolderSelectorCard> createState() => _FolderSelectorCardState();
}

class _FolderSelectorCardState extends State<FolderSelectorCard> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final initialPath = context.read<ScannerViewModel>().selectedDirectoryPath;
    _controller = TextEditingController(
      text: initialPath.isEmpty ? r'C:\Program Files' : initialPath,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickDirectory() async {
    final selected = await FilePicker.pickDirectory(
      dialogTitle: 'Choisir le dossier d\'installation',
    );
    if (selected == null || !mounted) {
      return;
    }
    _controller.text = selected.toFilePath();
    context.read<ScannerViewModel>().setDirectoryPath(selected.toFilePath());
  }

  @override
  Widget build(BuildContext context) {
    final scannerVm = context.watch<ScannerViewModel>();
    final signatures = context.watch<SyncViewModel>().signatures;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD6E4F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.search, color: Color(0xFF1677D2), size: 24),
              SizedBox(width: 8),
              Text(
                'Scanner votre système',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F2942),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Choisissez le dossier d\'installation à analyser :',
            style: TextStyle(fontSize: 14, color: Color(0xFF334155)),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  onChanged: (value) =>
                      context.read<ScannerViewModel>().setDirectoryPath(value),
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: scannerVm.isScanning ? null : _pickDirectory,
                icon: const Icon(Icons.folder_open),
                label: const Text('Parcourir'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton.icon(
              onPressed: scannerVm.isScanning
                  ? null
                  : () => context.read<ScannerViewModel>().startScan(
                        signatures: signatures,
                        overridePath: _controller.text,
                      ),
              icon: scannerVm.isScanning
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.play_arrow),
              label: Text(
                scannerVm.isScanning
                    ? 'Analyse en cours...'
                    : 'Lancer l\'analyse',
              ),
            ),
          ),
        ],
      ),
    );
  }
}