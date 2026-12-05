import 'package:material_ui/material_ui.dart';

import '../widgets/app_card.dart';

class ChannelPage extends StatelessWidget {
  const ChannelPage({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 112),
      children: [
        Text('Channels', style: textTheme.headlineSmall),
        const SizedBox(height: 16),
        const AppCard(
          icon: Icons.live_tv,
          title: 'Live sessions',
          subtitle: 'Streams happening now',
        ),
        const AppCard(
          icon: Icons.podcasts,
          title: 'Podcasts',
          subtitle: 'Shows you follow',
        ),
        const AppCard(
          icon: Icons.subscriptions,
          title: 'Subscriptions',
          subtitle: 'Latest from your channels',
        ),
      ],
    );
  }
}
