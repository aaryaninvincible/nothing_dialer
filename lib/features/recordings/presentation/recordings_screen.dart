import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/nothing_colors.dart';
import '../../../core/theme/nothing_typography.dart';
import '../../../core/widgets/glass_button.dart';
import '../../../core/widgets/glass_container.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../data/models/call_record_model.dart';
import '../viewmodel/recordings_viewmodel.dart';

class RecordingsScreen extends ConsumerStatefulWidget {
  const RecordingsScreen({super.key});

  @override
  ConsumerState<RecordingsScreen> createState() => _RecordingsScreenState();
}

class _RecordingsScreenState extends ConsumerState<RecordingsScreen> {
  String _activeFilter = 'All'; // 'All', 'Calls', 'Favourites'

  @override
  Widget build(BuildContext context) {
    final recState = ref.watch(recordingsViewModelProvider);
    final recNotifier = ref.read(recordingsViewModelProvider.notifier);

    return Scaffold(
      backgroundColor: NothingColors.black,
      body: SafeArea(
        bottom: false,
        child: ResponsiveLayout(
          child: Column(
            children: [
              // Top Bar matching Screen 6
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Call Recordings',
                          style: NothingTypography.titleMedium.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.search_rounded, color: Colors.white, size: 22),
                          onPressed: () {},
                        ),
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert_rounded, color: Colors.white, size: 22),
                          color: NothingColors.surface,
                          onSelected: (val) {
                            if (val == 'import') {
                              recNotifier.importAudioFile();
                            }
                          },
                          itemBuilder: (ctx) => [
                            const PopupMenuItem(value: 'import', child: Text('Import Audio File')),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Filter Pills [ All ] [ Calls ] [ Favourites ]
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    _buildFilterPill('All'),
                    const SizedBox(width: 8),
                    _buildFilterPill('Calls'),
                    const SizedBox(width: 8),
                    _buildFilterPill('Favourites'),
                  ],
                ),
              ),

              // Recordings List
              Expanded(
                child: recState.recordings.isEmpty
                    ? Center(
                        child: Text(
                          'NO RECORDINGS STORED',
                          style: NothingTypography.caption.copyWith(letterSpacing: 1.5),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                        itemCount: recState.recordings.length,
                        itemBuilder: (context, index) {
                          final rec = recState.recordings[index];
                          return _buildRecordingItem(rec, recState, recNotifier);
                        },
                      ),
              ),

              // Floating Mini Audio Player Bar matching Screen 6
              if (recState.currentPlaying != null || recState.recordings.isNotEmpty)
                _buildFloatingPlayer(context, recState, recNotifier),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterPill(String label) {
    final isSelected = _activeFilter == label;
    return GestureDetector(
      onTap: () => setState(() => _activeFilter = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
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

  Widget _buildRecordingItem(
    CallRecordModel item,
    RecordingsState state,
    RecordingsViewModel notifier,
  ) {
    final isPlayingThis = state.currentPlaying?.id == item.id && state.isPlaying;
    final dateStr = DateFormat('dd MMM, hh:mm a').format(item.timestamp);
    final minutes = (item.durationSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (item.durationSeconds % 60).toString().padLeft(2, '0');
    final durStr = '$minutes:$seconds';

    return GestureDetector(
      onTap: () => notifier.playRecording(item),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: NothingColors.surface.withOpacity(0.4),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        child: Row(
          children: [
            // Play Circle Button
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isPlayingThis ? Colors.white : Colors.white.withOpacity(0.08),
                border: Border.all(color: Colors.white.withOpacity(0.15)),
              ),
              child: Icon(
                isPlayingThis ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: isPlayingThis ? NothingColors.black : Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: NothingTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '$dateStr • $durStr',
                    style: NothingTypography.caption.copyWith(
                      color: NothingColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingPlayer(
    BuildContext context,
    RecordingsState state,
    RecordingsViewModel notifier,
  ) {
    final rec = state.currentPlaying ?? state.recordings.first;
    final posMinutes = state.position.inMinutes.toString().padLeft(2, '0');
    final posSeconds = (state.position.inSeconds % 60).toString().padLeft(2, '0');
    final durMinutes = state.duration.inMinutes.toString().padLeft(2, '0');
    final durSeconds = (state.duration.inSeconds % 60).toString().padLeft(2, '0');

    final maxMillis = state.duration.inMilliseconds.toDouble();
    final curMillis = state.position.inMilliseconds.toDouble().clamp(0.0, maxMillis > 0 ? maxMillis : 1.0);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF141414),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.14)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.6), blurRadius: 24, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top Row: Thumbnail, Title, Timestamps
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  image: rec.title.toLowerCase().contains('anurag')
                      ? const DecorationImage(image: AssetImage('assets/images/anurag_portrait.jpg'), fit: BoxFit.cover)
                      : null,
                  color: Colors.white.withOpacity(0.1),
                ),
                child: rec.title.toLowerCase().contains('anurag')
                    ? null
                    : const Icon(Icons.person, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rec.title,
                      style: NothingTypography.titleMedium.copyWith(fontSize: 15, fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('$posMinutes:$posSeconds', style: NothingTypography.caption.copyWith(fontSize: 10)),
                        Text('$durMinutes:$durSeconds', style: NothingTypography.caption.copyWith(fontSize: 10)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Thin Seek bar
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 4),
              trackHeight: 2,
            ),
            child: Slider(
              value: curMillis,
              min: 0.0,
              max: maxMillis > 0 ? maxMillis : 1.0,
              activeColor: Colors.white,
              inactiveColor: Colors.white12,
              onChanged: (v) => notifier.seek(Duration(milliseconds: v.toInt())),
            ),
          ),
          // Bottom Controls matching Screen 6
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 1x Speed
              GestureDetector(
                onTap: () {
                  final speeds = [0.5, 1.0, 1.25, 1.5, 2.0];
                  final nextIndex = (speeds.indexOf(state.playbackSpeed) + 1) % speeds.length;
                  notifier.setPlaybackSpeed(speeds[nextIndex]);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${state.playbackSpeed.toInt() == state.playbackSpeed ? state.playbackSpeed.toInt() : state.playbackSpeed}x',
                    style: NothingTypography.caption.copyWith(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              // Skip 15s back
              IconButton(
                icon: const Icon(Icons.replay_10_rounded, color: Colors.white, size: 22),
                onPressed: notifier.skipBackward,
              ),
              // Play/Pause circle
              GestureDetector(
                onTap: () => notifier.playRecording(rec),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: Icon(
                    state.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: Colors.black,
                    size: 26,
                  ),
                ),
              ),
              // Skip 15s forward
              IconButton(
                icon: const Icon(Icons.forward_10_rounded, color: Colors.white, size: 22),
                onPressed: notifier.skipForward,
              ),
              // Delete icon
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: Colors.white70, size: 20),
                onPressed: () => notifier.delete(rec),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
