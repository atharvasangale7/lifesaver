import 'package:flutter/material.dart';

// ✅ Import all pages correctly
import 'AddToCart.dart';
import 'Order.dart';
import 'wallet.dart';
import 'Profile.dart';
import 'home.dart';
import 'helpPage.dart';

class Bottomnav extends StatefulWidget {
  const Bottomnav({super.key});

  @override
  State<Bottomnav> createState() => _BottomnavState();
}

class _BottomnavState extends State<Bottomnav> {
  int currentTabIndex = 0;

  late List<Widget> pages;
  late Widget currentPage;

  // Page instances
  late HomePage homepage;
  late OrderPage order;
  late WalletApp wallet;
  late ProfilePage profile;
  late AddToCart addtocart;

  @override
  void initState() {
    super.initState();

    // Initialize pages
    homepage = HomePage();
    order = OrderPage();
    wallet = WalletApp();
    addtocart = AddToCart();
    profile = ProfilePage();

    pages = [homepage, order, wallet, addtocart, profile];
    currentPage = homepage;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // 📌 Side Navigation Rail
          NavigationRail(
            backgroundColor: const Color(0xFF6A5AE0),
            selectedIndex: currentTabIndex,
            onDestinationSelected: (index) {
              setState(() {
                currentTabIndex = index;
                currentPage = pages[index];
              });
            },
            labelType: NavigationRailLabelType.all,
            selectedIconTheme:
            const IconThemeData(color: Colors.white, size: 30),
            unselectedIconTheme: const IconThemeData(color: Colors.white70),
            selectedLabelTextStyle: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold),
            unselectedLabelTextStyle: const TextStyle(color: Colors.white70),
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.home_outlined),
                label: Text("Home"),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.shopping_bag_outlined),
                label: Text("Orders"),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.wallet_outlined),
                label: Text("Wallet"),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.shopping_cart),
                label: Text("Cart"),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.person_outlined),
                label: Text("Profile"),
              ),
            ],
          ),

          // 📌 Main Page Area
          Expanded(
            child: Container(
              color: const Color(0xFFE4E0F5),
              child: currentPage,
            ),
          ),
        ],
      ),
    );
  }
}
