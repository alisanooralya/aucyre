import 'package:material_ui/material_ui.dart';

import '../widgets/app_card.dart';

class PlaylistPage extends StatelessWidget {
  const PlaylistPage({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 112),
      children: [
        Text('Your playlists', style: textTheme.headlineSmall),
        const SizedBox(height: 16),
        const AppCard(
          icon: Icons.favorite,
          title: 'Favorites',
          subtitle: '12 songs',
        ),
        const AppCard(
          icon: Icons.queue_music,
          title: 'Focus',
          subtitle: '28 songs',
        ),
        const AppCard(
          icon: Icons.dark_mode,
          title: 'Late night',
          subtitle: '17 songs',
        ),
      ],
    );
  }
}
