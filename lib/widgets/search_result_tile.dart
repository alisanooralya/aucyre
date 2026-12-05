import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../features/search/models/search_result.dart';

class SearchResultTile extends StatelessWidget {
  const SearchResultTile({
    required this.item,
    required this.subtitle,
    this.onTap,
    this.uploader,
    this.onUploaderTap,
    this.trailing,
    super.key,
  });

  final SearchResult item;
  final String subtitle;
  final VoidCallback? onTap;
  final String? uploader;
  final VoidCallback? onUploaderTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final uploader = this.uploader;
    final hasUploader = uploader != null && uploader.isNotEmpty;

    return GlassContainer.card(
      padding: const EdgeInsets.all(8),
      child: ListTile(
        leading: _Thumbnail(item: item),
        title: Text(
          item.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: hasUploader
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: onUploaderTap,
                    child: Text(
                      uploader,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              )
            : Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
        isThreeLine: hasUploader,
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.item});

  final SearchResult item;

  @override
  Widget build(BuildContext context) {
    return switch (item) {
      final SearchChannel channel => _ChannelThumbnail(url: channel.thumbnail),
      final SearchPlaylist playlist => _PlaylistThumbnail(
          url: playlist.thumbnail,
          videoCount: playlist.videoCount,
        ),
      final SearchVideo video => _VideoThumbnail(url: video.thumbnail),
    };
  }
}

class _RemoteImage extends StatelessWidget {
  const _RemoteImage({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return const Icon(Icons.image_not_supported);

    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const Icon(Icons.image_not_supported),
    );
  }
}

class _VideoThumbnail extends StatelessWidget {
  const _VideoThumbnail({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      height: 56,
      child: _RemoteImage(url: url),
    );
  }
}

class _ChannelThumbnail extends StatelessWidget {
  const _ChannelThumbnail({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 56,
      height: 56,
      child: ClipOval(child: _RemoteImage(url: url)),
    );
  }
}

class _PlaylistThumbnail extends StatelessWidget {
  const _PlaylistThumbnail({
    required this.url,
    required this.videoCount,
  });

  final String url;
  final int videoCount;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 96,
        height: 56,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _RemoteImage(url: url),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black54],
                ),
              ),
            ),
            const Center(
              child: Icon(
                Icons.playlist_play,
                color: Colors.white,
                size: 26,
              ),
            ),
            if (videoCount >= 0)
              Positioned(
                right: 4,
                bottom: 4,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 1,
                    ),
                    child: Text(
                      _countLabel(videoCount),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

String _countLabel(int count) {
  if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
  if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
  return '$count';
}
