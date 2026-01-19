import 'package:flutter/material.dart';
import 'core/services/auth_service.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/bottom_nav_bar.dart';
import 'features/auth/phone_auth_page.dart';
import 'features/auth/profile_page.dart';
import 'features/chat/chat_list_page.dart';
import 'features/home/home_page.dart';
import 'features/post_ad/post_ad_flow.dart';

class VaraNibenApp extends StatelessWidget {
  const VaraNibenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ভাড়া নিবেন',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildBody(),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Check if user is logged in
          if (!AuthService.instance.isLoggedIn) {
            // Show login prompt
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('বিজ্ঞাপন দিতে প্রথমে লগইন করুন'),
              ),
            );
            setState(() => _currentIndex = 3); // Go to profile/login
            return;
          }
          // Navigate to post ad flow
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PostAdFlow()),
          );
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return const HomePage();
      case 1:
        return const _PlaceholderPage(title: 'সার্চ');
      case 2:
        return const _ChatWrapper();
      case 3:
        return const _AuthWrapper();
      default:
        return const HomePage();
    }
  }
}

// Wrapper to show profile or auth page based on login state
class _AuthWrapper extends StatelessWidget {
  const _AuthWrapper();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AuthService.instance,
      builder: (context, _) {
        if (AuthService.instance.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (AuthService.instance.isLoggedIn) {
          return ProfilePage(user: AuthService.instance.currentUser!);
        }

        return const PhoneAuthPage();
      },
    );
  }
}

// Wrapper to show chat list or login prompt
class _ChatWrapper extends StatelessWidget {
  const _ChatWrapper();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AuthService.instance,
      builder: (context, _) {
        if (AuthService.instance.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (AuthService.instance.isLoggedIn) {
          return const ChatListPage();
        }

        // Show login prompt for chat
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('মেসেজ'),
            backgroundColor: AppColors.primary,
          ),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.chat_bubble_outline, size: 80, color: AppColors.border),
                const SizedBox(height: 16),
                const Text('চ্যাট দেখতে লগইন করুন'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PhoneAuthPage()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('লগইন করুন'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// Temporary placeholder for other pages
class _PlaceholderPage extends StatelessWidget {
  final String title;

  const _PlaceholderPage({required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: AppColors.primary,
      ),
      body: Center(
        child: Text(title),
      ),
    );
  }
}
