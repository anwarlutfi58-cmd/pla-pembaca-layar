import 'package:flutter/material.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';

/// Dialog pemilih banyak nilai dan satu nilai (dibagikan
/// antar layar pengaturan tindakan).

Future<Set<int>?> showMultiChoiceDialog(
  BuildContext context, {
  required String title,
  required List<int> ids,
  required Set<int> current,
  required bool Function(int id) isEnabled,
  required String Function(int id) unavailableReason,
}) async {
  final Set<int> temp = Set<int>.from(current);
  return showDialog<Set<int>>(
    context: context,
    builder: (BuildContext dialogContext) {
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          return AlertDialog(
            title: Text(title),
            content: SizedBox(
              width: double.maxFinite,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: ids.length,
                itemBuilder: (BuildContext context, int index) {
                  final int id = ids[index];
                  final bool enabled = isEnabled(id);
                  final bool checked = temp.contains(id);
                  void toggle() {
                    setState(() {
                      if (checked) {
                        temp.remove(id);
                      } else {
                        temp.add(id);
                      }
                    });
                  }

                  // Satu simpul per baris: label + keadaan centang
                  // hanya di simpul Semantics ini (ketukan
                  // aksesibilitas lewat onTap-nya); ListTile di
                  // bawah dikeluarkan dari semantik supaya judulnya
                  // tidak terbaca kedua kali.
                  return Semantics(
                    button: true,
                    checked: checked,
                    enabled: enabled,
                    onTap: enabled ? toggle : null,
                    label: ReaderSettings.navTypeLabel(id) +
                        (enabled
                            ? ''
                            : '. ${unavailableReason(id)}'),
                    child: ExcludeSemantics(
                      child: ListTile(
                      title: Text(ReaderSettings.navTypeLabel(id)),
                      subtitle: enabled
                          ? null
                          : Text(unavailableReason(id)),
                      leading: Icon(
                        checked
                            ? Icons.check_box
                            : Icons.check_box_outline_blank,
                        color: enabled
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).disabledColor,
                      ),
                      onTap: enabled ? toggle : null,
                      ),
                    ),
                  );
                },
              ),
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () =>
                    Navigator.of(dialogContext).pop<Set<int>>(null),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext)
                    .pop<Set<int>>(temp),
                child: const Text('Simpan'),
              ),
            ],
          );
        },
      );
    },
  );
}

Future<int?> showChoiceDialog(
  BuildContext context, {
  required String title,
  required List<String> options,
  required int current,
}) async {
  int temp = current;
  return showDialog<int>(
    context: context,
    builder: (BuildContext dialogContext) {
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          return AlertDialog(
            title: Text(title),
            content: SizedBox(
              width: double.maxFinite,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: options.length,
                itemBuilder: (BuildContext context, int index) {
                  return RadioListTile<int>(
                    title: Text(
                      options[index],
                      style: const TextStyle(fontSize: 18),
                    ),
                    value: index,
                    groupValue: temp,
                    onChanged: (int? value) {
                      if (value != null) {
                        setState(() => temp = value);
                      }
                    },
                  );
                },
              ),
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(temp),
                child: const Text('Simpan'),
              ),
            ],
          );
        },
      );
    },
  );
}
