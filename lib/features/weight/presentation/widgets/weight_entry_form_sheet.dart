import 'package:flutter/material.dart';

import '../../../../core/widgets/modals/app_modal_sheet.dart';
import 'weight_entry_form.dart';

class WeightEntryFormSheet extends StatelessWidget {
  const WeightEntryFormSheet({super.key});

  static Future<void> show(BuildContext context) {
    return AppModalSheet.show<void>(
      context,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
        child: WeightEntryForm(
          onSaved: () async => Navigator.of(context).pop(),
          submitLabel: 'Simpan',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const WeightEntryForm(showTitle: false, submitLabel: 'Simpan');
  }
}
