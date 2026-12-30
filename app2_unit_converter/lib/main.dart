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
            TemperatureConverter(),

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

class TemperatureConverter extends StatefulWidget {
  const TemperatureConverter({super.key});

  @override
  State<TemperatureConverter> createState() =>
      _TemperatureConverterState();
}

class _TemperatureConverterState
    extends State<TemperatureConverter> {
  final TextEditingController _controller =
  TextEditingController();

  String _fromUnit = 'Celsius';
  String _toUnit = 'Fahrenheit';

  double? _result;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _convertTemperature() {
    final input = double.tryParse(_controller.text.trim());

    if (input == null) {
      setState(() {
        _error = 'Please enter a valid number.';
        _result = null;
      });
      return;
    }

    // First convert the input to Celsius.
    double celsius;

    if (_fromUnit == 'Celsius') {
      celsius = input;
    } else {
      celsius = (input - 32) * 5 / 9;
    }

    // Prevent temperatures below absolute zero.
    if (celsius < -273.15) {
      setState(() {
        _error = 'Temperature cannot be below absolute zero.';
        _result = null;
      });
      return;
    }

    // Convert Celsius to the selected output unit.
    final converted = _toUnit == 'Celsius'
        ? celsius
        : (celsius * 9 / 5) + 32;

    setState(() {
      _result = converted;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),

          const Text(
            'Temperature Converter',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Convert temperatures between Celsius and Fahrenheit.',
            style: TextStyle(color: Colors.black54),
          ),

          const SizedBox(height: 28),

          TextField(
            controller: _controller,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            decoration: const InputDecoration(
              labelText: 'Enter temperature',
              hintText: 'e.g. 25',
              prefixIcon: Icon(Icons.thermostat),
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _fromUnit,
                  decoration: const InputDecoration(
                    labelText: 'From',
                    border: OutlineInputBorder(),
                  ),
                  items: ['Celsius', 'Fahrenheit']
                      .map((unit) => DropdownMenuItem(
                    value: unit,
                    child: Text(unit),
                  ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _fromUnit = value;
                        _result = null;
                        _error = null;
                      });
                    }
                  },
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _toUnit,
                  decoration: const InputDecoration(
                    labelText: 'To',
                    border: OutlineInputBorder(),
                  ),
                  items: ['Celsius', 'Fahrenheit']
                      .map((unit) => DropdownMenuItem(
                    value: unit,
                    child: Text(unit),
                  ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _toUnit = value;
                        _result = null;
                        _error = null;
                      });
                    }
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _convertTemperature,
              icon: const Icon(Icons.calculate),
              label: const Text('Convert Temperature'),
            ),
          ),

          const SizedBox(height: 20),

          if (_error != null)
            Text(
              _error!,
              style: const TextStyle(color: Colors.red),
            ),

          if (_result != null)
            Card(
              color: Theme.of(context)
                  .colorScheme
                  .primaryContainer,
              child: SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const Text(
                        'CONVERSION RESULT',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${_result!.toStringAsFixed(2)}'
                            ' ${_toUnit == 'Celsius' ? '°C' : '°F'}',
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

