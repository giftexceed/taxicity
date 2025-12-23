import 'package:taxicity/services/helper.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/ui/history/trip_history.dart';
import 'package:taxicity/ui/main_screen/screens/main_screen.dart';
import 'package:taxicity/ui/profile_screen/profile_screen.dart';
import 'package:taxicity/ui/wallet_screen/wallet_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class BottomNav extends StatefulWidget {
  static const String id = "home";
  final bool? isProfile;
  final bool? isWallet;
  final bool? isHistory;
  const BottomNav({super.key, this.isWallet, this.isHistory, this.isProfile});

  @override
  State<BottomNav> createState() => _BottomNavState();
}

class _BottomNavState extends State<BottomNav> {
  bool isLoading = true;
  bool isFavorite = true;
  bool popup = false;
  String message = "";
  String name = "";
  String email = '';
  String uid = "";
  String accountNumber = '';
  String phoneNumber = '';
  bool firebasecollectionpopup = false;
  int currentIndex = 0;
  bool isExpanded = false;
  bool isPlayerExpanded = false;
  int _selectedIndex = 0;
  List pages = [];
  List<dynamic> musicList = [];
  String source = "";
  bool showBottomNavigationBar = false;

  void onTapNav(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  void initState() {
    super.initState();
    // PushNotifications().init();
    Future.delayed(const Duration(seconds: 8), () {});
    if (widget.isWallet == true) onTapNav(1);
    if (widget.isProfile == true) onTapNav(2);

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      setState(() {
        uid = user.uid;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    var size = Globals.size(context);

    Widget mainPage = const MainScreen();
    Widget history = const TripHistoryPage();
    Widget wallet = const WalletPage();
    Widget profile = const ProfileScreen();

    pages.insert(0, mainPage);
    pages.insert(1, history);
    pages.insert(2, wallet);
    pages.insert(3, profile);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (isExpanded == true) {
          setState(() {
            isExpanded = false;
          });
        } else {
          if (_selectedIndex != 0) {
            setState(() {
              _selectedIndex = 0;
            });
          } else {
            SystemNavigator.pop();
          }
        }
      },
      child: Scaffold(
        body: Stack(children: [pages[_selectedIndex]]),
        bottomNavigationBar: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            selectedItemColor: Colors.white,
            unselectedItemColor: Colors.white.withValues(alpha: .5),
            selectedFontSize: 10,
            unselectedFontSize: 10,
            currentIndex: _selectedIndex,
            onTap: onTapNav,
            backgroundColor: AppColors.primary,
            items: [
              BottomNavigationBarItem(
                activeIcon: ImageIcon(
                  const AssetImage("assets/icons/home.png"),
                  size: size.height * 0.035,
                ),
                icon: ImageIcon(
                  const AssetImage("assets/icons/home.png"),
                  size: size.height * 0.035,
                ),
                label: '',
              ),
              BottomNavigationBarItem(
                activeIcon: ImageIcon(
                  const AssetImage("assets/icons/bookings.png"),
                  size: size.height * 0.035,
                ),
                icon: Stack(
                  children: [
                    ImageIcon(
                      const AssetImage("assets/icons/bookings.png"),
                      size: size.height * 0.035,
                    ),
                  ],
                ),
                label: "",
              ),
              BottomNavigationBarItem(
                activeIcon: ImageIcon(
                  const AssetImage("assets/icons/wallet.png"),
                  size: size.height * 0.035,
                ),
                icon: ImageIcon(
                  const AssetImage("assets/icons/wallet.png"),
                  size: size.height * 0.035,
                ),
                label: '',
              ),
              BottomNavigationBarItem(
                activeIcon: ImageIcon(
                  const AssetImage("assets/icons/profile.png"),
                  size: size.height * 0.035,
                ),
                icon: ImageIcon(
                  const AssetImage("assets/icons/profile.png"),
                  size: size.height * 0.035,
                ),
                label: '',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
