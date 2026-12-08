import 'package:flutter/material.dart';

import '../ui/achievements/widgets/achievement_banner.dart';
import '../ui/shared/status_app_bar.dart';
import '../ui/shared/status_bar_view_model.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.statusBarViewModel,
    required this.petsTab,
    required this.shopTab,
    required this.expeditionsTab,
    required this.achievementsTab,
    required this.walletScreenBuilder,
  });

  final StatusBarViewModel statusBarViewModel;
  final Widget petsTab;
  final Widget shopTab;
  final Widget expeditionsTab;
  final Widget achievementsTab;
  final WidgetBuilder walletScreenBuilder;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;
  final Set<int> _visitedTabs = {0};

  static const _tabTitles = [
    'Peliharaan',
    'Toko',
    'Ekspedisi',
    'Pencapaian',
  ];

  void _openWallet() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: widget.walletScreenBuilder,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      widget.petsTab,
      widget.shopTab,
      widget.expeditionsTab,
      widget.achievementsTab,
    ];

    return Scaffold(
      appBar: StatusAppBar(
        viewModel: widget.statusBarViewModel,
        title: _tabTitles[_currentIndex],
        onWalletTap: _openWallet,
      ),
      body: Column(
        children: [
          _AchievementBannerSlot(viewModel: widget.statusBarViewModel),
          Expanded(
            child: IndexedStack(
              index: _currentIndex,
              children: [
                for (var i = 0; i < tabs.length; i++)
                  _visitedTabs.contains(i) ? tabs[i] : const SizedBox.shrink(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
            _visitedTabs.add(index);
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.pets_outlined),
            selectedIcon: Icon(Icons.pets),
            label: 'Pets',
          ),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Shop',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Expeditions',
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events),
            label: 'Achievements',
          ),
        ],
      ),
    );
  }
}

class _AchievementBannerSlot extends StatelessWidget {
  const _AchievementBannerSlot({required this.viewModel});

  final StatusBarViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final unlocked = viewModel.latestUnlocked;
        if (unlocked == null) {
          return const SizedBox.shrink();
        }
        return AchievementBanner(
          achievement: unlocked,
          onDismiss: viewModel.dismissAchievementBanner,
        );
      },
    );
  }
}
