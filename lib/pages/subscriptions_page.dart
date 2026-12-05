import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../widgets/empty_state.dart';
import 'channel_page.dart';

class SubscriptionsPage extends StatelessWidget {
  const SubscriptionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final dao = context.read<AppDatabase>().subscriptionsDao;

    return StreamBuilder<List<Subscription>>(
      stream: dao.watchAll(),
      builder: (context, snapshot) {
        final channels = snapshot.data ?? const <Subscription>[];
        if (channels.isEmpty) {
          return const EmptyState(
            icon: Icons.subscriptions,
            title: 'No subscriptions yet',
            message: 'Open a channel and tap Subscribe to see it here.',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 112),
          itemCount: channels.length,
          itemBuilder: (context, index) {
            final channel = channels[index];
            final avatar = channel.avatar;

            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GlassContainer.card(
                padding: const EdgeInsets.all(8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundImage: avatar == null || avatar.isEmpty
                        ? null
                        : NetworkImage(avatar),
                    child: avatar == null || avatar.isEmpty
                        ? const Icon(Icons.person)
                        : null,
                  ),
                  title: Text(
                    channel.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    'Subscribed ${_dateLabel(channel.subscribedAt)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ChannelPage(url: channel.channelUrl),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

String _dateLabel(DateTime time) {
  final month = time.month.toString().padLeft(2, '0');
  final day = time.day.toString().padLeft(2, '0');
  return '${time.year}-$month-$day';
}
