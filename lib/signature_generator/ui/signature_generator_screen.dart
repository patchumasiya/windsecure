import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:windsecure/ui/widget/generator_metadata_form.dart';
import 'package:windsecure/ui/widget/generator_output_card.dart';
import '../viewmodels/signature_generator_view_model.dart';

class SignatureGeneratorScreen extends StatelessWidget {
  const SignatureGeneratorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SignatureGeneratorViewModel>();

    return Scaffold(
      backgroundColor: const Color(0xFFF1F6FB),
      appBar: AppBar(
        title: const Text('Générateur de signatures'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1020),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFD6E4F0)),
                  ),
                  child: GeneratorMetadataForm(
                    isBusy: vm.isBusy,
                    onGenerate: ({
                      required directoryPath,
                      required softwareName,
                      required cveId,
                      required severity,
                      required affectedVersion,
                      required description,
                      required remediation,
                      required includeSha256,
                      required minMatchRatio,
                    }) =>
                        context.read<SignatureGeneratorViewModel>().generate(
                              directoryPath: directoryPath,
                              softwareName: softwareName,
                              cveId: cveId,
                              severity: severity,
                              affectedVersion: affectedVersion,
                              description: description,
                              remediation: remediation,
                              includeSha256: includeSha256,
                              minMatchRatio: minMatchRatio,
                            ),
                  ),
                ),
                const SizedBox(height: 16),
                const GeneratorOutputCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}