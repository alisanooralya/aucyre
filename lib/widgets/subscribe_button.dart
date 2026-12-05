import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';

class SubscribeButton extends StatelessWidget {
  const SubscribeButton({
    required this.channelUrl,
    required this.name,
    this.avatar,
    super.key,
  });

  final String channelUrl;
  final String name;
  final String? avatar;

  @override
  Widget build(BuildContext context) {
    final dao = context.read<AppDatabase>().subscriptionsDao;

    return StreamBuilder<Subscription?>(
      stream: dao.watchByUrl(channelUrl),
      builder: (context, snapshot) {
        final subscribed = snapshot.data != null;

        return FilledButton.icon(
          onPressed: () {
            if (subscribed) {
              dao.unsubscribe(channelUrl);
            } else {
              dao.subscribe(
                channelUrl: channelUrl,
                name: name,
                avatar: avatar,
              );
            }
          },
          icon: Icon(subscribed ? Icons.check : Icons.add),
          label: Text(subscribed ? 'Subscribed' : 'Subscribe'),
        );
      },
    );
  }
}
