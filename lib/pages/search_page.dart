import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../features/search/bloc/search_bloc.dart';
import '../features/search/bloc/search_event.dart';
import '../features/search/bloc/search_state.dart';
import '../features/search/models/search_result.dart';
import '../features/search/repository/search_repository.dart';
import 'player_page.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SearchBloc(const SearchRepository()),
      child: const _SearchView(),
    );
  }
}

class _SearchView extends StatefulWidget {
  const _SearchView();

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      context.read<SearchBloc>().add(SearchQueryChanged(value));
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels < position.maxScrollExtent - 200) return;

    final bloc = context.read<SearchBloc>();
    final state = bloc.state;
    if (state.hasMore && state is! SearchLoadingMore) {
      bloc.add(const SearchLoadMore());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: GlassContainer.card(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: TextField(
              controller: _controller,
              onChanged: _onQueryChanged,
              decoration: const InputDecoration(
                hintText: 'Search videos, channels, playlists',
                prefixIcon: Icon(Icons.search),
                border: InputBorder.none,
              ),
            ),
          ),
        ),
        Expanded(
          child: BlocBuilder<SearchBloc, SearchState>(
            builder: (context, state) {
              if (state is SearchInitial) {
                return const Center(child: Text('Type to search'));
              }
              if (state is SearchLoading && state.items.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state.items.isEmpty && state is SearchError) {
                return Center(child: Text(state.message));
              }
              return _ResultsList(
                controller: _scrollController,
                items: state.items,
                showLoader: state is SearchLoadingMore,
                error: state is SearchError ? state.message : null,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ResultsList extends StatelessWidget {
  const _ResultsList({
    required this.controller,
    required this.items,
    required this.showLoader,
    this.error,
  });

  final ScrollController controller;
  final List<SearchResult> items;
  final bool showLoader;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 112),
      itemCount: items.length + (showLoader || error != null ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == items.length) {
          if (error != null) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Text(error!, textAlign: TextAlign.center),
            );
          }
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _tile(context, items[index]),
        );
      },
    );
  }

  Widget _tile(BuildContext context, SearchResult result) {
    switch (result) {
      case final SearchVideo video:
        return _ResultTile(
          thumbnail: video.thumbnail,
          title: video.title,
          subtitle: '${video.uploader} · ${_duration(video.duration)} · '
              '${_views(video.views)} views',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => PlayerPage(video: video)),
          ),
        );
      case SearchChannel(:final title, :final subscribers):
        return _ResultTile(
          thumbnail: result.thumbnail,
          title: title,
          subtitle: '${_views(subscribers)} subscribers',
        );
      case SearchPlaylist(:final title, :final uploader, :final videoCount):
        return _ResultTile(
          thumbnail: result.thumbnail,
          title: title,
          subtitle: '$uploader · $videoCount videos',
        );
    }
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({
    required this.thumbnail,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final String thumbnail;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GlassContainer.card(
      padding: const EdgeInsets.all(8),
      child: ListTile(
        leading: _Thumbnail(url: thumbnail),
        title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
        onTap: onTap,
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      height: 56,
      child: url.isEmpty
          ? const Icon(Icons.image_not_supported)
          : Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const Icon(Icons.image_not_supported),
            ),
    );
  }
}

String _duration(int seconds) {
  if (seconds < 0) return '--:--';
  final duration = Duration(seconds: seconds);
  final minute = duration.inMinutes.toString();
  final second = (duration.inSeconds % 60).toString().padLeft(2, '0');
  return '$minute:$second';
}

String _views(int count) {
  if (count < 0) return '—';
  if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
  if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
  return '$count';
}
