
import 'package:flutter/material.dart';
import 'web_page.dart';
import 'offline_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'قصص الواقع اليمني',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF173B5E),
        foregroundColor: Colors.white,
      ),
      body: IndexedStack(
        index: selectedTab,
        children: const [
          WebPage(),
          SavedStoriesPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: (index) {
          setState(() => selectedTab = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.public),
            label: 'الموقع',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark),
            label: 'القصص المحفوظة',
          ),
        ],
      ),
    );
  }
}

class SavedStoriesPage extends StatefulWidget {
  const SavedStoriesPage({super.key});

  @override
  State<SavedStoriesPage> createState() =>
      _SavedStoriesPageState();
}

class _SavedStoriesPageState extends State<SavedStoriesPage> {
  final TextEditingController searchController =
      TextEditingController();

  String searchQuery = '';

  void refresh() {
    setState(() {});
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: searchController,
            onChanged: (value) {
              setState(() => searchQuery = value);
            },
            decoration: InputDecoration(
              hintText: 'ابحث في القصص المحفوظة',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: OfflineService.getStories(
              query: searchQuery,
            ),
            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (snapshot.hasError) {
                return const Center(
                  child: Text('حدث خطأ في قراءة القصص'),
                );
              }

              final stories = snapshot.data ?? [];

              if (stories.isEmpty) {
                return const Center(
                  child: Text(
                    'لا توجد قصص محفوظة',
                    style: TextStyle(fontSize: 17),
                  ),
                );
              }

              return ListView.builder(
                itemCount: stories.length,
                itemBuilder: (context, index) {
                  final story = stories[index];

                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.menu_book),
                      ),
                      title: Text(
                        story['title'] ?? 'قصة محفوظة',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: const Text(
                        'محفوظة على الهاتف',
                      ),
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        onPressed: () async {
                          await OfflineService.deleteStory(
                            story['url'],
                          );
                          refresh();
                        },
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => OfflineReader(
                              story: story,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class OfflineReader extends StatelessWidget {
  final Map<String, dynamic> story;

  const OfflineReader({
    super.key,
    required this.story,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          story['title'] ?? 'قراءة القصة',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: SelectableText(
          story['content'] ?? '',
          textDirection: TextDirection.rtl,
          style: const TextStyle(
            fontSize: 18,
            height: 2,
            color: Color(0xFF20252B),
          ),
        ),
      ),
    );
  }
}
