import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../application/user/user_bloc.dart';
import '../../../../application/user/user_event.dart';
import '../../../../application/user/user_state.dart';
import '../../../../data/models/user_models.dart';
import '../../../../core/utils/validators.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  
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
  List<Gender> _genders = [];
  
  @override
  void initState() {
    super.initState();
    // Načíst aktuálního uživatele a gendery
    context.read<UserBloc>().add(LoadCurrentUserRequested());
    context.read<UserBloc>().add(LoadGendersRequested());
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
        name: _nameController.text.trim().isEmpty ? null : _nameController.text.trim(),
        surname: _surnameController.text.trim().isEmpty ? null : _surnameController.text.trim(),
        faculty: _facultyController.text.trim().isEmpty 
            ? null 
            : int.tryParse(_facultyController.text.trim()),
        field: _fieldController.text.trim().isEmpty ? null : _fieldController.text.trim(),
        semester: _semesterController.text.trim().isEmpty 
            ? null 
            : int.tryParse(_semesterController.text.trim()),
        favBeer: _favBeerController.text.trim().isEmpty ? null : _favBeerController.text.trim(),
        idGender: _selectedGenderId,
      );
      
      context.read<UserBloc>().add(UpdateProfileRequested(request));
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Můj profil'),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                setState(() => _isEditing = true);
              },
            ),
        ],
      ),
      body: BlocConsumer<UserBloc, UserState>(
        listener: (context, state) {
          if (state is UserLoaded) {
            _populateFields(state.user);
            setState(() => _isEditing = false);
          } else if (state is UserUpdated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Profil byl úspěšně aktualizován'),
                backgroundColor: Colors.green,
              ),
            );
            setState(() => _isEditing = false);
            // Znovu načíst uživatele pro aktualizaci UI
            context.read<UserBloc>().add(LoadCurrentUserRequested());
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
            if (state is UserLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            
            if (state is UserLoaded || state is UserUpdated) {
              final user = state is UserLoaded ? state.user : (state as UserUpdated).user;
              
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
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
                          if (_isEditing && value != null && value.isNotEmpty && value.length > 100) {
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
                          if (_isEditing && value != null && value.isNotEmpty && value.length > 100) {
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
                      DropdownButtonFormField<int>(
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
                        onChanged: _isEditing ? (value) {
                          setState(() => _selectedGenderId = value);
                        } : null,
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
                                  child: CircularProgressIndicator(strokeWidth: 2),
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
                                  context.read<UserBloc>().add(LoadCurrentUserRequested());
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
                    const Icon(Icons.error_outline, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(state.message),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        context.read<UserBloc>().add(LoadCurrentUserRequested());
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
    );
  }
}

