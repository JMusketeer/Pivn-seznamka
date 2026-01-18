import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../application/request/request_bloc.dart';
import '../../../application/request/request_event.dart';
import '../../../application/request/request_state.dart';
import '../../../data/models/request_models.dart';
import '../../../core/di/injection.dart';
import '../../widgets/animated_wave.dart';

class RequestFlowScreen extends StatefulWidget {
  final Request? existingRequest;

  const RequestFlowScreen({super.key, this.existingRequest});

  @override
  State<RequestFlowScreen> createState() => _RequestFlowScreenState();
}

class _RequestFlowScreenState extends State<RequestFlowScreen>
    with SingleTickerProviderStateMixin {
  int _currentStep = 0;
  int? _selectedBeerAmount;
  int? _selectedLocationId;
  String? _selectedLocationName;
  int? _selectedPeopleCount;
  bool _sameGender = false;
  bool _isCzechLanguage = true;
  List<Location> _locations = [];
  bool _locationsLoaded = false;

  // Wave fill level - based on current step (0.0 to 1.0)
  // Step 0: 30%, Step 1: 50%, Step 2: 70%, Step 3: 85%
  double get _waveLevel => _stepWaveLevels[_currentStep.clamp(0, 3)];
  static const List<double> _stepWaveLevels = [0.30, 0.50, 0.70, 0.85];

  @override
  void initState() {
    super.initState();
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
    Future.delayed(const Duration(milliseconds: 200), () {
      setState(() => _currentStep = 1);
    });
  }

  void _onLocationSelected(int locationId, String locationName) {
    setState(() {
      _selectedLocationId = locationId;
      _selectedLocationName = locationName;
    });
    Future.delayed(const Duration(milliseconds: 200), () {
      setState(() => _currentStep = 2);
    });
  }

  void _onPeopleCountSelected(int count) {
    setState(() {
      _selectedPeopleCount = count;
    });
    Future.delayed(const Duration(milliseconds: 200), () {
      setState(() => _currentStep = 3);
    });
  }

  void _onSkip() {
    switch (_currentStep) {
      case 0:
        _selectedBeerAmount ??= 2;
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

  void _goBack() {
    if (_currentStep > 0) {
      setState(() => _currentStep = _currentStep - 1);
    } else {
      Navigator.of(context).pop();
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
      final updateRequest = UpdateRequestRequest(
        numOfBeers: _selectedBeerAmount!,
        idLocation: _selectedLocationId!,
        numOfPeople: _selectedPeopleCount!,
        sameGender: _sameGender,
        idPreferredLanguage: _isCzechLanguage ? 1 : 2,
      );
      context.read<RequestBloc>().add(UpdateRequestRequested(updateRequest));
    } else {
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
              return _buildScreenWithWave(context, state);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildScreenWithWave(BuildContext context, RequestState state) {
    return Stack(
      children: [
        // Wave background - fills up progressively (renders first = behind)
        Positioned.fill(
          child: WaveFill(
            fillLevel: _waveLevel,
            duration: const Duration(milliseconds: 600),
            amplitude: 25,
          ),
        ),

        // Main content (renders on top of wave)
        _buildStepContent(context, state),

        // Skip button (only for steps 0-2)
        if (_currentStep < 3)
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

  // ===== STEP 0: Beer Amount =====
  Widget _buildBeerAmountStep() {
    final screenHeight = MediaQuery.of(context).size.height;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader('Kolik toho\ndneska vypiješ?'),
          Expanded(
            child: Stack(
              children: [
                // 6+ bubble (top left)
                Positioned(
                  left: 24,
                  top: screenHeight * 0.05,
                  child: _buildBeerBubble(
                    label: '6+',
                    value: 6,
                    size: 150,
                    isSelected: _selectedBeerAmount == 6,
                  ),
                ),
                // 3-5 bubble (right side)
                Positioned(
                  right: 24,
                  top: screenHeight * 0.18,
                  child: _buildBeerBubble(
                    label: '3-5',
                    value: 4,
                    size: 130,
                    isSelected: _selectedBeerAmount == 4,
                  ),
                ),
                // 1-2 bubble (bottom left)
                Positioned(
                  left: 32,
                  top: screenHeight * 0.32,
                  child: _buildBeerBubble(
                    label: '1-2',
                    value: 2,
                    size: 120,
                    isSelected: _selectedBeerAmount == 2,
                    isHighlighted: true,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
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
              : colorScheme.surface.withAlpha(245),
          border: isSelected
              ? Border.all(color: colorScheme.primary, width: 4)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(15),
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
                fontSize: size * 0.2,
                fontWeight: FontWeight.bold,
                color: colorScheme.tertiary,
              ),
            ),
            const SizedBox(width: 4),
            Image.asset(
              'assets/images/beer_icon.png',
              width: size * 0.22,
              height: size * 0.22,
              color: isHighlighted ? const Color(0xFFE8891A) : null,
            ),
          ],
        ),
      ),
    );
  }

  // ===== STEP 1: Location =====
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

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader('Kde dnes\nplánuješ pít?'),
          Expanded(
            child: Stack(
              children: [
                // First location (top right - e.g., Žižkov)
                Positioned(
                  right: 40,
                  top: screenHeight * 0.05,
                  child: _buildLocationBubble(
                    label: _locations[0].name ?? 'Lokace 1',
                    locationId: _locations[0].id,
                    locationName: _locations[0].name ?? 'Lokace 1',
                    isSelected: _selectedLocationId == _locations[0].id,
                    icon: Icons.apartment_rounded,
                  ),
                ),
                // Second location (bottom left - e.g., Jižní Město)
                Positioned(
                  left: 40,
                  top: screenHeight * 0.22,
                  child: _buildLocationBubble(
                    label: _locations[1].name ?? 'Lokace 2',
                    locationId: _locations[1].id,
                    locationName: _locations[1].name ?? 'Lokace 2',
                    isSelected: _selectedLocationId == _locations[1].id,
                    icon: Icons.location_city_rounded,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationBubble({
    required String label,
    required int locationId,
    required String locationName,
    required bool isSelected,
    required IconData icon,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => _onLocationSelected(locationId, locationName),
      child: Container(
        width: 150,
        height: 150,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colorScheme.surface.withAlpha(245),
          border: isSelected
              ? Border.all(color: colorScheme.primary, width: 4)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(15),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: colorScheme.tertiary),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: colorScheme.tertiary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ===== STEP 2: People Count =====
  Widget _buildPeopleCountStep() {
    final screenHeight = MediaQuery.of(context).size.height;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader('Kolik lidí\nv cílové skupině?'),
          Expanded(
            child: Stack(
              children: [
                // 3+ bubble (top left)
                Positioned(
                  left: 24,
                  top: screenHeight * 0.05,
                  child: _buildPeopleCountBubble(
                    label: '3+',
                    value: 3,
                    size: 150,
                    isSelected: _selectedPeopleCount == 3,
                  ),
                ),
                // 2 bubble (right side)
                Positioned(
                  right: 24,
                  top: screenHeight * 0.18,
                  child: _buildPeopleCountBubble(
                    label: '2',
                    value: 2,
                    size: 130,
                    isSelected: _selectedPeopleCount == 2,
                  ),
                ),
                // 1 bubble (bottom left)
                Positioned(
                  left: 32,
                  top: screenHeight * 0.32,
                  child: _buildPeopleCountBubble(
                    label: '1',
                    value: 1,
                    size: 120,
                    isSelected: _selectedPeopleCount == 1,
                    isHighlighted: true,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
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
              : colorScheme.surface.withAlpha(245),
          border: isSelected
              ? Border.all(color: colorScheme.primary, width: 4)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(15),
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
            const SizedBox(width: 8),
            Icon(
              Icons.people_rounded,
              size: size * 0.22,
              color: isHighlighted
                  ? const Color(0xFFE8891A)
                  : colorScheme.tertiary,
            ),
          ],
        ),
      ),
    );
  }

  // ===== STEP 3: Review (Tvá skupina) =====
  Widget _buildReviewStep(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final screenHeight = MediaQuery.of(context).size.height;

    return SafeArea(
      child: Column(
        children: [
          _buildHeader('Tvá skupina'),

          // Scattered bubbles area
          SizedBox(
            height: screenHeight * 0.22,
            child: Stack(
              children: [
                // Beer bubble (bottom-left, highlighted)
                Positioned(
                  left: 24,
                  bottom: 0,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colorScheme.primaryContainer.withAlpha(230),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(15),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _getBeerLabel(_selectedBeerAmount),
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.tertiary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Image.asset(
                          'assets/images/beer_icon.png',
                          width: 28,
                          height: 28,
                          color: const Color(0xFFE8891A),
                        ),
                      ],
                    ),
                  ),
                ),

                // Location bubble (top-right) with label below
                Positioned(
                  right: 24,
                  top: 0,
                  child: Column(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colorScheme.surface.withAlpha(245),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(15),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.apartment_rounded,
                          size: 40,
                          color: colorScheme.tertiary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _selectedLocationName ?? '',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.tertiary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Group size section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Velikost skupiny',
                  style: TextStyle(
                    fontSize: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                // Slider-style display with number and dots
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withAlpha(150),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colorScheme.surface,
                        ),
                        child: Center(
                          child: Text(
                            '$_selectedPeopleCount',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.tertiary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: List.generate(
                            6,
                            (i) => Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: i < (_selectedPeopleCount ?? 1)
                                    ? colorScheme.primary
                                    : colorScheme.outline.withAlpha(100),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Toggle rows
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                _buildToggleRow(
                  label: 'Stejné pohlaví',
                  isSelected: _sameGender,
                  onTap: () => setState(() => _sameGender = !_sameGender),
                ),
                const SizedBox(height: 12),
                _buildToggleRow(
                  label: 'Stejný jazyk',
                  isSelected: _isCzechLanguage,
                  onTap: () =>
                      setState(() => _isCzechLanguage = !_isCzechLanguage),
                ),
              ],
            ),
          ),

          const Spacer(),

          // Submit button
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.primary.withAlpha(80),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: () => _onSubmit(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  widget.existingRequest != null
                      ? 'Aktualizovat'
                      : 'Najít skupinu',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleRow({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: colorScheme.primaryContainer.withAlpha(150),
          borderRadius: BorderRadius.circular(25),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: colorScheme.tertiary,
              ),
            ),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? colorScheme.primary : colorScheme.surface,
                border: Border.all(
                  color: isSelected ? colorScheme.primary : colorScheme.outline,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Icon(Icons.check, size: 16, color: colorScheme.onPrimary)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  String _getBeerLabel(int? amount) {
    if (amount == null) return '?';
    if (amount >= 6) return '6+';
    if (amount >= 3) return '3-5';
    return '1-2';
  }

  // ===== SHARED COMPONENTS =====
  Widget _buildHeader(String title) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: _goBack,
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
              title,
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
    );
  }
}
