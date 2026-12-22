import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:windsecure/signature_generator/viewmodels/signature_generator_view_model.dart';


class GeneratorOutputCard extends StatelessWidget {
  const GeneratorOutputCard({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SignatureGeneratorViewModel>();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD6E4F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Aperçu JSON de la signature',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),
              OutlinedButton.icon(
                onPressed: vm.jsonPreview.isEmpty
                    ? null
                    : () => Clipboard.setData(
                          ClipboardData(text: vm.jsonPreview),
                        ),
                icon: const Icon(Icons.copy, size: 18),
                label: const Text('Copier'),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: vm.generatedSignature == null || vm.isBusy
                    ? null
                    : () => context.read<SignatureGeneratorViewModel>().publish(),
                icon: const Icon(Icons.cloud_upload, size: 18),
                label: const Text('Publier Supabase'),
              ),
            ],
          ),
          if (vm.message != null) ...[
            const SizedBox(height: 10),
            Text(
              vm.message!,
              style: TextStyle(
                color: vm.status == GeneratorStatus.error
                    ? const Color(0xFFB91C1C)
                    : const Color(0xFF0F766E),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Container(
            height: 260,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(10),
            ),
            child: SingleChildScrollView(
              child: SelectableText(
                vm.jsonPreview.isEmpty
                    ? '// Aucune signature générée pour le moment.'
                    : vm.jsonPreview,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: Color(0xFFE2E8F0),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}