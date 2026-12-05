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
        leading: _Thumbnail(url: item.thumbnail),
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
