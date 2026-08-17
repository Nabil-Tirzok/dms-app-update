import 'package:dms_app/models/auth_info.dart';
import 'package:dms_app/models/nav_iteam.dart';
import 'package:dms_app/pages/dashboard/dealer_dashboard.dart';
import 'package:dms_app/pages/dashboard/mechanic_dashboard.dart';
import 'package:dms_app/pages/dashboard/sr_dashboard.dart';
import 'package:dms_app/pages/order/sale_order_list.dart';
import 'package:dms_app/pages/partner_inventory/sr_stock_list.dart';
import 'package:dms_app/pages/partners/partner_list.dart';
import 'package:dms_app/pages/reward/reward_home.dart';
import 'package:dms_app/pages/settings/settings.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/widgets/app_navigationbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MainApplayout extends ConsumerStatefulWidget {
  final int initialIndex;
  const MainApplayout({super.key, this.initialIndex = 0});

  @override
  ConsumerState<MainApplayout> createState() => _MainApplayoutState();
}

class _MainApplayoutState extends ConsumerState<MainApplayout> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    AuthInfo authInfo = ref.watch(authProvider);
    ThemeData themeData = Theme.of(context);
    final Size screenSize = MediaQuery.of(context).size;
    final heightRatio = screenSize.height / Constants.baseScreenHeight;

    final Map<UserRole, List<NavBarItem>> navItems = {
      UserRole.sr: [
        NavBarItem(
          icon: Icons.home_outlined,
          title: "Home",
          selectedColor: themeData.colorScheme.onTertiaryContainer,
          unselectedColor: Colors.grey.withAlpha((255 * 0.5).round()),
          page: SrDashboard(),
        ),
        NavBarItem(
          icon: Icons.inventory_2_outlined,
          title: "Orders",
          selectedColor: themeData.colorScheme.onTertiaryContainer,
          unselectedColor: Colors.grey.withAlpha((255 * 0.5).round()),
          page: SaleOrderList(),
        ),
        NavBarItem(
          icon: Icons.groups_2,
          title: "Partners",
          selectedColor: themeData.colorScheme.onTertiaryContainer,
          unselectedColor: Colors.grey.withAlpha((255 * 0.5).round()),
          page: PartnerList(),
        ),
        NavBarItem(
          icon: Icons.insert_chart_outlined_outlined,
          title: "Stocks",
          selectedColor: themeData.colorScheme.onTertiaryContainer,
          unselectedColor: Colors.grey.withAlpha((255 * 0.5).round()),
          page: SrInventory(showBackButton: false),
        ),
        NavBarItem(
          icon: Icons.settings,
          title: "Settings",
          selectedColor: themeData.colorScheme.onTertiaryContainer,
          unselectedColor: Colors.grey.withAlpha((255 * 0.5).round()),
          page: Settings(),
        ),
      ],
      UserRole.dealer: [
        NavBarItem(
          icon: Icons.home_outlined,
          title: "Home",
          selectedColor: themeData.colorScheme.onTertiaryContainer,
          unselectedColor: Colors.grey.withAlpha((255 * 0.5).round()),
          page: DealerDashboard(),
        ),
        NavBarItem(
          icon: Icons.account_balance_wallet,
          title: "Wallet",
          selectedColor: themeData.colorScheme.onTertiaryContainer,
          unselectedColor: Colors.grey.withAlpha((255 * 0.5).round()),
          page: RewardHome(),
        ),
        NavBarItem(
          icon: Icons.settings,
          title: "Settings",
          selectedColor: themeData.colorScheme.onTertiaryContainer,
          unselectedColor: Colors.grey.withAlpha((255 * 0.5).round()),
          page: Settings(),
        ),
      ],
      UserRole.retailer: [
        NavBarItem(
          icon: Icons.home_outlined,
          title: "Home",
          selectedColor: themeData.colorScheme.onTertiaryContainer,
          unselectedColor: Colors.grey.withAlpha((255 * 0.5).round()),
          page: DealerDashboard(),
        ),
        NavBarItem(
          icon: Icons.account_balance_wallet,
          title: "Wallet",
          selectedColor: themeData.colorScheme.onTertiaryContainer,
          unselectedColor: Colors.grey.withAlpha((255 * 0.5).round()),
          page: RewardHome(),
        ),
        NavBarItem(
          icon: Icons.settings,
          title: "Settings",
          selectedColor: themeData.colorScheme.onTertiaryContainer,
          unselectedColor: Colors.grey.withAlpha((255 * 0.5).round()),
          page: Settings(),
        ),
      ],
      UserRole.mechanic: [
        NavBarItem(
          icon: Icons.home_outlined,
          title: "Home",
          selectedColor: themeData.colorScheme.onTertiaryContainer,
          unselectedColor: Colors.grey.withAlpha((255 * 0.5).round()),
          page: MechaDashboard(),
        ),
        NavBarItem(
          icon: Icons.account_balance_wallet,
          title: "Wallet",
          selectedColor: themeData.colorScheme.onTertiaryContainer,
          unselectedColor: Colors.grey.withAlpha((255 * 0.5).round()),
          page: RewardHome(),
        ),
        NavBarItem(
          icon: Icons.settings,
          title: "Settings",
          selectedColor: themeData.colorScheme.onTertiaryContainer,
          unselectedColor: Colors.grey.withAlpha((255 * 0.5).round()),
          page: Settings(),
        ),
      ],
    };
    if (authInfo.appRole == null) {
      return const SizedBox();
    }
    List<NavBarItem> navBarItems = navItems[authInfo.appRole]!;
    return Scaffold(
      backgroundColor: themeData.colorScheme.surface,
      body: navBarItems[_selectedIndex].page,
      bottomNavigationBar: SafeArea(
        top: false,
        child: CrystalNavigationBar(
          currentIndex: _selectedIndex,
          items: navBarItems,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          backgroundColor: themeData.colorScheme.onPrimary,
          indicatorColor: themeData.colorScheme.secondaryContainer,
          borderRadius: 0,
          fontSize: 10,
          height: heightRatio * 80,
        ),
      ),
    );
  }
}
