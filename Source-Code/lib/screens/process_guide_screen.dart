import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class ProcessGuideScreen extends StatefulWidget {
  const ProcessGuideScreen({super.key});

  @override
  State<ProcessGuideScreen> createState() => _ProcessGuideScreenState();
}

class _ProcessGuideScreenState extends State<ProcessGuideScreen> {
  static const List<({String title, String content})> _steps = [
    (
      title: 'Check Eligibility',
      content: 'Confirm that you meet residency, age, and property requirements before applying.',
    ),
    (
      title: 'Prepare Required Documents',
      content: 'Gather your citizen ID, proof of address, and latest property tax receipt.',
    ),
    (
      title: 'Calculate Water Potential',
      content: 'Use the Rainwater Calculator to estimate your annual collection and tank size.',
    ),
    (
      title: 'Attend Public Meeting',
      content: 'Join your scheduled ward forum or briefing if an inspection or review is required.',
    ),
    (
      title: 'Submit Application',
      content: 'Review your checklist and submit your completed application to the municipal office.',
    ),
  ];

  int _currentStep = 0;

  @override
  Widget build(BuildContext context) {
    final total = _steps.length;
    final progress = (_currentStep + 1) / total;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Application Guide')),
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Application Progress',
                          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          'Step ${_currentStep + 1} of $total',
                          style: const TextStyle(
                            color: AppTheme.primaryBlue,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: const Color(0xFFE3EEF9),
                        valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Stepper(
                currentStep: _currentStep,
                physics: const NeverScrollableScrollPhysics(),
                onStepTapped: (index) => setState(() => _currentStep = index),
                onStepContinue: () {
                  if (_currentStep < total - 1) {
                    setState(() => _currentStep += 1);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('You have completed all guide steps.')),
                    );
                  }
                },
                onStepCancel: () {
                  if (_currentStep > 0) {
                    setState(() => _currentStep -= 1);
                  }
                },
                controlsBuilder: (context, details) {
                  final isLast = _currentStep == total - 1;
                  return Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            onPressed: details.onStepContinue,
                            child: Text(isLast ? 'Finish' : 'Next Step'),
                          ),
                        ),
                        if (_currentStep > 0) ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: details.onStepCancel,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.primaryBlue,
                                side: const BorderSide(color: AppTheme.primaryBlue),
                                minimumSize: const Size.fromHeight(48),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text('Previous'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
                steps: [
                  for (var i = 0; i < _steps.length; i++)
                    Step(
                      title: Text(
                        _steps[i].title,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      content: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(_steps[i].content),
                      ),
                      isActive: i <= _currentStep,
                      state: i < _currentStep
                          ? StepState.complete
                          : i == _currentStep
                              ? StepState.editing
                              : StepState.indexed,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
