import 'package:material_ui/material_ui.dart';

/// Gambar jaringan dengan placeholder saat URL kosong atau gagal dimuat.
class RemoteImage extends StatelessWidget {
  const RemoteImage({required this.url, super.key});

  final String url;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return const Center(child: Icon(Icons.image_not_supported, size: 36));
    }

    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const Center(
        child: Icon(Icons.image_not_supported, size: 36),
      ),
    );
  }
}
