import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:windsecure/features/viewmodel/sync_view_model.dart';


class SignatureSyncCard extends StatelessWidget {
  const SignatureSyncCard({super.key});

  String _formatDate(DateTime? date) {
    if (date == null) {
      return 'Jamais synchronisée';
    }
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year.toString();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day/$month/$year $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final syncVm = context.watch<SyncViewModel>();
    final isUpToDate = syncVm.status == SyncStatus.upToDate;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD6E4F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isUpToDate ? Icons.check_circle : Icons.sync_problem,
            color: isUpToDate
                ? const Color(0xFF2E9E5B)
                : const Color(0xFFD97706),
            size: 28,
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Base de signatures',
                style: TextStyle(fontSize: 12, color: Color(0xFF475569)),
              ),
              Text(
                syncVm.isSyncing
                    ? 'Mise à jour...'
                    : (isUpToDate ? 'À jour' : 'Hors ligne / Cache'),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: isUpToDate
                      ? const Color(0xFF2E9E5B)
                      : const Color(0xFFD97706),
                ),
              ),
              Text(
                'Dernière mise à jour : ${_formatDate(syncVm.lastSyncAt)}',
                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
              ),
            ],
          ),
          const SizedBox(width: 16),
          OutlinedButton.icon(
            onPressed: syncVm.isSyncing
                ? null
                : () => context.read<SyncViewModel>().syncSignatures(),
            icon: syncVm.isSyncing
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh, size: 18),
            label: const Text('Mettre à jour'),
          ),
        ],
      ),
    );
  }
}