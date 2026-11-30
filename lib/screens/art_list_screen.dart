import 'package:flutter/material.dart';
import 'package:myportfolio_mobile/models/art.dart';
import 'package:myportfolio_mobile/screens/art_detail_screen.dart';
import 'package:myportfolio_mobile/screens/art_form_screen.dart';
import 'package:myportfolio_mobile/services/api_client.dart';
import 'package:myportfolio_mobile/widgets/auth_guard.dart';
import 'package:myportfolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class ArtListScreen extends StatefulWidget {
  const ArtListScreen({super.key});

  @override
  State<ArtListScreen> createState() => _ArtListScreenState();
}

class _ArtListScreenState extends State<ArtListScreen> {
  late Future<List<Art>> _artsFuture;

  @override
  void initState() {
    super.initState();
    _artsFuture = context.read<ApiClient>().getArts();
  }

  Future<void> _reload() async {
    final future = context.read<ApiClient>().getArts();
    setState(() {
      _artsFuture = future;
    });
    await future;
  }

  Future<void> _openAddArt() async {
    final ok = await ensureLoggedIn(context);
    if (!ok || !mounted) return;
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const ArtFormPage()),
    );
    if (created == true && mounted) {
      await _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final baseUrl = context.read<ApiClient>().baseUrl;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Artfolio',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF33CCBB),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Tambah Karya',
            icon: const Icon(Icons.add),
            onPressed: _openAddArt,
          ),
        ],
      ),
      drawer: const LeftDrawer(),
      body: FutureBuilder<List<Art>>(
        future: _artsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Gagal memuat artfolio: ${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _reload,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final arts = snapshot.data ?? const <Art>[];
          if (arts.isEmpty) {
            return RefreshIndicator(
              onRefresh: _reload,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 200),
                  Center(child: Text('Belum ada karya yang ditemukan.')),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: arts.length,
              itemBuilder: (context, index) {
                final art = arts[index];
                final imageUrl = art.url.startsWith('http')
                    ? art.url
                    : '$baseUrl${art.url}';

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ArtDetailScreen(art: art),
                        ),
                      );
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (art.url.trim().isNotEmpty)
                          Image.network(
                            imageUrl,
                            width: double.infinity,
                            height: 180,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 120,
                                color: Colors.grey.shade200,
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.broken_image_outlined,
                                  size: 40,
                                  color: Colors.grey,
                                ),
                              );
                            },
                          ),
                        ListTile(
                          title: Text(
                            art.nama,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              art.deskripsi,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.favorite,
                                color: Colors.redAccent,
                                size: 18,
                              ),
                              const SizedBox(width: 4),
                              Text('${art.loveCount}'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
