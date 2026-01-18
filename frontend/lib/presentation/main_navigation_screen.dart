import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../application/auth/auth_bloc.dart';
import '../application/user/user_event.dart';
import '../application/group/group_history_event.dart';
import '../core/di/injection.dart';
import 'user/screens/profile_screen.dart';
import 'group/screens/past_groups_screen.dart';
import 'home/screens/home_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final int initialIndex;

  const MainNavigationScreen({super.key, this.initialIndex = 1});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen>
    with SingleTickerProviderStateMixin {
  late int _currentIndex;
  late AnimationController _animationController;
  late Animation<double> _pillAnimation;
  int _previousIndex = 1;

  // Pill positions for 3 icons (0 = left, 1 = center, 2 = right)
  // These represent the horizontal offset as a fraction of available space
  static const List<double> _iconPositions = [0.0, 0.5, 1.0];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _previousIndex = widget.initialIndex;

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _pillAnimation =
        Tween<double>(
          begin: _iconPositions[_currentIndex],
          end: _iconPositions[_currentIndex],
        ).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeInOut,
          ),
        );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onNavItemTapped(int index) {
    if (index == _currentIndex) return;

    _previousIndex = _currentIndex;
    setState(() {
      _currentIndex = index;
    });

    _pillAnimation =
        Tween<double>(
          begin: _iconPositions[_previousIndex],
          end: _iconPositions[index],
        ).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeInOut,
          ),
        );

    _animationController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          // Index 0: Past Groups (left icon)
          BlocProvider(
            create: (context) => Injection.groupHistoryBloc
              ..add(LoadGroupHistoryRequested()),
            child: const PastGroupsScreen(),
          ),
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
      bottomNavigationBar: _buildAnimatedNavBar(context),
    );
  }

  Widget _buildAnimatedNavBar(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(left: 24, right: 24, bottom: 32),
      height: 64,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Main navbar background
          Container(
            height: 64,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              color: colorScheme.secondaryContainer,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(30),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
          ),
          // Animated pill highlighter
          AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return _buildPillHighlighter(context, _pillAnimation.value);
            },
          ),
          // Icons row
          Positioned.fill(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildNavIcon(context, 0, Icons.people_rounded),
                _buildNavIcon(context, 1, Icons.sports_bar_rounded),
                _buildNavIcon(context, 2, Icons.person_rounded),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPillHighlighter(BuildContext context, double position) {
    final colorScheme = Theme.of(context).colorScheme;

    // Calculate pill dimensions
    const double pillWidth = 90;
    const double pillHeight = 74; // Slightly taller than navbar (64)

    // Calculate the actual screen width minus margins
    final screenWidth = MediaQuery.of(context).size.width;
    final actualNavWidth = screenWidth - 48; // 24 margin on each side

    // Calculate icon center positions
    // With spaceEvenly and 3 items of width 60px each:
    // Space = (W - 3*60) / 4, so icon centers are at:
    // First: (W - 60) / 4, Second: W / 2, Third: (3W + 60) / 4
    const double iconWidth = 60;
    final iconCenters = [
      (actualNavWidth - iconWidth) / 4,
      actualNavWidth / 2,
      (3 * actualNavWidth + iconWidth) / 4,
    ];

    // Interpolate between icon centers based on animation position
    double pillCenterX;
    if (position <= 0.5) {
      // Between left (0) and center (0.5)
      final t = position / 0.5;
      pillCenterX = iconCenters[0] + (iconCenters[1] - iconCenters[0]) * t;
    } else {
      // Between center (0.5) and right (1.0)
      final t = (position - 0.5) / 0.5;
      pillCenterX = iconCenters[1] + (iconCenters[2] - iconCenters[1]) * t;
    }

    final pillLeft = pillCenterX - (pillWidth / 2);

    return Positioned(
      left: pillLeft,
      top: -5, // Slight overflow above navbar
      child: Container(
        width: pillWidth,
        height: pillHeight,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(37),
          color: colorScheme.primaryContainer,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavIcon(BuildContext context, int index, IconData icon) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => _onNavItemTapped(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          // Calculate how "selected" this icon should appear based on pill position
          double selectionAmount = 0.0;
          final currentPillPosition = _pillAnimation.value;

          // Map index to position: 0->0.0, 1->0.5, 2->1.0
          final iconPosition = _iconPositions[index];

          // Calculate distance from pill center
          final distance = (currentPillPosition - iconPosition).abs();

          // Icon is fully selected when distance is 0, not selected when distance >= 0.5
          if (distance < 0.25) {
            selectionAmount = 1.0 - (distance / 0.25);
          }

          // Interpolate icon color and size based on selection
          final iconColor = Color.lerp(
            colorScheme.tertiary.withAlpha(128), // Unselected: semi-transparent
            colorScheme.tertiary, // Selected: fully opaque (darker)
            selectionAmount,
          )!;

          final iconSize =
              28 + (4 * selectionAmount); // Slightly larger when selected

          return Container(
            width: 60,
            height: 64,
            alignment: Alignment.center,
            child: Icon(icon, size: iconSize, color: iconColor),
          );
        },
      ),
    );
  }
}
