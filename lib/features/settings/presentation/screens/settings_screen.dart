import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/storage/local_storage.dart';
import '../../../../../core/di/injection_container.dart';
import '../../../../../core/theme/app_colors.dart';
import '../bloc/theme_bloc.dart';
import '../bloc/theme_event.dart';
import '../bloc/theme_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) {
          return ListView(
            children: [
              // ─── Appearance ─────────────────────────────────────────────
              _SectionHeader(title: 'Appearance'),

              _SettingsTile(
                icon: Icons.palette_outlined,
                iconColor: AppColors.primary,
                title: 'Theme',
                subtitle: _themeName(themeState.themeMode),
                trailing: DropdownButton<ThemeMode>(
                  value: themeState.themeMode,
                  underline: const SizedBox.shrink(),
                  items: const [
                    DropdownMenuItem(
                      value: ThemeMode.system,
                      child: Text('System'),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.light,
                      child: Text('Light'),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.dark,
                      child: Text('Dark'),
                    ),
                  ],
                  onChanged: (mode) {
                    if (mode != null) {
                      context
                          .read<ThemeBloc>()
                          .add(ThemeChanged(themeMode: mode));
                    }
                  },
                ),
              ),

              // Dark mode quick toggle
              _SettingsTile(
                icon: themeState.isDark
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded,
                iconColor: themeState.isDark
                    ? Colors.indigo
                    : Colors.orange,
                title: 'Dark Mode',
                subtitle: themeState.isDark ? 'On' : 'Off',
                trailing: Switch(
                  value: themeState.isDark,
                  onChanged: (val) {
                    context.read<ThemeBloc>().add(
                          ThemeChanged(
                            themeMode: val
                                ? ThemeMode.dark
                                : ThemeMode.light,
                          ),
                        );
                  },
                ),
              ),

              const Divider(),

              // ─── Storage ────────────────────────────────────────────────
              _SectionHeader(title: 'Storage'),

              _SettingsTile(
                icon: Icons.cleaning_services_outlined,
                iconColor: Colors.orange,
                title: 'Clear Cache',
                subtitle: 'Remove cached articles',
                onTap: () => _showClearCacheDialog(context),
              ),

              _SettingsTile(
                icon: Icons.history_outlined,
                iconColor: Colors.blueGrey,
                title: 'Clear Recent Searches',
                subtitle: 'Remove search history',
                onTap: () async {
                  await sl<LocalStorage>()
                      .remove(AppConstants.recentSearchesKey);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Search history cleared'),
                      ),
                    );
                  }
                },
              ),

              const Divider(),

              // ─── About ──────────────────────────────────────────────────
              _SectionHeader(title: 'About'),

              _SettingsTile(
                icon: Icons.info_outline_rounded,
                iconColor: AppColors.primary,
                title: 'App Version',
                subtitle: '1.0.0',
              ),

              _SettingsTile(
                icon: Icons.newspaper_rounded,
                iconColor: Colors.green,
                title: 'Data Source',
                subtitle: 'Powered by NewsAPI.org',
              ),

              _SettingsTile(
                icon: Icons.code_rounded,
                iconColor: Colors.purple,
                title: 'Architecture',
                subtitle: 'Clean Architecture + BLoC',
              ),

              const SizedBox(height: 40),

              // ─── Logout ──────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: OutlinedButton.icon(
                  onPressed: () => _showLogoutDialog(context),
                  icon: const Icon(Icons.logout, color: Colors.red),
                  label: const Text(
                    'Logout',
                    style: TextStyle(color: Colors.red),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }

  String _themeName(ThemeMode mode) => switch (mode) {
        ThemeMode.dark   => 'Dark',
        ThemeMode.light  => 'Light',
        ThemeMode.system => 'System default',
      };

  void _showClearCacheDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Clear Cache'),
        content: const Text(
          'This will remove all cached articles. You need internet to reload them.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              await sl<LocalStorage>()
                  .remove(AppConstants.cachedArticlesKey);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Cache cleared')),
                );
              }
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (_) => false,
              );
              sl<LocalStorage>().remove(AppConstants.authTokenKey);
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}

// ─── Helper Widgets ───────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.grey[500],
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 12, color: Colors.grey[500]),
      ),
      trailing: trailing ??
          (onTap != null
              ? const Icon(Icons.chevron_right, color: Colors.grey)
              : null),
      onTap: onTap,
    );
  }
}