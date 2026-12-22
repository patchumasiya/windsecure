import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:windsecure/ui/widget/folder_selector_card.dart';
import 'package:windsecure/ui/widget/scan_results_card.dart';
import 'package:windsecure/ui/widget/scanner_header_card.dart';
import '../../../core/routing/app_router.dart';

class ScannerScreen extends StatelessWidget {
  const ScannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F6FB),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ScannerHeaderCard(
                    onOpenGenerator: () => context.push(AppRoutes.generator),
                  ),
                  const SizedBox(height: 16),
                  const FolderSelectorCard(),
                  const SizedBox(height: 16),
                  const ScanResultsCard(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}