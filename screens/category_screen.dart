import 'package:flutter/material.dart';
import 'package:manga_project/models/manga.dart';
import 'manga_details_screen.dart';
import 'home_screen.dart';

class CategoryScreen extends StatelessWidget {
  final String category;
  final List<Manga> allManga;

  const CategoryScreen({
    super.key,
    required this.category,
    required this.allManga,
  });

  @override
  Widget build(BuildContext context) {
    final filteredManga = allManga
        .where((m) => m.category == category)
        .toList();

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category Chips
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    CategoryChip(
                      label: "All",
                      activeCategory: category,
                      mangaList: allManga,
                    ),
                    CategoryChip(
                      label: "Action",
                      activeCategory: category,
                      mangaList: allManga,
                    ),
                    CategoryChip(
                      label: "Romance",
                      activeCategory: category,
                      mangaList: allManga,
                    ),
                    CategoryChip(
                      label: "Fantasy",
                      activeCategory: category,
                      mangaList: allManga,
                    ),
                    CategoryChip(
                      label: "Horror",
                      activeCategory: category,
                      mangaList: allManga,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Manga Grid
              Expanded(
                child: filteredManga.isEmpty
                    ? const Center(
                        child: Text(
                          'No manga in this category',
                          style: TextStyle(color: Colors.white),
                        ),
                      )
                    : GridView.builder(
                        itemCount: filteredManga.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.65,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                        itemBuilder: (context, index) {
                          final manga = filteredManga[index];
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
    );
  }
}
