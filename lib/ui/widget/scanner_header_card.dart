import 'package:flutter/material.dart';
import 'signature_sync_card.dart';

class ScannerHeaderCard extends StatelessWidget {
  final VoidCallback? onOpenGenerator;

  const ScannerHeaderCard({
    super.key,
    this.onOpenGenerator,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD6E4F0)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        runAlignment: WrapAlignment.center,
        spacing: 16,
        runSpacing: 16,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1D8FE1), Color(0xFF0B57A4)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.shield, color: Colors.white, size: 36),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: const TextSpan(
                      style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
                      children: [
                        TextSpan(
                          text: 'WindSecure ',
                          style: TextStyle(color: Color(0xFF0F2942)),
                        ),
                        TextSpan(
                          text: 'Scanner',
                          style: TextStyle(color: Color(0xFF1677D2)),
                        ),
                      ],
                    ),
                  ),
                  const Text(
                    'Détectez rapidement les logiciels vulnérables sur votre système.',
                    style: TextStyle(fontSize: 14, color: Color(0xFF475569)),
                  ),
                ],
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (onOpenGenerator != null) ...[
                TextButton.icon(
                  onPressed: onOpenGenerator,
                  icon: const Icon(Icons.build_circle_outlined),
                  label: const Text('Générateur'),
                ),
                const SizedBox(width: 8),
              ],
              const SignatureSyncCard(),
            ],
          ),
        ],
      ),
    );
  }
}