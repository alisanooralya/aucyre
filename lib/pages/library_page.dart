import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/history_video.dart';
import '../widgets/watch_history_tile.dart';
import 'player_page.dart';
import 'watch_history_page.dart';

class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final dao = context.read<AppDatabase>().watchHistoryDao;
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 112),
      children: [
        Text('Recently watched', style: textTheme.titleMedium),
        const SizedBox(height: 8),
        StreamBuilder<List<WatchHistoryData>>(
          stream: dao.watchRecent(),
          builder: (context, snapshot) {
            final entries = snapshot.data ?? const <WatchHistoryData>[];
            if (entries.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'Videos you watch will appear here.',
                  style: textTheme.bodySmall,
                ),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final entry in entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: WatchHistoryTile(
                      entry: entry,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              PlayerPage(video: videoFromHistory(entry)),
                        ),
                      ),
                    ),
                  ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const WatchHistoryPage(),
                      ),
                    ),
                    child: const Text('See all'),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        Text('Playlists', style: textTheme.titleMedium),
        const SizedBox(height: 8),
        GlassContainer.card(
          padding: const EdgeInsets.all(8),
          child: const ListTile(
            leading: CircleAvatar(child: Icon(Icons.queue_music)),
            title: Text('Coming soon'),
            subtitle: Text('Local playlists are not available yet.'),
          ),
        ),
      ],
    );
  }
}
