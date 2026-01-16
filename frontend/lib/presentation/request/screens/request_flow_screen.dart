import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../application/request/request_bloc.dart';
import '../../../../application/request/request_event.dart';
import '../../../../application/request/request_state.dart';
import '../../../../data/models/request_models.dart';
import '../../../../core/di/injection.dart';

class RequestFlowScreen extends StatefulWidget {
  final Request? existingRequest; // For editing existing request
  
  const RequestFlowScreen({super.key, this.existingRequest});

  @override
  State<RequestFlowScreen> createState() => _RequestFlowScreenState();
}

class _RequestFlowScreenState extends State<RequestFlowScreen> {
  int _currentStep = 0;
  int? _selectedBeerAmount;
  int? _selectedLocationId;
  String? _selectedLocationName;
  int? _selectedPeopleCount;
  bool _sameGender = false;
  bool _isCzechLanguage = true; // true = Czech (ID 1), false = World/English (ID 2)
  List<Location> _locations = [];
  bool _locationsLoaded = false;

  @override
  void initState() {
    super.initState();
    // If editing, pre-fill form with existing request data
    if (widget.existingRequest != null) {
      final request = widget.existingRequest!;
      _selectedBeerAmount = request.numOfBeers;
      _selectedLocationId = request.idLocation;
      _selectedLocationName = request.location?.name;
      _selectedPeopleCount = request.numOfPeople;
      _sameGender = request.sameGender ?? false;
      _isCzechLanguage = request.idPreferredLanguage == 1;
    }
  }


  void _onBeerAmountSelected(int amount) {
    setState(() {
      _selectedBeerAmount = amount;
    });
    Future.delayed(const Duration(milliseconds: 300), () {
      setState(() {
        _currentStep = 1;
      });
    });
  }

  void _onLocationSelected(int locationId, String locationName) {
    setState(() {
      _selectedLocationId = locationId;
      _selectedLocationName = locationName;
    });
    Future.delayed(const Duration(milliseconds: 300), () {
      setState(() {
        _currentStep = 2;
      });
    });
  }

  void _onPeopleCountSelected(int count) {
    setState(() {
      _selectedPeopleCount = count;
    });
    Future.delayed(const Duration(milliseconds: 300), () {
      setState(() {
        _currentStep = 3;
      });
    });
  }

  void _onSubmit(BuildContext context) {
    if (_selectedBeerAmount == null ||
        _selectedLocationId == null ||
        _selectedPeopleCount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Prosím vyplňte všechny údaje.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final isEditing = widget.existingRequest != null;

    if (isEditing) {
      // Update existing request
      final updateRequest = UpdateRequestRequest(
        numOfBeers: _selectedBeerAmount!,
        idLocation: _selectedLocationId!,
        numOfPeople: _selectedPeopleCount!,
        sameGender: _sameGender,
        idPreferredLanguage: _isCzechLanguage ? 1 : 2, // 1 = Czech, 2 = English/World
      );
      context.read<RequestBloc>().add(UpdateRequestRequested(updateRequest));
    } else {
      // Create new request
      final request = CreateRequestRequest(
        numOfBeers: _selectedBeerAmount!,
        idLocation: _selectedLocationId!,
        numOfPeople: _selectedPeopleCount!,
        sameGender: _sameGender,
        idPreferredLanguage: _isCzechLanguage ? 1 : 2, // 1 = Czech, 2 = English/World
      );
      context.read<RequestBloc>().add(CreateRequestRequested(request));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => Injection.requestBloc
        ..add(LoadLocationsRequested())
        ..add(LoadLanguagesRequested()),
      child: BlocListener<RequestBloc, RequestState>(
        listener: (context, state) {
          if (state is LocationsLoaded) {
            setState(() {
              _locations = state.locations;
              _locationsLoaded = true;
            });
          } else if (state is RequestError && !_locationsLoaded && _currentStep == 1) {
            // If we're on location step and got an error, try reloading
            context.read<RequestBloc>().add(LoadLocationsRequested());
          } else if (state is RequestCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Request byl úspěšně vytvořen!'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.of(context).pop();
          } else if (state is RequestUpdated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Request byl úspěšně aktualizován!'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.of(context).pop();
          } else if (state is RequestError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text(widget.existingRequest != null ? 'Upravit Request' : 'Vytvořit Request'),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () {
                if (_currentStep > 0) {
                  setState(() {
                    _currentStep--;
                  });
                } else {
                  Navigator.of(context).pop();
                }
              },
            ),
          ),
          body: BlocBuilder<RequestBloc, RequestState>(
            builder: (context, state) {
              if (state is RequestLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              return _buildStepContent(context, state);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStepContent(BuildContext context, RequestState state) {
    switch (_currentStep) {
      case 0:
        return _buildBeerAmountStep();
      case 1:
        return _buildLocationStep(state);
      case 2:
        return _buildPeopleCountStep();
      case 3:
        return _buildReviewStep(context);
      default:
        return const Center(child: Text('Neznámý krok'));
    }
  }

  Widget _buildBeerAmountStep() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Kolik piv?',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 48),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildCircularButton(
                label: '1',
                isSelected: _selectedBeerAmount == 1,
                onTap: () => _onBeerAmountSelected(1),
              ),
              const SizedBox(width: 24),
              _buildCircularButton(
                label: '2',
                isSelected: _selectedBeerAmount == 2,
                onTap: () => _onBeerAmountSelected(2),
              ),
              const SizedBox(width: 24),
              _buildCircularButton(
                label: '3',
                isSelected: _selectedBeerAmount == 3,
                onTap: () => _onBeerAmountSelected(3),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLocationStep(RequestState state) {
    if (!_locationsLoaded) {
      // Locations are being loaded by the BlocProvider initialization
      // Just show loading indicator
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Načítání lokací...'),
          ],
        ),
      );
    }

    // We need exactly 2 locations
    if (_locations.length < 2) {
      return const Center(
        child: Text('K dispozici nejsou dostatečné lokace.'),
      );
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Kde chceš pít?',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 48),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildCircularButton(
                label: _locations[0].name ?? 'Lokace 1',
                isSelected: _selectedLocationId == _locations[0].id,
                onTap: () => _onLocationSelected(
                  _locations[0].id,
                  _locations[0].name ?? 'Lokace 1',
                ),
              ),
              const SizedBox(width: 24),
              _buildCircularButton(
                label: _locations[1].name ?? 'Lokace 2',
                isSelected: _selectedLocationId == _locations[1].id,
                onTap: () => _onLocationSelected(
                  _locations[1].id,
                  _locations[1].name ?? 'Lokace 2',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPeopleCountStep() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Kolik lidí v cílové skupině?',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 48),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildCircularButton(
                label: '1',
                isSelected: _selectedPeopleCount == 1,
                onTap: () => _onPeopleCountSelected(1),
              ),
              const SizedBox(width: 24),
              _buildCircularButton(
                label: '2',
                isSelected: _selectedPeopleCount == 2,
                onTap: () => _onPeopleCountSelected(2),
              ),
              const SizedBox(width: 24),
              _buildCircularButton(
                label: '3',
                isSelected: _selectedPeopleCount == 3,
                onTap: () => _onPeopleCountSelected(3),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReviewStep(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Shrnutí',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 32),
          _buildReviewItem('Počet piv', '$_selectedBeerAmount'),
          const SizedBox(height: 16),
          _buildReviewItem('Lokace', _selectedLocationName ?? 'Nevybráno'),
          const SizedBox(height: 16),
          _buildReviewItem('Počet lidí', '$_selectedPeopleCount'),
          const SizedBox(height: 32),
          CheckboxListTile(
            title: const Text('Stejné pohlaví'),
            value: _sameGender,
            onChanged: (value) {
              setState(() {
                _sameGender = value ?? false;
              });
            },
            controlAffinity: ListTileControlAffinity.leading,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Preferovaný jazyk',
                style: TextStyle(fontSize: 16),
              ),
              Switch(
                value: _isCzechLanguage,
                onChanged: (value) {
                  setState(() {
                    _isCzechLanguage = value;
                  });
                },
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              _isCzechLanguage ? 'Čeština' : 'World',
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 48),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _onSubmit(context),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text(
                'Vytvořit Request',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewItem(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildCircularButton({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.outline,
            width: 2,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: isSelected
                  ? Theme.of(context).colorScheme.onPrimary
                  : Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

