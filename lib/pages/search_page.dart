import 'package:material_ui/material_ui.dart';

import '../widgets/app_card.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 112),
      children: const [
        TextField(
          decoration: InputDecoration(
            hintText: 'Search songs, artists, playlists',
            prefixIcon: Icon(Icons.search),
            border: OutlineInputBorder(),
          ),
        ),
        SizedBox(height: 24),
        AppCard(
          icon: Icons.music_note,
          title: 'Songs',
          subtitle: 'Browse the whole library',
        ),
        AppCard(
          icon: Icons.person_outline,
          title: 'Artists',
          subtitle: 'Find your favorite creators',
        ),
        AppCard(
          icon: Icons.album_outlined,
          title: 'Albums',
          subtitle: 'Explore full releases',
        ),
      ],
    );
  }
}
