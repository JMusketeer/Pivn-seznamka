import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../application/request/request_bloc.dart';
import '../../../application/request/request_event.dart';
import '../../../application/request/request_state.dart';
import '../../../data/models/request_models.dart';
import '../../../core/di/injection.dart';
import '../../widgets/animated_wave.dart';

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
  bool _isCzechLanguage =
      true; // true = Czech (ID 1), false = World/English (ID 2)
  List<Location> _locations = [];
  bool _locationsLoaded = false;

  // Wave animation key - changes to trigger new animation
  int _waveAnimationKey = 0;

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
      _waveAnimationKey++;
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
      _waveAnimationKey++;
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
      _waveAnimationKey++;
    });
    Future.delayed(const Duration(milliseconds: 300), () {
      setState(() {
        _currentStep = 3;
      });
    });
  }

  void _onSkip() {
    // Skip to next step with default value
    switch (_currentStep) {
      case 0:
        _selectedBeerAmount ??= 2; // Default: 1-2 beers
        setState(() => _currentStep = 1);
        break;
      case 1:
        if (_locations.isNotEmpty) {
          _selectedLocationId ??= _locations[0].id;
          _selectedLocationName ??= _locations[0].name;
        }
        setState(() => _currentStep = 2);
        break;
      case 2:
        _selectedPeopleCount ??= 1;
        setState(() => _currentStep = 3);
        break;
    }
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
        idPreferredLanguage: _isCzechLanguage ? 1 : 2,
      );
      context.read<RequestBloc>().add(UpdateRequestRequested(updateRequest));
    } else {
      // Create new request
      final request = CreateRequestRequest(
        numOfBeers: _selectedBeerAmount!,
        idLocation: _selectedLocationId!,
        numOfPeople: _selectedPeopleCount!,
        sameGender: _sameGender,
        idPreferredLanguage: _isCzechLanguage ? 1 : 2,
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
          } else if (state is RequestError &&
              !_locationsLoaded &&
              _currentStep == 1) {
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
    final screenHeight = MediaQuery.of(context).size.height;

    return Stack(
      children: [
        // Main content
        SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back button and title
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Back button
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.chevron_left,
                          size: 32,
                          color: Theme.of(context).colorScheme.tertiary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Title
                    Expanded(
                      child: Text(
                        'Kolik toho\ndneska vypiješ?',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.tertiary,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Scattered bubbles area
              Expanded(
                child: Stack(
                  children: [
                    // 6+ bubble (top left area)
                    Positioned(
                      left: 24,
                      top: screenHeight * 0.08,
                      child: _buildBeerBubble(
                        label: '6+',
                        value: 6,
                        size: 160,
                        isSelected: _selectedBeerAmount == 6,
                      ),
                    ),

                    // 3-5 bubble (right side, middle)
                    Positioned(
                      right: 24,
                      top: screenHeight * 0.22,
                      child: _buildBeerBubble(
                        label: '3-5',
                        value: 4,
                        size: 140,
                        isSelected: _selectedBeerAmount == 4,
                      ),
                    ),

                    // 1-2 bubble (bottom left, partially in wave)
                    Positioned(
                      left: 32,
                      bottom: screenHeight * 0.18,
                      child: _buildBeerBubble(
                        label: '1-2',
                        value: 2,
                        size: 130,
                        isSelected: _selectedBeerAmount == 2,
                        isHighlighted: true,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Wave at the bottom
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: AnimatedWave(
            key: ValueKey('wave_step0_$_waveAnimationKey'),
            height: screenHeight * 0.35,
            amplitude: 30,
            animate: true,
            startOffset: 0.0,
            endOffset: 0.4,
            duration: const Duration(milliseconds: 600),
          ),
        ),

        // Skip button at the very bottom
        Positioned(
          left: 0,
          right: 0,
          bottom: 40,
          child: SafeArea(
            child: Center(
              child: GestureDetector(
                onTap: _onSkip,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Přeskočit',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.tertiary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right,
                      size: 28,
                      color: Theme.of(context).colorScheme.tertiary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBeerBubble({
    required String label,
    required int value,
    required double size,
    required bool isSelected,
    bool isHighlighted = false,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => _onBeerAmountSelected(value),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isHighlighted
              ? colorScheme.primaryContainer.withAlpha(230)
              : colorScheme.surface.withAlpha(240),
          border: isSelected
              ? Border.all(color: colorScheme.primary, width: 4)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: size * 0.22,
                fontWeight: FontWeight.bold,
                color: colorScheme.tertiary,
              ),
            ),
            const SizedBox(width: 4),
            Image.asset(
              'assets/images/beer_icon.png',
              width: size * 0.25,
              height: size * 0.25,
              color: isHighlighted ? const Color(0xFFE8891A) : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationStep(RequestState state) {
    if (!_locationsLoaded) {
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

    if (_locations.length < 2) {
      return const Center(child: Text('K dispozici nejsou dostatečné lokace.'));
    }

    final screenHeight = MediaQuery.of(context).size.height;

    return Stack(
      children: [
        SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => setState(() => _currentStep = 0),
                      child: Container(
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.chevron_left,
                          size: 32,
                          color: Theme.of(context).colorScheme.tertiary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Kde chceš\npít?',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.tertiary,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildLocationBubble(
                        label: _locations[0].name ?? 'Lokace 1',
                        locationId: _locations[0].id,
                        locationName: _locations[0].name ?? 'Lokace 1',
                        isSelected: _selectedLocationId == _locations[0].id,
                      ),
                      const SizedBox(width: 24),
                      _buildLocationBubble(
                        label: _locations[1].name ?? 'Lokace 2',
                        locationId: _locations[1].id,
                        locationName: _locations[1].name ?? 'Lokace 2',
                        isSelected: _selectedLocationId == _locations[1].id,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: AnimatedWave(
            key: ValueKey('wave_step1_$_waveAnimationKey'),
            height: screenHeight * 0.35,
            amplitude: 30,
            animate: true,
            startOffset: 0.0,
            endOffset: 0.4,
            duration: const Duration(milliseconds: 600),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 40,
          child: SafeArea(
            child: Center(
              child: GestureDetector(
                onTap: _onSkip,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Přeskočit',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.tertiary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right,
                      size: 28,
                      color: Theme.of(context).colorScheme.tertiary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLocationBubble({
    required String label,
    required int locationId,
    required String locationName,
    required bool isSelected,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => _onLocationSelected(locationId, locationName),
      child: Container(
        width: 140,
        height: 140,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colorScheme.surface.withAlpha(240),
          border: isSelected
              ? Border.all(color: colorScheme.primary, width: 4)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: colorScheme.tertiary,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget _buildPeopleCountStep() {
    final screenHeight = MediaQuery.of(context).size.height;

    return Stack(
      children: [
        SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => setState(() => _currentStep = 1),
                      child: Container(
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.chevron_left,
                          size: 32,
                          color: Theme.of(context).colorScheme.tertiary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Kolik lidí\nv cílové skupině?',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.tertiary,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Stack(
                  children: [
                    Positioned(
                      left: 24,
                      top: screenHeight * 0.08,
                      child: _buildPeopleCountBubble(
                        label: '3+',
                        value: 3,
                        size: 160,
                        isSelected: _selectedPeopleCount == 3,
                      ),
                    ),
                    Positioned(
                      right: 24,
                      top: screenHeight * 0.22,
                      child: _buildPeopleCountBubble(
                        label: '2',
                        value: 2,
                        size: 140,
                        isSelected: _selectedPeopleCount == 2,
                      ),
                    ),
                    Positioned(
                      left: 32,
                      bottom: screenHeight * 0.18,
                      child: _buildPeopleCountBubble(
                        label: '1',
                        value: 1,
                        size: 130,
                        isSelected: _selectedPeopleCount == 1,
                        isHighlighted: true,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: AnimatedWave(
            key: ValueKey('wave_step2_$_waveAnimationKey'),
            height: screenHeight * 0.35,
            amplitude: 30,
            animate: true,
            startOffset: 0.0,
            endOffset: 0.4,
            duration: const Duration(milliseconds: 600),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 40,
          child: SafeArea(
            child: Center(
              child: GestureDetector(
                onTap: _onSkip,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Přeskočit',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.tertiary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right,
                      size: 28,
                      color: Theme.of(context).colorScheme.tertiary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPeopleCountBubble({
    required String label,
    required int value,
    required double size,
    required bool isSelected,
    bool isHighlighted = false,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => _onPeopleCountSelected(value),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isHighlighted
              ? colorScheme.primaryContainer.withAlpha(230)
              : colorScheme.surface.withAlpha(240),
          border: isSelected
              ? Border.all(color: colorScheme.primary, width: 4)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: size * 0.25,
                fontWeight: FontWeight.bold,
                color: colorScheme.tertiary,
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.people_rounded,
              size: size * 0.25,
              color: isHighlighted
                  ? const Color(0xFFE8891A)
                  : colorScheme.tertiary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewStep(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () => setState(() => _currentStep = 2),
                  child: Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.chevron_left,
                      size: 32,
                      color: Theme.of(context).colorScheme.tertiary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Shrnutí',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.tertiary,
                  ),
                ),
              ],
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
                const Text('Preferovaný jazyk', style: TextStyle(fontSize: 16)),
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
                child: Text(
                  widget.existingRequest != null
                      ? 'Aktualizovat Request'
                      : 'Vytvořit Request',
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ),
          ],
        ),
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
}
