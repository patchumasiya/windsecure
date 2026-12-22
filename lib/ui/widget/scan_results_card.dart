import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:windsecure/features/viewmodel/scanner_view_model.dart';
import 'scan_metrics_row.dart';
import 'vulnerability_tile.dart';

class ScanResultsCard extends StatelessWidget {
  const ScanResultsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final scannerVm = context.watch<ScannerViewModel>();
    final result = scannerVm.lastResult;
    final hasVulnerabilities = result?.hasVulnerabilities ?? false;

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
              Icon(Icons.checklist_rtl, color: Color(0xFF1677D2), size: 24),
              SizedBox(width: 8),
              Text(
                'Résultats de l\'analyse',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F2942),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (scannerVm.errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                scannerVm.errorMessage!,
                style: const TextStyle(color: Color(0xFFB91C1C)),
              ),
            ),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            runAlignment: WrapAlignment.center,
            spacing: 24,
            runSpacing: 16,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: hasVulnerabilities
                        ? const Color(0xFFFEE2E2)
                        : const Color(0xFFDCFCE7),
                    child: Icon(
                      hasVulnerabilities ? Icons.gpp_bad : Icons.check,
                      size: 32,
                      color: hasVulnerabilities
                          ? const Color(0xFFDC2626)
                          : const Color(0xFF2E9E5B),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasVulnerabilities
                            ? 'Logiciels vulnérables détectés !'
                            : 'Aucun logiciel vulnérable détecté !',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: hasVulnerabilities
                              ? const Color(0xFFDC2626)
                              : const Color(0xFF2E9E5B),
                        ),
                      ),
                      Text(
                        hasVulnerabilities
                            ? 'Action recommandée sur les éléments ci-dessous.'
                            : 'Votre système est sécurisé.',
                        style: const TextStyle(color: Color(0xFF334155)),
                      ),
                    ],
                  ),
                ],
              ),
              ScanMetricsRow(
                scannedCount: result?.scannedEntriesCount ?? 0,
                vulnerabilityCount: result?.vulnerabilityCount ?? 0,
                duration: result?.duration ?? Duration.zero,
              ),
            ],
          ),
          if (result != null && result.vulnerabilities.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...result.vulnerabilities.map((m) => VulnerabilityTile(match: m)),
          ],
        ],
      ),
    );
  }
}