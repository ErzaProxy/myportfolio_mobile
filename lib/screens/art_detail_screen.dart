import 'package:flutter/material.dart';
import 'package:myportfolio_mobile/models/art.dart';
import 'package:myportfolio_mobile/services/api_client.dart';
import 'package:provider/provider.dart';

class ArtDetailScreen extends StatelessWidget {
  const ArtDetailScreen({required this.art, super.key});

  final Art art;

  @override
  Widget build(BuildContext context) {
    final baseUrl = context.read<ApiClient>().baseUrl;
    final hasImage = art.url.trim().isNotEmpty;
    final imageUrl = art.url.startsWith('http')
        ? art.url
        : '$baseUrl${art.url}';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          art.nama,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF33CCBB),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hasImage) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12.0),
                child: Image.network(
                  imageUrl,
                  width: double.infinity,
                  height: 280,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 200,
                      width: double.infinity,
                      color: Colors.grey.shade200,
                      alignment: Alignment.center,
                      child: const Text('Gambar tidak dapat dimuat'),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16.0),
            ],
            Text(
              art.nama,
              style: const TextStyle(
                fontSize: 24.0,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8.0),
            Row(
              children: [
                const Icon(Icons.favorite, color: Colors.redAccent, size: 20),
                const SizedBox(width: 6),
                Text(
                  '${art.loveCount} Loves',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            if (art.lovedByNames.isNotEmpty) ...[
              const SizedBox(height: 4.0),
              Text(
                'Disukai oleh: ${art.lovedByNames}',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 13.0),
              ),
            ],
            const SizedBox(height: 16.0),
            const Text(
              'Deskripsi Karya',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.0),
            ),
            const SizedBox(height: 4.0),
            Text(art.deskripsi),
            const SizedBox(height: 16.0),
            const Text(
              'URL Gambar',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.0),
            ),
            const SizedBox(height: 4.0),
            SelectableText(
              art.url,
              style: const TextStyle(
                color: Color(0xFF33CCBB),
                decoration: TextDecoration.underline,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
