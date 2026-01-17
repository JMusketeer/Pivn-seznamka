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
  ]; // Hardcode solution for error viz kanban
  UserWithGender? _currentUser; // Uložit aktuálního uživatele lokálně

  @override
  void initState() {
    super.initState();
    // Pokud je to první přihlášení, načíst data (jinak už jsou načtená z BlocProvider)
    if (!widget.isFirstLogin) {
      context.read<UserBloc>().add(LoadCurrentUserRequested());
      context.read<UserBloc>().add(LoadGendersRequested());
    }

    // Pokud je to první přihlášení, zobrazit výzvu k aktualizaci po načtení dat
    if (widget.isFirstLogin) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Zobrazit dialog s výzvou k aktualizaci po načtení dat
      });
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
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Zkontrolujte své údaje'),
        content: const Text(
          'Zkontrolujte prosím své údaje a aktualizujte je, pokud se změnily od posledního přihlášení.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Rozumím'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        // Pokud se uživatel odhlásí, AuthWrapper automaticky přesměruje na RegisterScreen
        if (state is AuthUnauthenticated) {
          // Navigace se provede automaticky přes AuthWrapper
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Můj profil'),
          actions: [
            if (!_isEditing && !widget.isFirstLogin)
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () {
                  setState(() => _isEditing = true);
                },
              ),
            if (widget.isFirstLogin)
              IconButton(
                icon: const Icon(Icons.home),
                onPressed: () {
                  // Navigovat na MainNavigationScreen po dokončení aktualizace
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => const MainNavigationScreen(),
                    ),
                  );
                },
              ),
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () {
                context.read<AuthBloc>().add(LogoutRequested());
              },
            ),
          ],
        ),
        body: BlocConsumer<UserBloc, UserState>(
          listener: (context, state) {
            if (state is UserLoaded) {
              _currentUser = state.user;

              // Only populate fields when NOT editing, otherwise you overwrite user input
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
              _currentUser = state.user; // Uložit aktualizovaná user data
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Profil byl úspěšně aktualizován'),
                  backgroundColor: Colors.green,
                ),
              );
              setState(() => _isEditing = false);
              // Znovu načíst uživatele pro aktualizaci UI
              context.read<UserBloc>().add(LoadCurrentUserRequested());

              // Pokud je to první přihlášení a data byla aktualizována, zobrazit možnost jít na HomeScreen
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
              // GendersLoaded nezmění user data, takže je necháme jak jsou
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
            // Pokud načítáme a nemáme user data, zobrazit loading
            if (state is UserLoading && _currentUser == null) {
              return const Center(child: CircularProgressIndicator());
            }

            // Zobrazit user data pokud je máme (buď z UserLoaded/UserUpdated nebo z lokální proměnné)
            // GendersLoaded nezmění user data, takže můžeme zobrazit stávající data
            if (_currentUser != null) {
              final user = _currentUser!;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Banner s výzvou k aktualizaci (při prvním přihlášení)
                      if (widget.isFirstLogin)
                        Container(
                          padding: const EdgeInsets.all(16.0),
                          margin: const EdgeInsets.only(bottom: 16.0),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(8.0),
                            border: Border.all(color: Colors.blue.shade200),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: Colors.blue.shade700,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Zkontrolujte a aktualizujte své údaje, pokud se změnily od posledního přihlášení.',
                                  style: TextStyle(color: Colors.blue.shade900),
                                ),
                              ),
                            ],
                          ),
                        ),
                      // Email (read-only)
                      TextFormField(
                        initialValue: user.email,
                        decoration: const InputDecoration(
                          labelText: 'E-mail',
                          prefixIcon: Icon(Icons.email),
                          border: OutlineInputBorder(),
                        ),
                        enabled: false,
                      ),
                      const SizedBox(height: 16),

                      // Name
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Jméno',
                          prefixIcon: Icon(Icons.person),
                          border: OutlineInputBorder(),
                        ),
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

                      // Surname
                      TextFormField(
                        controller: _surnameController,
                        decoration: const InputDecoration(
                          labelText: 'Příjmení',
                          prefixIcon: Icon(Icons.person_outline),
                          border: OutlineInputBorder(),
                        ),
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

                      // Faculty
                      TextFormField(
                        controller: _facultyController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Fakulta',
                          prefixIcon: Icon(Icons.school),
                          border: OutlineInputBorder(),
                        ),
                        enabled: _isEditing,
                      ),
                      const SizedBox(height: 16),

                      // Field
                      TextFormField(
                        controller: _fieldController,
                        decoration: const InputDecoration(
                          labelText: 'Obor',
                          prefixIcon: Icon(Icons.menu_book),
                          border: OutlineInputBorder(),
                        ),
                        enabled: _isEditing,
                      ),
                      const SizedBox(height: 16),

                      // Semester
                      TextFormField(
                        controller: _semesterController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Semestr',
                          prefixIcon: Icon(Icons.numbers),
                          border: OutlineInputBorder(),
                        ),
                        enabled: _isEditing,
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

                      // Fav Beer
                      TextFormField(
                        controller: _favBeerController,
                        decoration: const InputDecoration(
                          labelText: 'Oblíbené pivo',
                          prefixIcon: Icon(Icons.local_drink),
                          border: OutlineInputBorder(),
                        ),
                        enabled: _isEditing,
                      ),
                      const SizedBox(height: 16),

                      // Gender
                      _genders.isEmpty
                          ? TextFormField(
                              initialValue:
                                  user.gender?.type ?? 'Načítání pohlaví...',
                              decoration: const InputDecoration(
                                labelText: 'Pohlaví',
                                prefixIcon: Icon(Icons.people),
                                border: OutlineInputBorder(),
                              ),
                              enabled: false,
                            )
                          : DropdownButtonFormField<int>(
                              key: ValueKey(
                                'gender_${_genders.length}_$_selectedGenderId',
                              ),
                              initialValue: _selectedGenderId,
                              decoration: const InputDecoration(
                                labelText: 'Pohlaví',
                                prefixIcon: Icon(Icons.people),
                                border: OutlineInputBorder(),
                              ),
                              items: _genders.map((gender) {
                                return DropdownMenuItem<int>(
                                  value: gender.id,
                                  child: Text(gender.type ?? 'Neznámé'),
                                );
                              }).toList(),
                              onChanged: _isEditing
                                  ? (value) {
                                      setState(() => _selectedGenderId = value);
                                    }
                                  : null,
                            ),
                      const SizedBox(height: 32),

                      // Save/Cancel buttons
                      if (_isEditing) ...[
                        ElevatedButton(
                          onPressed: state is UserLoading ? null : _handleSave,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: state is UserLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Uložit'),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton(
                          onPressed: state is UserLoading
                              ? null
                              : () {
                                  setState(() => _isEditing = false);
                                  // Znovu načíst data pro reset
                                  context.read<UserBloc>().add(
                                    LoadCurrentUserRequested(),
                                  );
                                  // Pokud je to první přihlášení a uživatel zruší, nabídnout možnost jít na HomeScreen
                                  if (widget.isFirstLogin) {
                                    showDialog(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        title: const Text(
                                          'Přeskočit aktualizaci?',
                                        ),
                                        content: const Text(
                                          'Můžete aktualizovat své údaje později. Chcete pokračovat na hlavní obrazovku?',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.of(context).pop(),
                                            child: const Text('Zůstat'),
                                          ),
                                          TextButton(
                                            onPressed: () {
                                              Navigator.of(context).pop();
                                              Navigator.of(
                                                context,
                                              ).pushReplacement(
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      const MainNavigationScreen(),
                                                ),
                                              );
                                            },
                                            child: const Text('Pokračovat'),
                                          ),
                                        ],
                                      ),
                                    );
                                  }
                                },
                          child: const Text('Zrušit'),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }

            if (state is UserError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text(state.message),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        context.read<UserBloc>().add(
                          LoadCurrentUserRequested(),
                        );
                      },
                      child: const Text('Zkusit znovu'),
                    ),
                  ],
                ),
              );
            }

            return const Center(child: Text('Načítání...'));
          },
        ),
      ),
    );
  }
}
