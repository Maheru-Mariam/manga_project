import 'package:flutter/material.dart';
import 'package:manga_project/models/manga.dart';
import 'package:manga_project/screens/category_screen.dart';
import 'package:manga_project/supabase_client.dart';
import 'manga_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Manga> mangaList = [];
  List<Manga> filteredMangaList = [];
  bool loading = true;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    loadMangas();
  }

  Future<void> loadMangas() async {
    try {
      final response = await supabase.from('mangas').select();
      setState(() {
        mangaList = (response as List)
            .map((item) => Manga.fromJson(item))
            .toList();
        filteredMangaList = mangaList;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading mangas: $e')));
      }
    }
  }

  void searchMangas(String query) {
    setState(() {
      searchQuery = query.toLowerCase();
      if (searchQuery.isEmpty) {
        filteredMangaList = mangaList;
      } else {
        filteredMangaList = mangaList.where((manga) {
          return manga.title.toLowerCase().contains(searchQuery) ||
              manga.author.toLowerCase().contains(searchQuery);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.fromARGB(255, 70, 6, 159),
                Color(0xFF2A002A),
                Colors.black,
              ],
              stops: [0, 0.1, 0.25],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Manga Store",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),

                // Search Bar
                TextField(
                  onChanged: searchMangas,
                  decoration: InputDecoration(
                    hintText: "Search manga...",
                    hintStyle: const TextStyle(color: Colors.grey),
                    prefixIcon: const Icon(Icons.search, color: Colors.white70),
                    filled: true,
                    fillColor: Colors.grey[900],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  style: const TextStyle(color: Colors.white),
                ),

                const SizedBox(height: 16),

                // Categories
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      CategoryChip(
                        label: "All",
                        activeCategory: "All",
                        mangaList: mangaList,
                      ),
                      CategoryChip(
                        label: "Action",
                        activeCategory: "All",
                        mangaList: mangaList,
                      ),
                      CategoryChip(
                        label: "Romance",
                        activeCategory: "All",
                        mangaList: mangaList,
                      ),
                      CategoryChip(
                        label: "Fantasy",
                        activeCategory: "All",
                        mangaList: mangaList,
                      ),
                      CategoryChip(
                        label: "Horror",
                        activeCategory: "All",
                        mangaList: mangaList,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Manga Cards
                Expanded(
                  child: loading
                      ? const Center(child: CircularProgressIndicator())
                      : filteredMangaList.isEmpty
                      ? const Center(
                          child: Text(
                            'No manga found',
                            style: TextStyle(color: Colors.white),
                          ),
                        )
                      : GridView.builder(
                          itemCount: filteredMangaList.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 0.65,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),
                          itemBuilder: (context, index) {
                            final manga = filteredMangaList[index];
                            return GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        MangaDetailsScreen(manga: manga),
                                  ),
                                );
                              },
                              child: MangaCard(manga: manga),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CategoryChip extends StatelessWidget {
  final String label;
  final String activeCategory;
  final List<Manga> mangaList;

  const CategoryChip({
    super.key,
    required this.label,
    required this.activeCategory,
    required this.mangaList,
  });

  bool get isActive => label == activeCategory;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () {
          if (label == activeCategory) return;

          if (label == "All") {
            Navigator.popUntil(context, (route) => route.isFirst);
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    CategoryScreen(category: label, allManga: mangaList),
              ),
            );
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? Colors.deepPurple : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.deepPurple, width: 1.5),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isActive ? Colors.white : Colors.deepPurple,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class MangaCard extends StatelessWidget {
  final Manga manga;
  const MangaCard({super.key, required this.manga});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.grey[900],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Colors.deepPurpleAccent, width: 1),
      ),
      elevation: 7,
      shadowColor: const Color.fromARGB(255, 134, 91, 255),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: Image.asset(
                manga.imagePath,
                fit: BoxFit.cover,
                width: double.infinity,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              manga.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              "\Tk ${manga.price}",
              style: const TextStyle(color: Colors.deepPurpleAccent),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
