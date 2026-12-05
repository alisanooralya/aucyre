import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Judul video yang bisa dibuka satu baris atau ditampilkan penuh.
class ExpandableTitle extends StatefulWidget {
  const ExpandableTitle({required this.text, this.style, super.key});

  final String text;
  final TextStyle? style;

  @override
  State<ExpandableTitle> createState() => _ExpandableTitleState();
}

class _ExpandableTitleState extends State<ExpandableTitle> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.text,
          style: widget.style,
          maxLines: _expanded ? null : 2,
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

/// Deskripsi video dengan tautan yang bisa diketuk dan tombol More/Less.
class PlayerDescription extends StatefulWidget {
  const PlayerDescription({required this.text, super.key});

  final String text;

  @override
  State<PlayerDescription> createState() => _PlayerDescriptionState();
}

class _PlayerDescriptionState extends State<PlayerDescription> {
  bool _expanded = false;

  static final RegExp _urlPattern = RegExp(r'https?://[^\s<>"\)\]]+');

  @override
  Widget build(BuildContext context) {
    final text = widget.text.trim();
    if (text.isEmpty) return const SizedBox.shrink();

    final spans = <InlineSpan>[];
    var cursor = 0;
    for (final match in _urlPattern.allMatches(text)) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, match.start)));
      }
      final url = match.group(0)!;
      spans.add(
        TextSpan(
          text: url,
          style: const TextStyle(
            color: Colors.blue,
            decoration: TextDecoration.underline,
          ),
          recognizer: TapGestureRecognizer()
            ..onTap = () => unawaited(
                  launchUrl(
                    Uri.parse(url),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
        ),
      );
      cursor = match.end;
    }
    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor)));
    }

    return GlassContainer.card(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            maxLines: _expanded ? null : 3,
            overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
            text: TextSpan(
              style: Theme.of(context).textTheme.bodyMedium,
              children: spans,
            ),
          ),
          TextButton(
            onPressed: () => setState(() => _expanded = !_expanded),
            child: Text(_expanded ? 'Less' : 'More'),
          ),
        ],
      ),
    );
  }
}
