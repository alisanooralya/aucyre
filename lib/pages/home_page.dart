import 'package:material_ui/material_ui.dart';

import '../widgets/app_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 112),
      children: [
        Text('Welcome to Aucyre', style: textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          'Discover something new to listen to.',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        const AppCard(
          icon: Icons.history,
          title: 'Recently played',
          subtitle: 'Jump back in where you left off',
        ),
        const AppCard(
          icon: Icons.trending_up,
          title: 'Trending now',
          subtitle: 'What everyone is listening to',
        ),
        const AppCard(
          icon: Icons.favorite_border,
          title: 'Made for you',
          subtitle: 'Picks based on your taste',
        ),
      ],
    );
  }
}
