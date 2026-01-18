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
          // Index 0: Group/Placeholder (left icon)
          const PlaceholderScreen(),
          // Index 1: Home (center - beer icon)
          const HomeScreen(),
          // Index 2: Profile (right icon)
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
      height: 70,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Main navbar background - elongated pill
          Container(
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              color: colorScheme.secondaryContainer,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(40),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Left: Group management icon (multiple people)
                _buildNavItem(context, index: 0, icon: Icons.people_rounded),
                // Center space for the elevated home button
                const SizedBox(width: 80),
                // Right: Profile icon (single person)
                _buildNavItem(context, index: 2, icon: Icons.person_rounded),
              ],
            ),
          ),
          // Center: Elevated Home button (beer icon)
          Positioned(
            top: -5,
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _currentIndex = 1;
                });
              },
              child: Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _currentIndex == 1
                      ? colorScheme.primaryContainer
                      : colorScheme.secondaryContainer,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(30),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    Icons.sports_bar_rounded,
                    size: 32,
                    color: _currentIndex == 1
                        ? colorScheme.tertiary
                        : colorScheme.tertiary.withAlpha(128),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required int index,
    required IconData icon,
  }) {
    final isSelected = _currentIndex == index;
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Icon(
          icon,
          size: 28,
          color: isSelected
              ? colorScheme.tertiary
              : colorScheme.tertiary.withAlpha(128),
        ),
      ),
    );
  }
}
