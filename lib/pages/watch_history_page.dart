import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/history_video.dart';
import '../widgets/empty_state.dart';
import '../widgets/watch_history_tile.dart';
import 'player_page.dart';

class WatchHistoryPage extends StatelessWidget {
  const WatchHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final dao = context.read<AppDatabase>().watchHistoryDao;

    return StreamBuilder<List<WatchHistoryData>>(
      stream: dao.watchAll(),
      builder: (context, snapshot) {
        final entries = snapshot.data ?? const <WatchHistoryData>[];

        return Scaffold(
          appBar: AppBar(
            title: const Text('Watch history'),
            actions: [
              if (entries.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.delete_sweep),
                  tooltip: 'Clear all',
                  onPressed: dao.deleteAll,
                ),
            ],
          ),
          body: entries.isEmpty
              ? const EmptyState(
                  icon: Icons.history,
                  title: 'No watch history',
                  message: 'Videos you watch will show up here.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                  itemCount: entries.length,
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: WatchHistoryTile(
                        entry: entry,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                PlayerPage(video: videoFromHistory(entry)),
                          ),
                        ),
                        onDelete: () => dao.deleteOne(entry.videoId),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
