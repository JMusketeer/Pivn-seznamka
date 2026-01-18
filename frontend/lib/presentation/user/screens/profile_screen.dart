import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../application/user/user_bloc.dart';
import '../../../../application/user/user_event.dart';
import '../../../../application/user/user_state.dart';
import '../../../../application/auth/auth_bloc.dart';
import '../../../../application/auth/auth_event.dart';
import '../../../../application/auth/auth_state.dart';
import '../../../../data/models/user_models.dart';
import '../../../../core/utils/validators.dart';

import '../../main_navigation_screen.dart';

class ProfileScreen extends StatefulWidget {
  final bool isFirstLogin;

  const ProfileScreen({super.key, this.isFirstLogin = false});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _surnameController = TextEditingController();
  final _facultyController = TextEditingController();
  final _fieldController = TextEditingController();
  final _semesterController = TextEditingController();
  final _favBeerController = TextEditingController();

  int? _selectedGenderId;
  bool _isEditing = false;
  bool _hasShownDialog = false;
  List<Gender> _genders = [
    Gender(id: 1, type: 'Muž'),
    Gender(id: 2, type: 'Žena'),
    Gender(id: 3, type: 'Jiné'),
    Gender(id: 4, type: 'Nechci sdělovat'),
  ];
  UserWithGender? _currentUser;

  @override
  void initState() {
    super.initState();
    if (!widget.isFirstLogin) {
      context.read<UserBloc>().add(LoadCurrentUserRequested());
      context.read<UserBloc>().add(LoadGendersRequested());
    }

    if (widget.isFirstLogin) {
      WidgetsBinding.instance.addPostFrameCallback((_) {});
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _surnameController.dispose();
    _facultyController.dispose();
    _fieldController.dispose();
    _semesterController.dispose();
    _favBeerController.dispose();
    super.dispose();
  }

  void _populateFields(UserWithGender user) {
    _nameController.text = user.name ?? '';
    _surnameController.text = user.surname ?? '';
    _facultyController.text = user.faculty?.toString() ?? '';
    _fieldController.text = user.field ?? '';
    _semesterController.text = user.semester?.toString() ?? '';
    _favBeerController.text = user.favBeer ?? '';
    _selectedGenderId = user.idGender;
  }

  void _handleSave() {
    if (_formKey.currentState!.validate()) {
      final request = UpdateProfileRequest(
        name: _nameController.text.trim().isEmpty
            ? null
            : _nameController.text.trim(),
        surname: _surnameController.text.trim().isEmpty
            ? null
            : _surnameController.text.trim(),
        faculty: _facultyController.text.trim().isEmpty
            ? null
            : int.tryParse(_facultyController.text.trim()),
        field: _fieldController.text.trim().isEmpty
            ? null
            : _fieldController.text.trim(),
        semester: _semesterController.text.trim().isEmpty
            ? null
            : int.tryParse(_semesterController.text.trim()),
        favBeer: _favBeerController.text.trim().isEmpty
            ? null
            : _favBeerController.text.trim(),
        idGender: _selectedGenderId,
      );

      context.read<UserBloc>().add(UpdateProfileRequested(request));
    }
  }

  void _showUpdatePromptDialog(BuildContext context, UserWithGender user) {
    final colorScheme = Theme.of(context).colorScheme;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: colorScheme.primaryContainer,
        title: Text(
          'Zkontrolujte své údaje',
          style: TextStyle(color: colorScheme.tertiary),
        ),
        content: Text(
          'Zkontrolujte prosím své údaje a aktualizujte je, pokud se změnily od posledního přihlášení.',
          style: TextStyle(color: colorScheme.tertiary.withAlpha(200)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Rozumím',
              style: TextStyle(color: colorScheme.secondary),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated) {
          // Navigation handled by AuthWrapper
        }
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            'Můj profil',
            style: TextStyle(
              color: colorScheme.tertiary,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            if (!_isEditing && !widget.isFirstLogin)
              IconButton(
                icon: Icon(Icons.edit, color: colorScheme.tertiary),
                onPressed: () {
                  setState(() => _isEditing = true);
                },
              ),
            if (widget.isFirstLogin)
              IconButton(
                icon: Icon(Icons.home, color: colorScheme.tertiary),
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => const MainNavigationScreen(),
                    ),
                  );
                },
              ),
            IconButton(
              icon: Icon(Icons.logout, color: colorScheme.tertiary),
              onPressed: () {
                context.read<AuthBloc>().add(LogoutRequested());
              },
            ),
          ],
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [colorScheme.primary, colorScheme.secondary],
            ),
          ),
          child: SafeArea(
            child: BlocConsumer<UserBloc, UserState>(
              listener: (context, state) {
                if (state is UserLoaded) {
                  _currentUser = state.user;
                  if (!_isEditing) {
                    _populateFields(state.user);
                  }
                  if (widget.isFirstLogin && !_isEditing && !_hasShownDialog) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (!mounted) return;
                      setState(() {
                        _isEditing = true;
                        _hasShownDialog = true;
                      });
                      _showUpdatePromptDialog(context, state.user);
                    });
                  }
                } else if (state is UserUpdated) {
                  _currentUser = state.user;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Profil byl úspěšně aktualizován'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  setState(() => _isEditing = false);
                  context.read<UserBloc>().add(LoadCurrentUserRequested());

                  if (widget.isFirstLogin) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text(
                          'Profil aktualizován! Můžete pokračovat na hlavní obrazovku.',
                        ),
                        backgroundColor: Colors.green,
                        action: SnackBarAction(
                          label: 'Domů',
                          textColor: Colors.white,
                          onPressed: () {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (_) => const MainNavigationScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  }
                } else if (state is GendersLoaded) {
                  setState(() => _genders = state.genders);
                } else if (state is UserError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              builder: (context, state) {
                if (state is UserLoading && _currentUser == null) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: colorScheme.primaryContainer,
                    ),
                  );
                }

                if (_currentUser != null) {
                  final user = _currentUser!;
                  return _buildProfileContent(context, user, state);
                }

                if (state is UserError) {
                  return _buildErrorState(context, state);
                }

                return Center(
                  child: Text(
                    'Načítání...',
                    style: TextStyle(color: colorScheme.tertiary),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileContent(
    BuildContext context,
    UserWithGender user,
    UserState state,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Avatar and Gender
            _buildProfileHeader(context, user),
            const SizedBox(height: 24),

            // First login banner
            if (widget.isFirstLogin) _buildFirstLoginBanner(context),

            // Email field
            _buildSectionLabel('E-mail'),
            _buildStyledField(
              context,
              icon: Icons.alternate_email,
              value: user.email,
              enabled: false,
            ),
            const SizedBox(height: 16),

            // Name field
            _buildSectionLabel('Jméno'),
            _buildStyledTextField(
              context,
              controller: _nameController,
              icon: Icons.person,
              enabled: _isEditing,
              validator: (value) {
                if (_isEditing &&
                    value != null &&
                    value.isNotEmpty &&
                    value.length > 100) {
                  return 'Jméno může mít maximálně 100 znaků';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Surname field
            _buildSectionLabel('Příjmení'),
            _buildStyledTextField(
              context,
              controller: _surnameController,
              icon: Icons.person_outline,
              enabled: _isEditing,
              validator: (value) {
                if (_isEditing &&
                    value != null &&
                    value.isNotEmpty &&
                    value.length > 100) {
                  return 'Příjmení může mít maximálně 100 znaků';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Faculty field
            _buildSectionLabel('Fakulta'),
            _buildStyledTextField(
              context,
              controller: _facultyController,
              icon: Icons.school,
              enabled: _isEditing,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),

            // Field/Obor
            _buildSectionLabel('Obor'),
            _buildStyledTextField(
              context,
              controller: _fieldController,
              icon: Icons.menu_book,
              enabled: _isEditing,
            ),
            const SizedBox(height: 16),

            // Semester
            _buildSectionLabel('Semestr'),
            _buildStyledTextField(
              context,
              controller: _semesterController,
              icon: Icons.bar_chart,
              enabled: _isEditing,
              keyboardType: TextInputType.number,
              validator: (value) {
                if (_isEditing && value != null && value.isNotEmpty) {
                  return Validators.validateNumberRange(
                    value,
                    min: 1,
                    max: 10,
                    fieldName: 'Semestr',
                  );
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Favorite Beer
            _buildSectionLabel('Oblíbené pivo'),
            _buildStyledTextField(
              context,
              controller: _favBeerController,
              icon: Icons.sports_bar,
              enabled: _isEditing,
            ),
            const SizedBox(height: 16),

            // Gender dropdown
            _buildSectionLabel('Pohlaví'),
            _buildGenderDropdown(context, user),
            const SizedBox(height: 32),

            // Save/Cancel buttons
            if (_isEditing) _buildActionButtons(context, state),

            // Space for navbar
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, UserWithGender user) {
    final colorScheme = Theme.of(context).colorScheme;
    final genderName =
        _genders
            .where((g) => g.id == _selectedGenderId)
            .map((g) => g.type)
            .firstOrNull ??
        'Neznámé';

    return Row(
      children: [
        // Profile avatar
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colorScheme.primaryContainer.withAlpha(200),
          ),
          child: Icon(Icons.person, size: 48, color: colorScheme.tertiary),
        ),
        const Spacer(),
        // Gender pill with edit icon
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: colorScheme.primaryContainer.withAlpha(200),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                genderName,
                style: TextStyle(
                  color: colorScheme.tertiary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (_isEditing) ...[
                const SizedBox(width: 8),
                Icon(
                  Icons.edit,
                  size: 18,
                  color: colorScheme.tertiary.withAlpha(180),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFirstLoginBanner(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16.0),
      margin: const EdgeInsets.only(bottom: 16.0),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withAlpha(150),
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: colorScheme.tertiary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Zkontrolujte a aktualizujte své údaje.',
              style: TextStyle(color: colorScheme.tertiary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: colorScheme.tertiary,
        ),
      ),
    );
  }

  Widget _buildStyledField(
    BuildContext context, {
    required IconData icon,
    required String value,
    bool enabled = true,
    Widget? trailing,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        color: colorScheme.primaryContainer.withAlpha(180),
        border: Border.all(
          color: colorScheme.secondary.withAlpha(100),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: colorScheme.tertiary.withAlpha(180), size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: enabled
                    ? colorScheme.tertiary
                    : colorScheme.tertiary.withAlpha(150),
                fontSize: 16,
              ),
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  Widget _buildStyledTextField(
    BuildContext context, {
    required TextEditingController controller,
    required IconData icon,
    bool enabled = true,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        color: colorScheme.primaryContainer.withAlpha(180),
        border: Border.all(
          color: colorScheme.secondary.withAlpha(100),
          width: 1.5,
        ),
      ),
      child: TextFormField(
        controller: controller,
        enabled: enabled,
        keyboardType: keyboardType,
        validator: validator,
        style: TextStyle(color: colorScheme.tertiary, fontSize: 16),
        decoration: InputDecoration(
          prefixIcon: Icon(
            icon,
            color: colorScheme.tertiary.withAlpha(180),
            size: 22,
          ),
          suffixIcon: enabled
              ? Icon(
                  Icons.edit,
                  color: colorScheme.tertiary.withAlpha(150),
                  size: 20,
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildGenderDropdown(BuildContext context, UserWithGender user) {
    final colorScheme = Theme.of(context).colorScheme;

    if (_genders.isEmpty) {
      return _buildStyledField(
        context,
        icon: Icons.people,
        value: user.gender?.type ?? 'Načítání...',
        enabled: false,
      );
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        color: colorScheme.primaryContainer.withAlpha(180),
        border: Border.all(
          color: colorScheme.secondary.withAlpha(100),
          width: 1.5,
        ),
      ),
      child: DropdownButtonFormField<int>(
        key: ValueKey('gender_${_genders.length}_$_selectedGenderId'),
        initialValue: _selectedGenderId,
        dropdownColor: colorScheme.primaryContainer,
        style: TextStyle(color: colorScheme.tertiary, fontSize: 16),
        decoration: InputDecoration(
          prefixIcon: Icon(
            Icons.people,
            color: colorScheme.tertiary.withAlpha(180),
            size: 22,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
        icon: Icon(Icons.keyboard_arrow_down, color: colorScheme.tertiary),
        items: _genders.map((gender) {
          return DropdownMenuItem<int>(
            value: gender.id,
            child: Text(
              gender.type ?? 'Neznámé',
              style: TextStyle(color: colorScheme.tertiary),
            ),
          );
        }).toList(),
        onChanged: _isEditing
            ? (value) {
                setState(() => _selectedGenderId = value);
              }
            : null,
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, UserState state) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Save button
        ElevatedButton(
          onPressed: state is UserLoading ? null : _handleSave,
          style: ElevatedButton.styleFrom(
            backgroundColor: colorScheme.primaryContainer,
            foregroundColor: colorScheme.tertiary,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          child: state is UserLoading
              ? SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colorScheme.tertiary,
                  ),
                )
              : const Text(
                  'Uložit',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
        ),
        const SizedBox(height: 12),
        // Cancel button
        OutlinedButton(
          onPressed: state is UserLoading
              ? null
              : () {
                  setState(() => _isEditing = false);
                  context.read<UserBloc>().add(LoadCurrentUserRequested());
                  if (widget.isFirstLogin) {
                    _showSkipDialog(context);
                  }
                },
          style: OutlinedButton.styleFrom(
            foregroundColor: colorScheme.tertiary,
            side: BorderSide(color: colorScheme.tertiary.withAlpha(150)),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          child: const Text('Zrušit', style: TextStyle(fontSize: 16)),
        ),
      ],
    );
  }

  void _showSkipDialog(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: colorScheme.primaryContainer,
        title: Text(
          'Přeskočit aktualizaci?',
          style: TextStyle(color: colorScheme.tertiary),
        ),
        content: Text(
          'Můžete aktualizovat své údaje později. Chcete pokračovat na hlavní obrazovku?',
          style: TextStyle(color: colorScheme.tertiary.withAlpha(200)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Zůstat',
              style: TextStyle(color: colorScheme.tertiary),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
              );
            },
            child: Text(
              'Pokračovat',
              style: TextStyle(color: colorScheme.secondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, UserError state) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: colorScheme.error),
          const SizedBox(height: 16),
          Text(state.message, style: TextStyle(color: colorScheme.tertiary)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              context.read<UserBloc>().add(LoadCurrentUserRequested());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primaryContainer,
              foregroundColor: colorScheme.tertiary,
            ),
            child: const Text('Zkusit znovu'),
          ),
        ],
      ),
    );
  }
}
