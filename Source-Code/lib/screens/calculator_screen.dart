import 'package:material_ui/material_ui.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final _areaController = TextEditingController();
  final _rainfallController = TextEditingController();
  double _runoffCoefficient = 0.85;
  double? _annualLiters;

  @override
  void dispose() {
    _areaController.dispose();
    _rainfallController.dispose();
    super.dispose();
  }

  void _calculate() {
    final area = double.tryParse(_areaController.text.trim());
    final rainfall = double.tryParse(_rainfallController.text.trim());
    if (area == null || rainfall == null || area <= 0 || rainfall <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid positive numbers.')),
      );
      return;
    }

    setState(() {
      _annualLiters = area * rainfall * _runoffCoefficient;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Rainwater Calculator')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Property Details',
                      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _areaController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Roof Area (sq. m)',
                        prefixIcon: Icon(Icons.roofing_outlined),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _rainfallController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Annual Rainfall (mm)',
                        prefixIcon: Icon(Icons.cloud_outlined),
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<double>(
                      initialValue: _runoffCoefficient,
                      decoration: const InputDecoration(
                        labelText: 'Roof Surface Type',
                        prefixIcon: Icon(Icons.layers_outlined),
                      ),
                      items: const [
                        DropdownMenuItem(value: 0.90, child: Text('Metal Sheet (0.90)')),
                        DropdownMenuItem(value: 0.85, child: Text('Concrete / RCC (0.85)')),
                        DropdownMenuItem(value: 0.75, child: Text('Clay Tile (0.75)')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _runoffCoefficient = value);
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: _calculate,
                      icon: const Icon(Icons.calculate),
                      label: const Text('Calculate Potential'),
                    ),
                  ],
                ),
              ),
            ),
            if (_annualLiters != null) ...[
              const SizedBox(height: 16),
              Card(
                color: const Color(0xFFEBF3FC),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Estimated Annual Collection',
                        style: textTheme.titleSmall?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${_annualLiters!.toStringAsFixed(0)} Liters / year',
                        style: textTheme.headlineSmall?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Suggested starter tank: ${(_annualLiters! * 0.1).toStringAsFixed(0)} L',
                        style: textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
