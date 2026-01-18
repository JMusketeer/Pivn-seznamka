import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../application/auth/auth_bloc.dart';
import '../application/user/user_event.dart';
import '../core/di/injection.dart';
import 'user/screens/profile_screen.dart';
import 'user/screens/placeholder_screen.dart';
import 'home/screens/home_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final int initialIndex;

  const MainNavigationScreen({super.key, this.initialIndex = 1});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          const PlaceholderScreen(),
          const HomeScreen(),
          BlocProvider.value(
            value: context.read<AuthBloc>(),
            child: BlocProvider(
              create: (context) => Injection.userBloc
                ..add(LoadCurrentUserRequested())
                ..add(LoadGendersRequested()),
              child: const ProfileScreen(),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildCustomNavBar(context),
    );
  }

  Widget _buildCustomNavBar(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(left: 24, right: 24, bottom: 32),
      height: 64,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        color: colorScheme.primaryContainer.withAlpha(242),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(25),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildNavItem(
            context,
            index: 0,
            icon: Icons.view_list_rounded,
            label: 'Requests',
          ),
          _buildNavItem(
            context,
            index: 1,
            icon: Icons.sports_bar_rounded,
            label: 'Home',
            isCenter: true,
          ),
          _buildNavItem(
            context,
            index: 2,
            icon: Icons.person_rounded,
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required int index,
    required IconData icon,
    required String label,
    bool isCenter = false,
  }) {
    final isSelected = _currentIndex == index;
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(
          horizontal: isSelected ? 20 : 16,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: isSelected
              ? colorScheme.primary.withAlpha(38)
              : Colors.transparent,
        ),
        child: Icon(
          icon,
          size: isCenter ? 32 : 28,
          color: isSelected
              ? colorScheme.secondary
              : colorScheme.tertiary.withAlpha(128),
        ),
      ),
    );
  }
}
