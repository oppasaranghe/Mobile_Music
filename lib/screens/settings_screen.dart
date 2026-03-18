import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../providers/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: Colors.white,
        title: const Text("Settings"),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          // Theme toggle
          Container(
            decoration: AppStyles.cardDecorationLight,
            child: SwitchListTile(
              title: const Text("Dark Mode", style: AppStyles.body),
              subtitle: const Text(
                "Toggle dark/light theme",
                style: AppStyles.caption,
              ),
              secondary: const Icon(Icons.dark_mode, color: AppColors.primary),
              value: themeProvider.isDarkMode,
              activeColor: AppColors.primary,
              onChanged: (value) {
                themeProvider.toggleTheme(value);
              },
            ),
          ),

          const SizedBox(height: 12),

          // Audio quality
          Container(
            decoration: AppStyles.cardDecorationLight,
            child: const ListTile(
              leading: Icon(Icons.high_quality, color: AppColors.primary),
              title: Text("Audio Quality", style: AppStyles.body),
              subtitle: Text("High", style: AppStyles.caption),
              trailing: Icon(Icons.chevron_right, color: AppColors.textHint),
            ),
          ),

          const SizedBox(height: 12),

          // Storage
          Container(
            decoration: AppStyles.cardDecorationLight,
            child: const ListTile(
              leading: Icon(Icons.storage, color: AppColors.primary),
              title: Text("Storage", style: AppStyles.body),
              subtitle: Text("Manage downloaded songs", style: AppStyles.caption),
              trailing: Icon(Icons.chevron_right, color: AppColors.textHint),
            ),
          ),

          const SizedBox(height: 24),

          // App version
          const Center(
            child: Text("Music App v1.0.0", style: AppStyles.caption),
          ),
        ],
      ),
    );
  }
}