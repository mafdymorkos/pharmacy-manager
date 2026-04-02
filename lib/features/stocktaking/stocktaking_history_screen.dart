import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/core/errors/error_mapper.dart';
import 'package:pharmacy_manager/core/widgets/app_scaffold.dart';
import 'package:pharmacy_manager/features/stocktaking/stocktaking_session_screen.dart';
import 'package:pharmacy_manager/features/stocktaking/widgets/stocktaking_session_history_card.dart';
import 'package:pharmacy_manager/models/stocktaking_history_item_model.dart';
import 'package:pharmacy_manager/providers/stocktaking_provider.dart';

class StocktakingHistoryScreen extends ConsumerWidget {
  final String pharmacyId;
  final String pharmacyName;

  const StocktakingHistoryScreen({
    super.key,
    required this.pharmacyId,
    required this.pharmacyName,
  });

  Future<void> _openOrCreateSession(BuildContext context, WidgetRef ref) async {
    final repo = ref.read(stocktakingRepositoryProvider);
    final session = await repo.getOrCreateOpenSession(pharmacyId: pharmacyId);

    if (!context.mounted) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => StocktakingSessionScreen(
              pharmacyId: pharmacyId,
              pharmacyName: pharmacyName,
              sessionId: session.id,
            ),
      ),
    );

    ref.invalidate(stocktakingSessionsProvider(pharmacyId));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionsAsync = ref.watch(stocktakingSessionsProvider(pharmacyId));
    final colorScheme = Theme.of(context).colorScheme;

    return AppScaffold(
      title: 'Stocktaking',
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(stocktakingSessionsProvider(pharmacyId));
          await ref.read(stocktakingSessionsProvider(pharmacyId).future);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _HistoryHeader(
              pharmacyName: pharmacyName,
              colorScheme: colorScheme,
            ),
            const SizedBox(height: 16),
            sessionsAsync.when(
              loading: () => const _LoadingSection(),
              error:
                  (e, _) => _ErrorSection(
                    message: getErrorMessage(e),
                    onRetry: () {
                      ref.invalidate(stocktakingSessionsProvider(pharmacyId));
                    },
                  ),
              data: (sessions) {
                final summary = _HistorySummary.fromItems(sessions);

                return Column(
                  children: [
                    _HistoryOverview(
                      summary: summary,
                      colorScheme: colorScheme,
                    ),
                    const SizedBox(height: 18),
                    _SectionTitle(
                      title: 'Session History',
                      subtitle:
                          'Open sessions can be resumed. Completed sessions remain available for review.',
                    ),
                    const SizedBox(height: 10),
                    if (sessions.isEmpty)
                      _EmptyHistoryState(
                        onStartPressed:
                            () => _openOrCreateSession(context, ref),
                      )
                    else
                      Column(
                        children:
                            sessions.map((item) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: StocktakingSessionHistoryCard(
                                  item: item,
                                  onTap: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (_) => StocktakingSessionScreen(
                                              pharmacyId: pharmacyId,
                                              pharmacyName: pharmacyName,
                                              sessionId: item.session.id,
                                            ),
                                      ),
                                    );

                                    ref.invalidate(
                                      stocktakingSessionsProvider(pharmacyId),
                                    );
                                  },
                                ),
                              );
                            }).toList(),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openOrCreateSession(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Count'),
      ),
    );
  }
}

class _HistoryHeader extends StatelessWidget {
  final String pharmacyName;
  final ColorScheme colorScheme;

  const _HistoryHeader({required this.pharmacyName, required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          colors: [
            colorScheme.primary,
            colorScheme.primary.withValues(alpha: 0.78),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: Colors.white.withValues(alpha: 0.16),
            child: const Icon(
              Icons.fact_check_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Stocktaking History',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  pharmacyName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Review previous counts or start a new stocktaking session.',
                  style: TextStyle(color: Colors.white70, fontSize: 12.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryOverview extends StatelessWidget {
  final _HistorySummary summary;
  final ColorScheme colorScheme;

  const _HistoryOverview({required this.summary, required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    final items = [
      _OverviewItem(
        title: 'Total Sessions',
        value: summary.totalSessions.toString(),
        icon: Icons.history_rounded,
      ),
      _OverviewItem(
        title: 'Open',
        value: summary.openSessions.toString(),
        icon: Icons.pending_actions_rounded,
      ),
      _OverviewItem(
        title: 'Completed',
        value: summary.completedSessions.toString(),
        icon: Icons.task_alt_rounded,
      ),
      _OverviewItem(
        title: 'Differences',
        value: summary.totalDifferences.toString(),
        icon: Icons.warning_amber_rounded,
      ),
    ];

    return GridView.builder(
      itemCount: items.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.45,
      ),
      itemBuilder: (context, index) {
        final item = items[index];

        return Card(
          elevation: 1.5,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(item.icon, color: colorScheme.primary),
                ),
                const Spacer(),
                Text(
                  item.title,
                  style: TextStyle(
                    color: Colors.grey[700],
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  item.value,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _OverviewItem {
  final String title;
  final String value;
  final IconData icon;

  const _OverviewItem({
    required this.title,
    required this.value,
    required this.icon,
  });
}

class _HistorySummary {
  final int totalSessions;
  final int openSessions;
  final int completedSessions;
  final int totalDifferences;

  const _HistorySummary({
    required this.totalSessions,
    required this.openSessions,
    required this.completedSessions,
    required this.totalDifferences,
  });

  factory _HistorySummary.fromItems(List<StocktakingHistoryItemModel> items) {
    int open = 0;
    int completed = 0;
    int differences = 0;

    for (final item in items) {
      if (item.session.isOpen) {
        open++;
      } else {
        completed++;
      }

      differences += item.differenceCount;
    }

    return _HistorySummary(
      totalSessions: items.length,
      openSessions: open,
      completedSessions: completed,
      totalDifferences: differences,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionTitle({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(subtitle, style: TextStyle(color: Colors.grey[700], fontSize: 13)),
      ],
    );
  }
}

class _LoadingSection extends StatelessWidget {
  const _LoadingSection();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 40),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

class _ErrorSection extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorSection({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Colors.red,
              size: 28,
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyHistoryState extends StatelessWidget {
  final VoidCallback onStartPressed;

  const _EmptyHistoryState({required this.onStartPressed});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.10),
              child: Icon(
                Icons.inventory_2_outlined,
                color: Theme.of(context).colorScheme.primary,
                size: 30,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'No stocktaking sessions yet',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              'Start the first count for this pharmacy. You can review, save, and adjust differences safely.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[700], fontSize: 13),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onStartPressed,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Start First Session'),
            ),
          ],
        ),
      ),
    );
  }
}
