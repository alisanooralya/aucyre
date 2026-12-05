import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/history_video.dart';
import 'search_result_tile.dart';

class WatchHistoryTile extends StatelessWidget {
  const WatchHistoryTile({
    required this.entry,
    required this.onTap,
    this.onDelete,
    super.key,
  });

  final WatchHistoryData entry;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return SearchResultTile(
      item: videoFromHistory(entry),
      uploader: entry.uploaderName.isEmpty ? null : entry.uploaderName,
      subtitle: _watchedLabel(entry.watchedAt),
      onTap: onTap,
      trailing: onDelete == null
          ? null
          : IconButton(
              icon: const Icon(Icons.close, size: 18),
              tooltip: 'Remove',
              onPressed: onDelete,
            ),
    );
  }
}

String _watchedLabel(DateTime time) {
  final difference = DateTime.now().difference(time);
  if (difference.inMinutes < 1) return 'Just now';
  if (difference.inHours < 1) return '${difference.inMinutes}m ago';
  if (difference.inDays < 1) return '${difference.inHours}h ago';
  if (difference.inDays < 7) return '${difference.inDays}d ago';

  final month = time.month.toString().padLeft(2, '0');
  final day = time.day.toString().padLeft(2, '0');
  return '${time.year}-$month-$day';
}
