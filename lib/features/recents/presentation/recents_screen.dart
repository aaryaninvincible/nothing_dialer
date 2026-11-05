import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/nothing_colors.dart';
import '../../../core/theme/nothing_typography.dart';
import '../../../core/widgets/dot_matrix_text.dart';
import '../../../core/widgets/glass_button.dart';
import '../../../core/widgets/glass_container.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../data/models/call_log_model.dart';
import '../../dialer/viewmodel/dialer_viewmodel.dart';
import '../viewmodel/recents_viewmodel.dart';

class RecentsScreen extends ConsumerWidget {
  const RecentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recentsState = ref.watch(recentsViewModelProvider);
    final recentsNotifier = ref.read(recentsViewModelProvider.notifier);
    final dialerNotifier = ref.read(dialerViewModelProvider.notifier);

    // Group logs into Today and Yesterday/Older
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    final todayLogs = <CallLogModel>[];
    final yesterdayLogs = <CallLogModel>[];
    final olderLogs = <CallLogModel>[];

    for (final log in recentsState.filteredLogs) {
      final logDate = DateTime(log.timestamp.year, log.timestamp.month, log.timestamp.day);
      if (logDate.isAtSameMomentAs(today)) {
        todayLogs.add(log);
      } else if (logDate.isAtSameMomentAs(yesterday)) {
        yesterdayLogs.add(log);
      } else {
        olderLogs.add(log);
      }
    }

    return Scaffold(
      backgroundColor: NothingColors.black,
      body: SafeArea(
        bottom: false,
        child: ResponsiveLayout(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar with Dot Matrix "Phone", Search, and More
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const DotMatrixText(
                      'Phone',
                      fontSize: 26,
                      letterSpacing: 2.0,
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.search_rounded, color: NothingColors.textPrimary, size: 22),
                          onPressed: () {
                            context.go('/contacts');
                          },
                        ),
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert_rounded, color: NothingColors.textPrimary, size: 22),
                          color: NothingColors.surface,
                          onSelected: (val) {
                            if (val == 'clear') {
                              _confirmClear(context, recentsNotifier);
                            } else if (val == 'settings') {
                              context.push('/settings');
                            }
                          },
                          itemBuilder: (ctx) => [
                            const PopupMenuItem(value: 'settings', child: Text('Call Settings')),
                            const PopupMenuItem(value: 'clear', child: Text('Clear Call History')),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Segmented Pills [ Recents ] [ Contacts ] [ Favorites ]
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    _buildSegmentPill('Recents', isSelected: true, onTap: () {}),
                    const SizedBox(width: 8),
                    _buildSegmentPill('Contacts', isSelected: false, onTap: () => context.go('/contacts')),
                    const SizedBox(width: 8),
                    _buildSegmentPill('Favorites', isSelected: false, onTap: () => context.go('/favourites')),
                  ],
                ),
              ),

              // Call Log List grouped by Today & Yesterday
              Expanded(
                child: recentsState.isLoading
                    ? const Center(child: CircularProgressIndicator(color: NothingColors.textPrimary))
                    : recentsState.filteredLogs.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.phone_missed_outlined, size: 48, color: NothingColors.textDisabled),
                                const SizedBox(height: 12),
                                Text(
                                  'NO RECENT CALLS',
                                  style: NothingTypography.dotMatrixHeader.copyWith(
                                    fontSize: 16,
                                    color: NothingColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                            children: [
                              if (todayLogs.isNotEmpty) ...[
                                _buildSectionTitle('Today'),
                                ...todayLogs.map((log) => _buildCallItem(context, log, dialerNotifier, recentsNotifier)),
                              ],
                              if (yesterdayLogs.isNotEmpty) ...[
                                _buildSectionTitle('Yesterday'),
                                ...yesterdayLogs.map((log) => _buildCallItem(context, log, dialerNotifier, recentsNotifier)),
                              ],
                              if (olderLogs.isNotEmpty) ...[
                                _buildSectionTitle('Older'),
                                ...olderLogs.map((log) => _buildCallItem(context, log, dialerNotifier, recentsNotifier)),
                              ],
                            ],
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSegmentPill(String label, {required bool isSelected, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white.withOpacity(0.18) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.white.withOpacity(0.3) : Colors.white.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: NothingTypography.bodyMedium.copyWith(
            color: isSelected ? NothingColors.textPrimary : NothingColors.textSecondary,
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 8, left: 4),
      child: Text(
        title,
        style: NothingTypography.caption.copyWith(
          color: NothingColors.textMuted,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildCallItem(
    BuildContext context,
    CallLogModel log,
    DialerViewModel dialerNotifier,
    RecentsViewModel recentsNotifier,
  ) {
    final isMissed = log.type == CallLogType.missed || log.type == CallLogType.rejected;
    final title = log.contactName.isNotEmpty ? log.contactName : log.phoneNumber;
    final timeStr = DateFormat('hh:mm a').format(log.timestamp);

    IconData typeIcon;
    Color iconColor;
    String statusPrefix;

    switch (log.type) {
      case CallLogType.incoming:
        typeIcon = Icons.call_received_rounded;
        iconColor = NothingColors.callGreen;
        statusPrefix = 'Incoming';
        break;
      case CallLogType.outgoing:
        typeIcon = Icons.call_made_rounded;
        iconColor = NothingColors.textSecondary;
        statusPrefix = 'Outgoing';
        break;
      case CallLogType.missed:
        typeIcon = Icons.call_missed_rounded;
        iconColor = NothingColors.nothingRed;
        statusPrefix = 'Missed';
        break;
      case CallLogType.rejected:
        typeIcon = Icons.call_end_rounded;
        iconColor = NothingColors.nothingRed;
        statusPrefix = 'Rejected';
        break;
    }

    return Dismissible(
      key: Key('recents_${log.id}_${log.timestamp.millisecondsSinceEpoch}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: NothingColors.nothingRed.withOpacity(0.2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: NothingColors.nothingRed),
      ),
      onDismissed: (_) {
        if (log.id != null) {
          recentsNotifier.deleteLog(log.id!);
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: NothingColors.surface.withOpacity(0.4),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        child: Row(
          children: [
            // Avatar
            _buildAvatar(title),
            const SizedBox(width: 14),
            // Contact Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: NothingTypography.titleMedium.copyWith(
                      color: isMissed ? NothingColors.nothingRed : NothingColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Icon(typeIcon, size: 14, color: iconColor),
                      const SizedBox(width: 5),
                      Text(
                        '$statusPrefix • $timeStr',
                        style: NothingTypography.caption.copyWith(
                          color: isMissed ? NothingColors.nothingRed.withOpacity(0.85) : NothingColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Right Phone Call Icon
            IconButton(
              icon: const Icon(Icons.call_outlined, color: NothingColors.textPrimary, size: 20),
              onPressed: () => dialerNotifier.makeCall(log.phoneNumber),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(String name) {
    // If Anurag, show portrait
    if (name.toLowerCase() == 'anurag') {
      return Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          image: const DecorationImage(
            image: AssetImage('assets/images/anurag_portrait.jpg'),
            fit: BoxFit.cover,
          ),
          border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.5),
        ),
      );
    }

    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(0.08),
        border: Border.all(color: Colors.white.withOpacity(0.14)),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: NothingTypography.titleMedium.copyWith(fontSize: 18),
      ),
    );
  }

  void _confirmClear(BuildContext context, RecentsViewModel notifier) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Clear Call History?', style: NothingTypography.titleMedium),
        content: Text('All recent call logs will be removed from local storage.', style: NothingTypography.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Cancel', style: NothingTypography.caption.copyWith(color: NothingColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              notifier.clearAll();
              Navigator.of(ctx).pop();
            },
            child: Text('Clear All', style: NothingTypography.caption.copyWith(color: NothingColors.nothingRed, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
