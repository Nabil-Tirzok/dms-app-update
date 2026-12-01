import 'package:dms_app/providers/offline_order_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OfflineOrderDrafts extends ConsumerWidget {
  const OfflineOrderDrafts({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final drafts = ref.watch(offlineOrderDraftsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Offline order drafts'),
        backgroundColor: theme.colorScheme.surface,
      ),
      body: drafts.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Could not load offline drafts: $error'),
          ),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const Center(child: Text('No offline order drafts'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final draft = items[index];
              return Card(
                child: ListTile(
                  title: Text(draft.partnerName),
                  subtitle: Text(
                    [
                      draft.saleType == 'secondary' ? 'Secondary' : 'Primary',
                      if (draft.sellerName?.isNotEmpty == true)
                        'Dealer: ${draft.sellerName}',
                      '${draft.itemCount} products',
                      'Saved ${draft.createdAt.toLocal()}',
                      draft.status == 'needs_review'
                          ? 'Needs review before sync'
                          : 'Pending sync',
                    ].join(' · '),
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    tooltip: 'Delete draft',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      await ref
                          .read(offlineOrderRepositoryProvider)
                          .deleteDraft(draft.id);
                      ref.invalidate(offlineOrderDraftsProvider);
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
