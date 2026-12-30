import 'package:flutter/material.dart';

// ---------------------------------------------------------------------------
// Conversion Data & Pure Functions (kept outside widgets)
// ---------------------------------------------------------------------------

/// Base unit: meter (m)
const Map<String, double> lengthUnits = {
  'm': 1.0,
  'km': 1000.0,
  'cm': 0.01,
  'mm': 0.001,
  'mile': 1609.344,
  'ft': 0.3048,
  'in': 0.0254,
};

/// Base unit: kilogram (kg)
const Map<String, double> weightUnits = {
  'kg': 1.0,
  'g': 0.001,
  'mg': 0.000001,
  'lb': 0.45359237,
  'oz': 0.028349523125,
  'tonne': 1000.0,
};

/// Temperature unit labels (converted via formulas, not a linear factor)
const List<String> temperatureUnits = ['°C', '°F', 'K'];

/// Converts a value between units using their factors relative to a base unit.
double convertByFactor(
  double value,
  String from,
  String to,
  Map<String, double> units,
) {
  final baseValue = value * units[from]!;
  return baseValue / units[to]!;
}

/// Converts a temperature value between Celsius (°C), Fahrenheit (°F), and Kelvin (K).
double convertTemperature(double value, String from, String to) {
  if (from == to) return value;

  // Convert input to Celsius first
  final double celsius;
  switch (from) {
    case '°F':
      celsius = (value - 32) * 5 / 9;
      break;
    case 'K':
      celsius = value - 273.15;
      break;
    default:
      celsius = value;
  }

  // Convert Celsius to target unit
  switch (to) {
    case '°F':
      return celsius * 9 / 5 + 32;
    case 'K':
      return celsius + 273.15;
    default:
      return celsius;
  }
}

/// Formats numbers neatly up to 4 decimal places without trailing zeros.
String formatResult(double value) {
  final fixed = value.toStringAsFixed(4);
  return fixed.replaceFirst(RegExp(r'\.?0+$'), '');
}

/// Data model defining a converter category so one screen can serve all types.
class ConverterConfig {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final Color badgeColor;
  final List<String> units;
  final String defaultFrom;
  final String defaultTo;
  final double Function(double value, String from, String to) convertFn;

  const ConverterConfig({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.badgeColor,
    required this.units,
    required this.defaultFrom,
    required this.defaultTo,
    required this.convertFn,
  });
}

double _convertLength(double v, String from, String to) =>
    convertByFactor(v, from, to, lengthUnits);

double _convertWeight(double v, String from, String to) =>
    convertByFactor(v, from, to, weightUnits);

const List<ConverterConfig> converterCategories = [
  ConverterConfig(
    title: 'Length',
    subtitle: 'm, km, cm, mm, mile, ft, in',
    icon: Icons.straighten,
    accentColor: Color(0xFF0F766E),
    badgeColor: Color(0xFFCCFBF1),
    units: ['m', 'km', 'cm', 'mm', 'mile', 'ft', 'in'],
    defaultFrom: 'km',
    defaultTo: 'm',
    convertFn: _convertLength,
  ),
  ConverterConfig(
    title: 'Weight',
    subtitle: 'kg, g, mg, lb, oz, tonne',
    icon: Icons.monitor_weight_outlined,
    accentColor: Color(0xFF1D4ED8),
    badgeColor: Color(0xFFDBEAFE),
    units: ['kg', 'g', 'mg', 'lb', 'oz', 'tonne'],
    defaultFrom: 'kg',
    defaultTo: 'lb',
    convertFn: _convertWeight,
  ),
  ConverterConfig(
    title: 'Temperature',
    subtitle: '°C, °F, K',
    icon: Icons.thermostat_outlined,
    accentColor: Color(0xFFD97706),
    badgeColor: Color(0xFFFEF3C7),
    units: temperatureUnits,
    defaultFrom: '°C',
    defaultTo: '°F',
    convertFn: convertTemperature,
  ),
];

// ---------------------------------------------------------------------------
// Entry Point & Self-Tests
// ---------------------------------------------------------------------------

void runConversionAssertions() {
  // Length checks
  assert((convertByFactor(1, 'km', 'm', lengthUnits) - 1000).abs() < 0.0001);
  assert(
    (convertByFactor(1, 'mile', 'm', lengthUnits) - 1609.344).abs() < 0.0001,
  );
  assert((convertByFactor(100, 'cm', 'm', lengthUnits) - 1).abs() < 0.0001);

  // Weight checks
  assert((convertByFactor(1, 'kg', 'g', weightUnits) - 1000).abs() < 0.0001);
  assert(
    (convertByFactor(1, 'lb', 'kg', weightUnits) - 0.45359237).abs() < 0.0001,
  );

  // Temperature checks
  assert((convertTemperature(0, '°C', '°F') - 32).abs() < 0.0001);
  assert((convertTemperature(100, '°C', '°F') - 212).abs() < 0.0001);
  assert((convertTemperature(32, '°F', '°C') - 0).abs() < 0.0001);
  assert((convertTemperature(0, '°C', 'K') - 273.15).abs() < 0.0001);
}

void main() {
  runConversionAssertions();
  runApp(const UnitConverterApp());
}

// ---------------------------------------------------------------------------
// App Root & Home Menu Screen
// ---------------------------------------------------------------------------

/// Root widget configuring the Material 3 theme and Home menu screen.
class UnitConverterApp extends StatelessWidget {
  const UnitConverterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Unit Converter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFFD97706),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const HomePage(),
    );
  }
}

/// Home screen presenting three category cards that push the shared ConverterPage.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        title: const Text(
          'Unit Converter',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        surfaceTintColor: Colors.transparent,
        elevation: 0.5,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Padding(
                  padding: EdgeInsets.only(left: 4, bottom: 12),
                  child: Text(
                    'CHOOSE A CONVERTER',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),
                for (final config in converterCategories) ...[
                  _CategoryCard(
                    config: config,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ConverterPage(config: config),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Menu card displayed on the Home screen.
class _CategoryCard extends StatelessWidget {
  final ConverterConfig config;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.config,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: config.badgeColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  config.icon,
                  color: config.accentColor,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      config.title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      config.subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: Color(0xFF94A3B8),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared Reusable Converter Screen
// ---------------------------------------------------------------------------

/// One reusable screen driven by [ConverterConfig] for Length, Weight, and Temperature.
class ConverterPage extends StatefulWidget {
  final ConverterConfig config;

  const ConverterPage({
    super.key,
    required this.config,
  });

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  final TextEditingController _inputController = TextEditingController();
  late String _fromUnit;
  late String _toUnit;
  String _rawInput = '';

  @override
  void initState() {
    super.initState();
    _fromUnit = widget.config.defaultFrom;
    _toUnit = widget.config.defaultTo;
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _swapUnits() {
    setState(() {
      final temp = _fromUnit;
      _fromUnit = _toUnit;
      _toUnit = temp;
    });
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.config;
    final trimmed = _rawInput.trim();
    final parsed = trimmed.isEmpty ? null : double.tryParse(trimmed);
    final isInvalid = trimmed.isNotEmpty && parsed == null;
    final result =
        parsed != null ? config.convertFn(parsed, _fromUnit, _toUnit) : null;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        title: Text(
          '${config.title} Converter',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        surfaceTintColor: Colors.transparent,
        elevation: 0.5,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Result banner card
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: config.accentColor,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1F0F172A),
                          blurRadius: 14,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          'CONVERTED RESULT',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.3,
                            color: config.badgeColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          result != null
                              ? '${formatResult(result)} $_toUnit'
                              : (isInvalid ? 'Invalid number' : '—'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        if (parsed != null && result != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            '${formatResult(parsed)} $_fromUnit = ${formatResult(result)} $_toUnit',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Input & Unit selector card
                  Card(
                    elevation: 2,
                    shadowColor: const Color(0x140F172A),
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'ENTER VALUE',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.1,
                              color: Color(0xFF64748B),
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _inputController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                              signed: true,
                            ),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0F172A),
                            ),
                            decoration: InputDecoration(
                              hintText: 'Enter a number (e.g. 100)',
                              errorText: isInvalid
                                  ? 'Please enter a valid numeric value.'
                                  : null,
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 14,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE2E8F0),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(
                                  color: config.accentColor,
                                  width: 1.5,
                                ),
                              ),
                            ),
                            onChanged: (value) {
                              setState(() => _rawInput = value);
                            },
                          ),
                          const SizedBox(height: 20),

                          // Unit dropdowns + Swap button
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: _UnitDropdown(
                                  label: 'FROM',
                                  value: _fromUnit,
                                  units: config.units,
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() => _fromUnit = val);
                                    }
                                  },
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                child: IconButton.filledTonal(
                                  tooltip: 'Swap units',
                                  onPressed: _swapUnits,
                                  style: IconButton.styleFrom(
                                    backgroundColor: config.badgeColor,
                                    foregroundColor: config.accentColor,
                                  ),
                                  icon: const Icon(Icons.swap_horiz),
                                ),
                              ),
                              Expanded(
                                child: _UnitDropdown(
                                  label: 'TO',
                                  value: _toUnit,
                                  units: config.units,
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() => _toUnit = val);
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Convenience back button demonstrating Navigator.pop
                  OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, size: 18),
                    label: const Text('Back to Converters'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF334155),
                      side: const BorderSide(color: Color(0xFFCBD5E1)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Styled DropdownButton wrapper for picking source or target units.
class _UnitDropdown extends StatelessWidget {
  final String label;
  final String value;
  final List<String> units;
  final ValueChanged<String?> onChanged;

  const _UnitDropdown({
    required this.label,
    required this.value,
    required this.units,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              borderRadius: BorderRadius.circular(14),
              items: units
                  .map(
                    (unit) => DropdownMenuItem<String>(
                      value: unit,
                      child: Text(
                        unit,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
