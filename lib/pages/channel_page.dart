import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../features/channel/bloc/channel_bloc.dart';
import '../features/channel/bloc/channel_event.dart';
import '../features/channel/bloc/channel_state.dart';
import '../features/channel/models/channel_info.dart';
import '../features/channel/repository/channel_repository.dart';
import '../features/search/models/search_result.dart';
import '../widgets/search_result_tile.dart';
import 'player_page.dart';

class ChannelPage extends StatelessWidget {
  const ChannelPage({required this.url, super.key});

  final String url;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ChannelBloc(const ChannelRepository())
        ..add(ChannelOpened(url)),
      child: const _ChannelView(),
    );
  }
}

class _ChannelView extends StatefulWidget {
  const _ChannelView();

  @override
  State<_ChannelView> createState() => _ChannelViewState();
}

class _ChannelViewState extends State<_ChannelView> {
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

    final bloc = context.read<ChannelBloc>();
    final state = bloc.state;
    if (state.hasMore && state is! ChannelLoadingMore) {
      bloc.add(const ChannelLoadMore());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Channel')),
      body: BlocBuilder<ChannelBloc, ChannelState>(
        builder: (context, state) {
          if (state is ChannelInitial || state is ChannelLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.info == null) {
            return Center(
              child: Text(state is ChannelError ? state.message : 'No channel'),
            );
          }

          final info = state.info!;
          final videos = state.videos;
          final showLoader = state is ChannelLoadingMore;
          final error = state is ChannelError ? state.message : null;

          return ListView.builder(
            controller: _controller,
            padding: const EdgeInsets.all(12),
            itemCount: videos.length + (showLoader || error != null ? 2 : 1),
            itemBuilder: (context, index) {
              if (index == 0) return _ChannelHeader(info: info);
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

              final video = videos[index - 1];
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SearchResultTile(
                  item: video,
                  subtitle: '${_formatCount(video.views)} views · '
                      '${_duration(video.duration)}',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PlayerPage(video: video),
                    ),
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

class _ChannelHeader extends StatelessWidget {
  const _ChannelHeader({required this.info});

  final ChannelInfoData info;

  @override
  Widget build(BuildContext context) {
    final banner = info.banner;
    final avatar = info.avatar;

    return GlassContainer.card(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (banner != null && banner.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                banner,
                height: 120,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox(height: 120),
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundImage:
                    avatar == null || avatar.isEmpty ? null : NetworkImage(avatar),
                child: avatar == null || avatar.isEmpty
                    ? const Icon(Icons.person)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        info.name,
                        style: Theme.of(context).textTheme.titleMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (info.verified)
                      const Padding(
                        padding: EdgeInsets.only(left: 4),
                        child: Icon(Icons.verified, size: 18),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            info.subscribers == null
                ? 'Channel'
                : '${_formatCount(info.subscribers)} subscribers',
          ),
          if (info.description != null && info.description!.isNotEmpty) ...[
            const SizedBox(height: 8),
            _ExpandableDescription(text: info.description!),
          ],
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _ExpandableDescription extends StatefulWidget {
  const _ExpandableDescription({required this.text});

  final String text;

  @override
  State<_ExpandableDescription> createState() => _ExpandableDescriptionState();
}

class _ExpandableDescriptionState extends State<_ExpandableDescription> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.text,
          maxLines: _expanded ? null : 3,
          overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
        ),
        TextButton(
          onPressed: () => setState(() => _expanded = !_expanded),
          child: Text(_expanded ? 'Less' : 'More'),
        ),
      ],
    );
  }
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
