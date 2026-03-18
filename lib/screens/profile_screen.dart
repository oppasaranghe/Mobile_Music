import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../providers/auth_provider.dart';
import '../providers/song_provider.dart';
import 'settings_screen.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final auth = Provider.of<AuthProvider>(context);
    final songProvider = Provider.of<SongProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 32, // account for padding
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      const Text("Profile", style: AppStyles.heading),

                      const SizedBox(height: 24),

                      // Avatar + username
                      Center(
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 50,
                              backgroundColor: AppColors.surfaceLight,
                              child: Text(
                                (auth.currentUser?.username ?? "U")
                                    .substring(0, 1)
                                    .toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 40,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              auth.currentUser?.username ?? "User",
                              style: AppStyles.title,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              auth.isAdmin ? "Admin" : "User",
                              style: AppStyles.bodySecondary,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Stats
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _StatCard(
                            icon: Icons.music_note,
                            value: "${songProvider.songs.length}",
                            label: "Songs",
                          ),
                          _StatCard(
                            icon: Icons.album,
                            value: "${songProvider.songs.map((s) => s.artist).toSet().length}",
                            label: "Artists",
                          ),
                        ],
                      ),

                      const SizedBox(height: 32),

                      // Menu items
                      _MenuTile(
                        icon: Icons.settings,
                        title: "Settings",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const SettingsScreen()),
                          );
                        },
                      ),

                      _MenuTile(
                        icon: Icons.info_outline,
                        title: "About",
                        onTap: () {
                          showAboutDialog(
                            context: context,
                            applicationName: "Music App",
                            applicationVersion: "1.0.0",
                            children: [
                              const Text("A Spotify-style music player app."),
                            ],
                          );
                        },
                      ),

                      const Spacer(),

                      // Logout button
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          style: AppStyles.secondaryButton,
                          icon: const Icon(Icons.logout),
                          label: const Text("Logout"),
                          onPressed: () {
                            auth.logout();
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(builder: (_) => const LoginScreen()),
                              (route) => false,
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(16),
      decoration: AppStyles.cardDecorationLight,
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: 28),
          const SizedBox(height: 8),
          Text(value, style: AppStyles.title),
          Text(label, style: AppStyles.caption),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.textSecondary),
      title: Text(title, style: AppStyles.body),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textHint),
      onTap: onTap,
    );
  }
}
