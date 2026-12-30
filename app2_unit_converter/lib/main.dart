import 'package:flutter/material.dart';

void main() {
  runApp(const SmartCalculatorApp());
}

class SmartCalculatorApp extends StatelessWidget {
  const SmartCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Unit & CGPA Calculator',
      theme: ThemeData(
        useMaterial3: true,

        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF16B8A6),
          brightness: Brightness.light,
        ),

        scaffoldBackgroundColor: const Color(0xFFF4F6FA),
      ),
      home: const CalculatorHomePage(),
    );
  }
}

class CalculatorHomePage extends StatelessWidget {
  const CalculatorHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Smart Calculator',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: false,
          backgroundColor: const Color(0xFF14233B),
          foregroundColor: Colors.white,
          bottom: const TabBar(
            indicatorColor: Color(0xFF16B8A6),
            labelColor: Color(0xFF16B8A6),
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(
                icon: Icon(Icons.swap_horiz),
                text: 'Unit Converter',
              ),
              Tab(
                icon: Icon(Icons.school),
                text: 'CGPA Calculator',
              ),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            UnitConverter(),

            FeaturePlaceholder(
              title: 'CGPA Calculator',
              description:
              'Add your courses, select grades and '
                  'calculate your GPA.',
              icon: Icons.school,
            ),
          ],
        ),
      ),
    );
  }
}

class FeaturePlaceholder extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;

  const FeaturePlaceholder({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 80,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class UnitConverter extends StatefulWidget {
  const UnitConverter({super.key});

  @override
  State<UnitConverter> createState() => _UnitConverterState();
}

class _UnitConverterState extends State<UnitConverter> {
  final TextEditingController _controller = TextEditingController();

  String _category = 'Temperature';
  String _fromUnit = '°C';
  String _toUnit = '°F';

  double? _result;
  String? _error;

  final Color navy = const Color(0xFF14233B);
  final Color teal = const Color(0xFF16B8A6);
  final Color background = const Color(0xFFF4F6FA);

  List<String> get _units {
    switch (_category) {
      case 'Temperature':
        return ['°C', '°F'];
      case 'Length':
        return ['m', 'cm', 'ft'];
      case 'Weight':
        return ['kg', 'g', 'lb'];
      default:
        return [];
    }
  }

  void _selectCategory(String category) {
    setState(() {
      _category = category;
      _fromUnit = _units.first;
      _toUnit = _units.last;
      _result = null;
      _error = null;
    });
  }

  double _toBaseUnit(double value, String unit) {
    switch (_category) {
      case 'Temperature':
        return unit == '°C' ? value : (value - 32) * 5 / 9;

      case 'Length':
        if (unit == 'm') return value;
        if (unit == 'cm') return value / 100;
        return value * 0.3048;

      case 'Weight':
        if (unit == 'kg') return value;
        if (unit == 'g') return value / 1000;
        return value * 0.45359237;

      default:
        return value;
    }
  }

  double _fromBaseUnit(double value, String unit) {
    switch (_category) {
      case 'Temperature':
        return unit == '°C' ? value : (value * 9 / 5) + 32;

      case 'Length':
        if (unit == 'm') return value;
        if (unit == 'cm') return value * 100;
        return value / 0.3048;

      case 'Weight':
        if (unit == 'kg') return value;
        if (unit == 'g') return value * 1000;
        return value / 0.45359237;

      default:
        return value;
    }
  }

  void _convert() {
    final input = double.tryParse(_controller.text.trim());

    if (input == null || !input.isFinite) {
      setState(() {
        _error = 'Please enter a valid number.';
        _result = null;
      });
      return;
    }

    if (_category != 'Temperature' && input < 0) {
      setState(() {
        _error = 'This measurement cannot be negative.';
        _result = null;
      });
      return;
    }

    final baseValue = _toBaseUnit(input, _fromUnit);

    if (_category == 'Temperature' && baseValue < -273.15) {
      setState(() {
        _error = 'Temperature cannot be below absolute zero.';
        _result = null;
      });
      return;
    }

    setState(() {
      _result = _fromBaseUnit(baseValue, _toUnit);
      _error = null;
    });
  }

  void _swapUnits() {
    setState(() {
      final oldFrom = _fromUnit;
      _fromUnit = _toUnit;
      _toUnit = oldFrom;
      _result = null;
      _error = null;
    });
  }

  String _formatNumber(double value) {
    return value.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _categoryCard(String title, IconData icon) {
    final selected = _category == title;

    return Expanded(
      child: GestureDetector(
        onTap: () => _selectCategory(title),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            color: selected ? navy : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? navy : const Color(0xFFE5E9F0),
            ),
            boxShadow: selected
                ? [
              BoxShadow(
                color: navy.withValues(alpha: 0.12),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ]
                : [],
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: selected ? teal : const Color(0xFF64748B),
                size: 25,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  color: selected ? Colors.white : navy,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _unitDropdown(
      String label,
      String selectedUnit,
      ValueChanged<String?> onChanged,
      ) {
    return Expanded(
      child: DropdownButtonFormField<String>(
        initialValue: selectedUnit,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: background,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide.none,
          ),
        ),
        items: _units.map((unit) {
          return DropdownMenuItem(
            value: unit,
            child: Text(
              unit,
              style: TextStyle(
                color: navy,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 5),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: teal.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              'STUDENT TOOLS  /  CONVERTER',
              style: TextStyle(
                color: navy,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ),

          const SizedBox(height: 17),

          Text(
            'Convert with confidence.',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w800,
              color: navy,
            ),
          ),

          const SizedBox(height: 7),

          const Text(
            'Simple, accurate conversions for everyday use.',
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF64748B),
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'SELECT CATEGORY',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 11,
              letterSpacing: 1,
              color: Color(0xFF64748B),
            ),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              _categoryCard('Temperature', Icons.thermostat),
              const SizedBox(width: 9),
              _categoryCard('Length', Icons.straighten),
              const SizedBox(width: 9),
              _categoryCard('Weight', Icons.scale),
            ],
          ),

          const SizedBox(height: 25),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(19),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: const Color(0xFFE8ECF2),
              ),
              boxShadow: [
                BoxShadow(
                  color: navy.withValues(alpha: 0.04),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CONVERSION DETAILS',
                  style: TextStyle(
                    color: navy,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                    fontSize: 11,
                  ),
                ),

                const SizedBox(height: 20),

                TextField(
                  controller: _controller,
                  keyboardType:
                  const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Enter value',
                    hintText: 'e.g. 25',
                    prefixIcon: Icon(
                      Icons.edit_rounded,
                      color: teal,
                    ),
                    filled: true,
                    fillColor: background,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (_) {
                    setState(() {
                      _result = null;
                      _error = null;
                    });
                  },
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    _unitDropdown(
                      'From',
                      _fromUnit,
                          (value) {
                        if (value != null) {
                          setState(() {
                            _fromUnit = value;
                            _result = null;
                            _error = null;
                          });
                        }
                      },
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                      ),
                      child: IconButton(
                        onPressed: _swapUnits,
                        icon: const Icon(Icons.swap_horiz),
                        color: teal,
                        tooltip: 'Swap units',
                      ),
                    ),

                    _unitDropdown(
                      'To',
                      _toUnit,
                          (value) {
                        if (value != null) {
                          setState(() {
                            _toUnit = value;
                            _result = null;
                            _error = null;
                          });
                        }
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 23),

                SizedBox(
                  width: double.infinity,
                  height: 53,
                  child: ElevatedButton.icon(
                    onPressed: _convert,
                    icon: const Icon(Icons.bolt),
                    label: const Text(
                      'Convert Now',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: teal,
                      foregroundColor: navy,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),

                if (_error != null) ...[
                  const SizedBox(height: 15),
                  Text(
                    _error!,
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),

          if (_result != null) ...[
            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(23),
              decoration: BoxDecoration(
                color: const Color(0xFFDDF8F2),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: teal.withValues(alpha: 0.35),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'YOUR RESULT',
                    style: TextStyle(
                      color: Color(0xFF287C70),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.3,
                      fontSize: 11,
                    ),
                  ),

                  const SizedBox(height: 15),

                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${_formatNumber(_result!)} $_toUnit',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        color: navy,
                      ),
                    ),
                  ),

                  const SizedBox(height: 9),

                  Text(
                    '${_controller.text} $_fromUnit  →  '
                        '${_formatNumber(_result!)} $_toUnit',
                    style: const TextStyle(
                      color: Color(0xFF287C70),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 25),

          Center(
            child: Text(
              'SMART CALCULATOR  •  STUDENT EDITION',
              style: TextStyle(
                color: navy.withValues(alpha: 0.45),
                fontSize: 9,
                letterSpacing: 1,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 15),
        ],
      ),
    );
  }
}



