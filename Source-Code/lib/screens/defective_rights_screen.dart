import 'package:material_ui/material_ui.dart';

import '../utils/defective_rights_checker.dart';
import 'complaint_letter_screen.dart';
import 'return_record_screen.dart';

class DefectiveRightsScreen extends StatefulWidget {
  const DefectiveRightsScreen({super.key});

  @override
  State<DefectiveRightsScreen> createState() => _DefectiveRightsScreenState();
}

class _DefectiveRightsScreenState extends State<DefectiveRightsScreen> {
  final _daysController = TextEditingController(text: '10');
  DefectType _defectType = DefectType.manufacturingDefect;
  bool _hasReceipt = true;
  bool _inWarranty = true;
  bool _isOnline = false;
  bool _sellerRefused = false;
  DefectRightsAssessment? _assessment;

  @override
  void initState() {
    super.initState();
    _runAssessment();
  }

  @override
  void dispose() {
    _daysController.dispose();
    super.dispose();
  }

  void _runAssessment() {
    final days = int.tryParse(_daysController.text.trim()) ?? 0;
    setState(() {
      _assessment = DefectiveRightsChecker.evaluate(
        defectType: _defectType,
        daysSincePurchase: days < 0 ? 0 : days,
        hasReceipt: _hasReceipt,
        inWarranty: _inWarranty,
        isOnline: _isOnline,
        sellerRefused: _sellerRefused,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final assessment = _assessment;

    return Scaffold(
      appBar: AppBar(title: const Text('Defective Product Rights')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Text(
            'Check which consumer rights and remedies typically apply when a purchased product is defective, damaged, or unsafe.',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<DefectType>(
            initialValue: _defectType,
            decoration: const InputDecoration(
              labelText: 'Type of defect / issue',
              prefixIcon: Icon(Icons.report_problem_outlined),
              border: OutlineInputBorder(),
            ),
            items: DefectType.values
                .map(
                  (type) => DropdownMenuItem<DefectType>(
                    value: type,
                    child: Text(DefectiveRightsChecker.defectLabel(type)),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) {
                _defectType = value;
                _runAssessment();
              }
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _daysController,
            keyboardType: TextInputType.number,
            onChanged: (_) => _runAssessment(),
            decoration: const InputDecoration(
              labelText: 'Days since purchase / delivery',
              prefixIcon: Icon(Icons.calendar_today_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 6),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('I have a receipt or invoice'),
            value: _hasReceipt,
            onChanged: (v) {
              _hasReceipt = v;
              _runAssessment();
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Still within warranty period'),
            value: _inWarranty,
            onChanged: (v) {
              _inWarranty = v;
              _runAssessment();
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Purchased online / marketplace'),
            value: _isOnline,
            onChanged: (v) {
              _isOnline = v;
              _runAssessment();
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Seller refused repair, replacement, or refund'),
            value: _sellerRefused,
            onChanged: (v) {
              _sellerRefused = v;
              _runAssessment();
            },
          ),
          if (assessment != null) ...[
            const SizedBox(height: 12),
            Card(
              color: assessment.claimStrength == 'Strong'
                  ? colors.primaryContainer
                  : colors.tertiaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CLAIM STRENGTH: ${assessment.claimStrength.toUpperCase()}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      assessment.headline,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Applicable rights & remedies',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            ...assessment.remedies.map(
              (remedy) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    leading: Icon(
                      remedy.priority == 'Urgent'
                          ? Icons.priority_high
                          : Icons.gavel_outlined,
                      color: remedy.priority == 'Urgent'
                          ? colors.error
                          : colors.primary,
                    ),
                    title: Text(
                      remedy.title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(remedy.guidance),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Recommended next steps',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...assessment.nextSteps.map(
                      (step) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('• '),
                            Expanded(child: Text(step)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ComplaintLetterScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.edit_document),
                    label: const Text('Complaint letter'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ReturnRecordScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.assignment_return_outlined),
                    label: const Text('Log return'),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Text(
            'Note: Guidance is educational only and not legal advice. Exact remedies vary by local consumer protection law.',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
