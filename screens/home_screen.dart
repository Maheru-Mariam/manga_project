import 'package:flutter/material.dart';
import 'package:manga_project/models/manga.dart';
import 'package:manga_project/screens/category_screen.dart';
import 'manga_details_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static final List<Manga> mangaList = [
    Manga(
      title: "The Apothecary Diaries",
      author: "Natsu Hyuga",
      imagePath: "assets/images/apothecary.jpg",
      price: 8.79,
      rating: 4.7,
      description:
          "A sharp-minded girl solves mysteries in the imperial court.",
      category: "Fantasy",
    ),

    Manga(
      title: "Frieren: Beyond Journey's End",
      author: "Kanehito Yamada",
      imagePath: "assets/images/friren.png",
      price: 9.29,
      rating: 4.8,
      description: "An elf mage reflects on time, loss, and friendships.",
      category: "Fantasy",
    ),

    Manga(
      title: "Your Name",
      author: "Makoto Shinkai",
      imagePath: "assets/images/yourName.jpg",
      price: 9.59,
      rating: 4.8,
      description:
          "Two strangers connected by fate, time, and an unforgettable promise.",
      category: "Romance",
    ),
    Manga(
      title: "Attack on Titan",
      author: "Hajime Isayama",
      imagePath: "assets/images/attackOnTitan.png",
      price: 12.99,
      rating: 4.8,
      description: "Humanity fights against titans.",
      category: "Action",
    ),
    Manga(
      title: "Naruto",
      author: "Masashi Kishimoto",
      imagePath: "assets/images/manga2.webp",
      price: 9.99,
      rating: 4.7,
      description:
          "A young ninja with a sealed beast strives to become Hokage.",
      category: "Action",
    ),

    Manga(
      title: "Black Clover",
      author: "Yuki Tabata",
      imagePath: "assets/images/manga3.jpg",
      price: 8.99,
      rating: 4.6,
      description: "A magicless boy aims to become the Wizard King.",
      category: "Fantasy",
    ),
    Manga(
      title: "Sakamoto Days",
      author: "Yuto Suzuki",
      imagePath: "assets/images/sakamoto.jpg",
      price: 8.99,
      rating: 4.6,
      description: "A legendary hitman retires for love—but trouble follows.",
      category: "Action",
    ),

    Manga(
      title: "One Piece",
      author: "Eiichiro Oda",
      imagePath: "assets/images/One_Piece,_Volume_1.jpg",
      price: 10.99,
      rating: 4.9,
      description: "Pirates, dreams, and adventure in search of the One Piece.",
      category: "Fantasy",
    ),

    Manga(
      title: "Demon Slayer",
      author: "Koyoharu Gotouge",
      imagePath: "assets/images/demonSlayer.jpg",
      price: 9.49,
      rating: 4.8,
      description: "A boy fights demons to save his sister and humanity.",
      category: "Horror",
    ),

    Manga(
      title: "Death Note",
      author: "Tsugumi Ohba",
      imagePath: "assets/images/deathNote.jpg",
      price: 8.49,
      rating: 4.9,
      description: "A notebook grants power over life and death.",
      category: "Horror",
    ),

    Manga(
      title: "Yona of the Dawn",
      author: "Mizuho Kusanagi",
      imagePath: "assets/images/yona of the dawn.png",
      price: 7.99,
      rating: 4.5,
      description:
          "A princess transforms into a warrior to reclaim her kingdom.",
      category: "Romance",
    ),

    Manga(
      title: "Vinland Saga",
      author: "Makoto Yukimura",
      imagePath: "assets/images/vinland.webp",
      price: 10.49,
      rating: 4.9,
      description: "A powerful Viking tale of revenge, war, and peace.",
      category: "Action",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Make entire scaffold background black
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.fromARGB(255, 70, 6, 159), // vibrant purple at very top
                Color(0xFF2A002A), // dark purple below
                Colors.black, // fades smoothly to black
              ],
              stops: [0, 0.1, 0.25], // gradient now spreads over top 25%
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
                    color: Colors.white, // white text on dark background
                  ),
                ),
                const SizedBox(height: 16),

                // Search Bar
                TextField(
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
                  child: GridView.builder(
                    itemCount: mangaList.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.65,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                    itemBuilder: (context, index) {
                      final manga = mangaList[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MangaDetailsScreen(manga: manga),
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
      elevation: 7, // adds shadow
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
              "\$${manga.price}",
              style: const TextStyle(color: Colors.deepPurpleAccent),
            ),
          ),

          const SizedBox(height: 8), //  gap below price
        ],
      ),
    );
  }
}
