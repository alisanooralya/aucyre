import 'package:material_ui/material_ui.dart';

class ExpandableDescription extends StatefulWidget {
  const ExpandableDescription({
    required this.text,
    this.maxLines = 3,
    super.key,
  });

  final String text;
  final int maxLines;

  @override
  State<ExpandableDescription> createState() => _ExpandableDescriptionState();
}

class _ExpandableDescriptionState extends State<ExpandableDescription> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.text,
          maxLines: _expanded ? null : widget.maxLines,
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
