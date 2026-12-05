import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../features/home/bloc/home_bloc.dart';
import '../features/home/bloc/home_event.dart';
import '../features/home/bloc/home_state.dart';
import '../features/home/repository/home_repository.dart';
import '../features/search/models/search_result.dart';
import '../widgets/search_result_tile.dart';
import 'channel_page.dart';
import 'player_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeBloc(const HomeRepository())..add(const HomeStarted()),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatefulWidget {
  const _HomeView();

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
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

    final bloc = context.read<HomeBloc>();
    final state = bloc.state;
    if (state.hasMore && state is! HomeLoading && state is! HomeLoadingMore) {
      bloc.add(const HomeLoadMore());
    }
  }

  Future<void> _refresh() async {
    final bloc = context.read<HomeBloc>();
    final state = bloc.state;
    if (state is HomeLoading || state is HomeLoadingMore) return;

    bloc.add(const HomeRefresh());
    await bloc.stream.firstWhere(
      (state) => state is HomeLoaded || state is HomeError,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (state is HomeInitial ||
            (state is HomeLoading && state.videos.isEmpty)) {
          return const Center(child: CircularProgressIndicator());
        }

        final videos = state.videos;
        final showLoader = state is HomeLoadingMore;
        final error = state is HomeError ? state.message : null;
        final trailing = showLoader || error != null;

        return RefreshIndicator(
          onRefresh: _refresh,
          child: videos.isEmpty
              ? ListView(
                  controller: _controller,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(24, 120, 24, 112),
                  children: [
                    Text(
                      error ?? 'No trending videos',
                      textAlign: TextAlign.center,
                    ),
                  ],
                )
              : ListView.builder(
                  controller: _controller,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 112),
                  itemCount: videos.length + (trailing ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == videos.length) {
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

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _videoTile(context, videos[index]),
                    );
                  },
                ),
        );
      },
    );
  }

  Widget _videoTile(BuildContext context, SearchVideo video) {
    return SearchResultTile(
      item: video,
      uploader: video.uploader.isEmpty ? null : video.uploader,
      onUploaderTap: video.uploaderUrl.isEmpty
          ? null
          : () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ChannelPage(url: video.uploaderUrl),
                ),
              ),
      subtitle: '${_formatCount(video.views)} views · '
          '${_duration(video.duration)}',
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => PlayerPage(video: video)),
      ),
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
