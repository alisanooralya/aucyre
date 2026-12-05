import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../features/playlist/bloc/playlist_bloc.dart';
import '../features/playlist/bloc/playlist_event.dart';
import '../features/playlist/bloc/playlist_state.dart';
import '../features/playlist/models/playlist_info.dart';
import '../features/playlist/repository/playlist_repository.dart';
import '../features/search/models/search_result.dart';
import '../widgets/expandable_description.dart';
import '../widgets/search_result_tile.dart';
import 'channel_page.dart';
import 'player_page.dart';

class PlaylistDetailPage extends StatelessWidget {
  const PlaylistDetailPage({required this.url, super.key});

  final String url;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PlaylistBloc(const PlaylistRepository())
        ..add(PlaylistOpened(url)),
      child: const _PlaylistDetailView(),
    );
  }
}

class _PlaylistDetailView extends StatefulWidget {
  const _PlaylistDetailView();

  @override
  State<_PlaylistDetailView> createState() => _PlaylistDetailViewState();
}

class _PlaylistDetailViewState extends State<_PlaylistDetailView> {
  final ScrollController _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  @override
  void dispose() {
    _controller.removeListener(_onScroll);
    _controller.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_controller.hasClients) return;
    final position = _controller.position;
    if (position.pixels < position.maxScrollExtent - 200) return;

    final bloc = context.read<PlaylistBloc>();
    final state = bloc.state;
    if (state.hasMore && state is! PlaylistLoadingMore) {
      bloc.add(const PlaylistLoadMore());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Playlist')),
      body: BlocBuilder<PlaylistBloc, PlaylistState>(
        builder: (context, state) {
          if (state is PlaylistInitial || state is PlaylistLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.info == null) {
            return Center(
              child: Text(state is PlaylistError ? state.message : 'No playlist'),
            );
          }

          final info = state.info!;
          final videos = state.videos;
          final showLoader = state is PlaylistLoadingMore;
          final error = state is PlaylistError ? state.message : null;

          return ListView.builder(
            controller: _controller,
            padding: const EdgeInsets.all(12),
            itemCount: videos.length + (showLoader || error != null ? 2 : 1),
            itemBuilder: (context, index) {
              if (index == 0) return _PlaylistHeader(info: info);
              if (index == videos.length + 1) {
                if (error != null) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(error, textAlign: TextAlign.center),
                  );
                }
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              return _NumberedVideo(
                number: index,
                video: videos[index - 1],
              );
            },
          );
        },
      ),
    );
  }
}

class _PlaylistHeader extends StatelessWidget {
  const _PlaylistHeader({required this.info});

  final PlaylistInfoData info;

  @override
  Widget build(BuildContext context) {
    final banner = info.banner;
    final image = banner != null && banner.isNotEmpty ? banner : info.thumbnail;
    final avatar = info.uploaderAvatar;
    final description = info.description;

    return GlassContainer.card(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (image != null && image.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                image,
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox(height: 160),
              ),
            ),
          const SizedBox(height: 12),
          Text(
            info.name,
            style: Theme.of(context).textTheme.titleMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (info.uploader.isNotEmpty) ...[
            const SizedBox(height: 8),
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: info.uploaderUrl.isEmpty
                  ? null
                  : () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ChannelPage(url: info.uploaderUrl),
                        ),
                      ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundImage: avatar == null || avatar.isEmpty
                          ? null
                          : NetworkImage(avatar),
                      child: avatar == null || avatar.isEmpty
                          ? const Icon(Icons.person, size: 18)
                          : null,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        info.uploader,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(Icons.chevron_right, size: 18),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 4),
          Text(_videoCount(info.videoCount)),
          if (description != null && description.isNotEmpty) ...[
            const SizedBox(height: 8),
            ExpandableDescription(text: description),
          ],
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _NumberedVideo extends StatelessWidget {
  const _NumberedVideo({required this.number, required this.video});

  final int number;
  final SearchVideo video;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              '$number',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Expanded(
            child: SearchResultTile(
              item: video,
              subtitle: '${_formatCount(video.views)} views · '
                  '${_duration(video.duration)}',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => PlayerPage(video: video)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _videoCount(int count) {
  if (count < 0) return 'Playlist';
  return '${_formatCount(count)} videos';
}

String _duration(int seconds) {
  if (seconds < 0) return '--:--';
  final duration = Duration(seconds: seconds);
  return '${duration.inMinutes}:'
      '${(duration.inSeconds % 60).toString().padLeft(2, '0')}';
}

String _formatCount(int? count) {
  if (count == null || count < 0) return '—';
  if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
  if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
  return '$count';
}
