import '../features/search/models/search_result.dart';
import 'database.dart';

SearchVideo videoFromHistory(WatchHistoryData row) => SearchVideo(
      url: row.url,
      title: row.title,
      thumbnail: row.thumbnail,
      uploader: row.uploaderName,
      uploaderUrl: row.uploaderUrl,
      duration: row.duration,
      views: -1,
      uploaded: '',
    );
