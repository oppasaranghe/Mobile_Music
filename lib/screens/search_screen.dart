import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import 'category_songs_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {

  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const Text("Search", style: AppStyles.heading),

              const SizedBox(height: 16),

              TextField(
                controller: _searchController,
                style: const TextStyle(color: Colors.white),
                decoration: AppStyles.inputDecoration(
                  "What do you want to listen to?",
                  icon: Icons.search,
                ),
              ),

              const SizedBox(height: 24),

              const Text("Browse all", style: AppStyles.title),

              const SizedBox(height: 16),

              // Categories grid placeholder
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.8,
                  children: [
                    _buildCategoryCard(context, "Pop", const Color(0xFFE13300)),
                    _buildCategoryCard(context, "Hip-Hop", const Color(0xFFBA5D07)),
                    _buildCategoryCard(context, "Rock", const Color(0xFF608108)),
                    _buildCategoryCard(context, "R&B", const Color(0xFFE8115B)),
                    _buildCategoryCard(context, "Jazz", const Color(0xFF477D95)),
                    _buildCategoryCard(context, "Electronic", const Color(0xFF8C67AB)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryCard(BuildContext context, String title, Color color) {
    return _CategoryCard(
      title: title,
      color: color,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CategorySongsScreen(genre: title, color: color),
          ),
        );
      },
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final String title;
  final Color color;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.title,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.all(12),
        child: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
