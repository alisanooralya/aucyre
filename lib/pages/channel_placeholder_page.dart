import 'package:material_ui/material_ui.dart';

class ChannelPlaceholderPage extends StatelessWidget {
  const ChannelPlaceholderPage({required this.url, super.key});

  final String url;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Channel')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.live_tv, size: 48),
              const SizedBox(height: 12),
              const Text('Halaman channel belum tersedia.'),
              const SizedBox(height: 8),
              Text(
                url,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
