import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_strings.dart';
import '../../core/app_navigation.dart';
import '../../core/app_text_styles.dart';
import '../../core/formatters.dart';
import '../../models/profile.dart';
import '../../services/auth_service.dart';
import '../../services/place_service.dart';
import '../../services/profile_service.dart';
import '../../widgets/common.dart';
import '../auth/login_screen.dart';
import '../notifications/notifications_screen.dart';
import 'favorites_screen.dart';
import 'my_trips_screen.dart';

/// The Profile screen (tab 4).
///
///   YOUR ACCOUNT / Profile / settings
///   Navy card (avatar, name, email, explorer since, edit)
///   Stats: Trips · Favorites · Places visited
///   TRAVEL:       My trips, Favorites
///   PREFERENCES:  Language, Currency, Notifications
///   [Sign in to another account]
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ProfileService _service = ProfileService.instance;
  ProfileStats _stats = const ProfileStats();

  /// Labels shown in the picker. The database stores 'English' / 'Arabic'.
  static const List<String> _languages = ['English', 'العربية'];
  static const Map<String, String> _languageValues = {
    'English': 'English',
    'العربية': 'Arabic',
  };

  /// The stored value ('Arabic') -> the label shown in the app ('العربية').
  static String _languageLabel(String stored) {
    for (final entry in _languageValues.entries) {
      if (entry.value == stored) return entry.key;
    }
    return 'English';
  }

  @override
  void initState() {
    super.initState();
    _loadStats();
    // Reload the numbers every time the user opens this tab.
    AppNavigation.tab.addListener(_onTabChanged);
    PlaceService.instance.favoriteIds.addListener(_loadStats);
  }

  @override
  void dispose() {
    AppNavigation.tab.removeListener(_onTabChanged);
    PlaceService.instance.favoriteIds.removeListener(_loadStats);
    super.dispose();
  }

  void _onTabChanged() {
    if (AppNavigation.tab.value == AppNavigation.profileTab) _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final stats = await _service.fetchStats();
      if (mounted) setState(() => _stats = stats);
    } catch (_) {
      // keep the old numbers if offline
    }
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------
  Future<void> _open(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    _loadStats(); // the user may have changed something
  }

  Future<void> _editName(Profile profile) async {
    final controller = TextEditingController(text: profile.fullName);
    final String? newName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title:
            Text('Edit profile'.tr(context), style: AppTextStyles.sectionTitle),
        content: Container(
          decoration: BoxDecoration(
              color: AppColors.beige, borderRadius: BorderRadius.circular(14)),
          child: AppTextField(
            controller: controller,
            hint: 'Full name'.tr(context),
            icon: Icons.person_outline,
            fillColor: AppColors.beige,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'.tr(context),
                style: const TextStyle(color: AppColors.textGrey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: Text('Save'.tr(context),
                style: const TextStyle(
                    color: AppColors.navy, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
    if (newName != null && newName.trim().isNotEmpty) {
      await _service.updateName(newName);
      if (mounted) showMessage(context, 'Profile updated');
    }
  }

  Future<void> _pickLanguage(Profile profile) async {
    final String? label = await showOptionsSheet(context,
        title: 'Language'.tr(context),
        options: _languages,
        selected: _languageLabel(profile.language));
    // The sheet returns the label; the database only accepts English / Arabic.
    if (label != null) {
      await _service.updateLanguage(_languageValues[label]!);
    }
  }

  Future<void> _pickCurrency(Profile profile) async {
    final String? currency = await showOptionsSheet(
      context,
      title: 'Currency'.tr(context),
      options: Formatters.currencyNames.keys.toList(),
      subtitles: Formatters.currencyNames,
      selected: profile.currency,
    );
    if (currency != null) {
      await _service.updateCurrency(currency);
      if (mounted) showMessage(context, 'Prices are now shown in $currency');
    }
  }

  Future<void> _showSettings(Profile profile) async {
    final String? action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SheetHandle(),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.edit_outlined, color: AppColors.navy),
                title: Text('Edit profile'.tr(context),
                    style: AppTextStyles.itemTitle),
                onTap: () => Navigator.pop(context, 'edit'),
              ),
              ListTile(
                leading: const Icon(Icons.logout_rounded, color: AppColors.red),
                title: Text('Sign out'.tr(context),
                    style:
                        AppTextStyles.itemTitle.copyWith(color: AppColors.red)),
                onTap: () => Navigator.pop(context, 'signout'),
              ),
            ],
          ),
        ),
      ),
    );
    if (action == 'edit') _editName(profile);
    if (action == 'signout') _signOut();
  }

  /// Signs out and goes back to the login screen.
  Future<void> _signOut() async {
    await AuthService.instance.signOut();
    PlaceService.instance.clear();
    _service.clear();
    AppNavigation.tab.value = AppNavigation.homeTab;
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Profile?>(
      valueListenable: _service.profile,
      builder: (context, profile, _) {
        if (profile == null) return const LoadingView();
        return SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.only(top: 12, bottom: 24),
            children: [
              ScreenHeader(
                overline: 'Your account'.tr(context),
                title: 'Profile'.tr(context),
                trailing: CircleIconButton(
                    icon: Icons.tune, onTap: () => _showSettings(profile)),
              ),
              const SizedBox(height: 18),
              _buildProfileCard(profile),
              const SizedBox(height: 18),
              _buildStats(context),
              const SizedBox(height: 22),
              _buildSectionHeader('TRAVEL'.tr(context)),
              _ProfileRow(
                icon: Icons.map_outlined,
                title: 'My trips'.tr(context),
                subtitle: _stats.trips == 1
                    ? (AppStrings.text(context, '1 saved itinerary'))
                    : '${_stats.trips} saved itineraries',
                onTap: () => _open(const MyTripsScreen()),
              ),
              _ProfileRow(
                icon: Icons.favorite_border,
                title: 'Favorites'.tr(context),
                subtitle: _stats.favorites == 1
                    ? AppStrings.text(context, '1 saved place')
                    : '${_stats.favorites} saved places',
                onTap: () => _open(const FavoritesScreen()),
              ),
              const SizedBox(height: 22),
              _buildSectionHeader('PREFERENCES'.tr(context)),
              _ProfileRow(
                icon: Icons.translate,
                title: 'Language'.tr(context),
                subtitle: _languageLabel(profile.language),
                subtitleColor: const Color(0xFF6C8BB0),
                onTap: () => _pickLanguage(profile),
              ),
              _ProfileRow(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Currency'.tr(context),
                subtitle:
                    '${profile.currency} · ${Formatters.currencyNames[profile.currency] ?? ''}',
                onTap: () => _pickCurrency(profile),
              ),
              _ProfileRow(
                icon: Icons.notifications_none_rounded,
                title: 'Notifications'.tr(context),
                subtitle: profile.notificationsEnabled
                    ? 'Trips, offers & tips'.tr(context)
                    : 'Off'.tr(context),
                onTap: () => _open(const NotificationsScreen()),
              ),
              const SizedBox(height: 22),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SecondaryButton(
                    label: 'Sign in to another account'.tr(context),
                    onTap: _signOut),
              ),
              const SizedBox(height: 18),
              Center(
                  child: Text('Egypt Explorer · Version 1.0',
                      style: AppTextStyles.tiny)),
            ],
          ),
        );
      },
    );
  }

  /// Navy card with the gold initials avatar.
  Widget _buildProfileCard(Profile profile) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: AppColors.navy, borderRadius: BorderRadius.circular(18)),
        child: Row(
          children: [
            // Avatar + small camera badge
            SizedBox(
              width: 66,
              height: 66,
              child: Stack(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        color: AppColors.gold,
                        borderRadius: BorderRadius.circular(14)),
                    child: Text(Formatters.initials(profile.fullName),
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.navy)),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.navy, width: 1.5),
                      ),
                      child: const Icon(Icons.photo_camera_outlined,
                          size: 11, color: AppColors.textGrey),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      profile.fullName.isEmpty
                          ? 'Traveler'.tr(context)
                          : profile.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.white)),
                  const SizedBox(height: 4),
                  Text(profile.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFFC9D0D8))),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.auto_awesome,
                          size: 12, color: AppColors.gold),
                      const SizedBox(width: 4),
                      Text(
                          '${'Explorer since'.tr(context)} ${profile.createdAt.year}',
                          style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.gold)),
                    ],
                  ),
                ],
              ),
            ),
            CircleIconButton(
              icon: Icons.edit_outlined,
              background: const Color(0x22FFFFFF),
              iconColor: AppColors.white,
              onTap: () => _editName(profile),
            ),
          ],
        ),
      ),
    );
  }

  /// 3  |  8  |  14
  Widget _buildStats(BuildContext context) {
    Widget stat(int value, String label) => Expanded(
          child: Column(
            children: [
              Text('$value',
                  style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.navy)),
              const SizedBox(height: 4),
              Text(label, style: AppTextStyles.tiny),
            ],
          ),
        );
    Widget divider() =>
        Container(width: 1, height: 34, color: AppColors.border);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.only(bottom: 16),
        decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.border))),
        child: Row(
          children: [
            stat(_stats.trips, 'Trips'.tr(context)),
            divider(),
            stat(_stats.favorites, 'Favorites'),
            divider(),
            stat(_stats.placesVisited, 'Places visited'.tr(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
      child: Text(text, style: AppTextStyles.listHeader),
    );
  }
}

/// One row: beige icon tile | title + subtitle | >
class _ProfileRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color subtitleColor;
  final VoidCallback onTap;

  const _ProfileRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.subtitleColor = AppColors.textGrey,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Container(
          height: 64,
          decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border))),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                    color: AppColors.beige,
                    borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, size: 18, color: AppColors.navy),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.itemTitle),
                    const SizedBox(height: 3),
                    Text(subtitle,
                        style:
                            AppTextStyles.tiny.copyWith(color: subtitleColor)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right,
                  size: 20, color: AppColors.textGrey),
            ],
          ),
        ),
      ),
    );
  }
}
