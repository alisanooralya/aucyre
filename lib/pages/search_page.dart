import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../features/search/bloc/search_bloc.dart';
import '../features/search/bloc/search_event.dart';
import '../features/search/bloc/search_state.dart';
import '../features/search/models/search_result.dart';
import '../features/search/repository/search_repository.dart';
import '../widgets/search_result_tile.dart';
import 'channel_page.dart';
import 'player_page.dart';
import 'playlist_detail_page.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    final history = context.read<AppDatabase>().searchHistoryDao;

    return BlocProvider(
      create: (_) => SearchBloc(const SearchRepository(), history),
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

  void _onSubmitted(String value) {
    _debounce?.cancel();
    context.read<SearchBloc>().add(SearchSubmitted(value));
  }

  void _applyHistory(String keyword) {
    _debounce?.cancel();
    _controller.value = TextEditingValue(
      text: keyword,
      selection: TextSelection.collapsed(offset: keyword.length),
    );
    context.read<SearchBloc>().add(SearchSubmitted(keyword));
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
              onSubmitted: _onSubmitted,
              textInputAction: TextInputAction.search,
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
                return _HistoryList(onSelected: _applyHistory);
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

class _HistoryList extends StatelessWidget {
  const _HistoryList({required this.onSelected});

  final void Function(String keyword) onSelected;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<SearchBloc>();

    return StreamBuilder(
      stream: bloc.history,
      builder: (context, snapshot) {
        final entries = snapshot.data ?? const [];
        if (entries.isEmpty) {
          return const Center(child: Text('Type to search'));
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 112),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Recent searches',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      bloc.add(const SearchHistoryCleared()),
                  child: const Text('Clear all'),
                ),
              ],
            ),
            for (final entry in entries)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                leading: const Icon(Icons.history),
                title: Text(
                  entry.keyword,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () => onSelected(entry.keyword),
                trailing: IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  tooltip: 'Remove',
                  onPressed: () =>
                      bloc.add(SearchHistoryDeleted(entry.keyword)),
                ),
              ),
          ],
        );
      },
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
          subtitle: '${_views(video.views)} views'
              '${video.uploaded.isEmpty ? '' : ' · ${video.uploaded}'}',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => PlayerPage(video: video)),
          ),
        );
      case SearchChannel(:final subscribers):
        return SearchResultTile(
          item: result,
          subtitle: '${_views(subscribers)} subscribers',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ChannelPage(url: result.url),
            ),
          ),
        );
      case SearchPlaylist(:final uploader, :final videoCount):
        return SearchResultTile(
          item: result,
          subtitle: '$uploader · $videoCount videos',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => PlaylistDetailPage(url: result.url),
            ),
          ),
        );
    }
  }
}

String _views(int count) {
  if (count < 0) return '—';
  if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
  if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
  return '$count';
}
