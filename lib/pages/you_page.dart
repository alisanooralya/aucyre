import 'package:material_ui/material_ui.dart';

class YouPage extends StatelessWidget {
  const YouPage({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 112),
      children: [
        Text('You', style: textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          'Account features are coming soon.',
          style: textTheme.bodyMedium,
        ),
      ],
    );
  }
}
