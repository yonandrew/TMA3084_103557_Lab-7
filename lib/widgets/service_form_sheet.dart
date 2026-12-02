import 'package:flutter/material.dart';

import '../models/service_item.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import '../utils/icon_options.dart';

Future<void> showServiceFormSheet(BuildContext context, {ServiceItem? existing}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => ServiceFormSheet(existing: existing),
  );
}

/// Used for both CREATE (existing == null) and UPDATE (existing != null).
class ServiceFormSheet extends StatefulWidget {
  final ServiceItem? existing;
  const ServiceFormSheet({super.key, this.existing});

  @override
  State<ServiceFormSheet> createState() => _ServiceFormSheetState();
}

class _ServiceFormSheetState extends State<ServiceFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _desc;
  late String _iconKey;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.existing?.title ?? '');
    _desc = TextEditingController(text: widget.existing?.description ?? '');
    _iconKey = widget.existing?.iconKey ?? serviceIcons.keys.first;
  }

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final db = FirestoreService();
    setState(() => _saving = true);
    try {
      if (_isEdit) {
        await db.updateService(
          id: widget.existing!.id,
          title: _title.text.trim(),
          description: _desc.text.trim(),
          iconKey: _iconKey,
        );
      } else {
        final uid = AuthService().currentUser!.uid;
        await db.addService(
          uid: uid,
          title: _title.text.trim(),
          description: _desc.text.trim(),
          iconKey: _iconKey,
        );
      }
      navigator.pop();
      messenger.showSnackBar(SnackBar(
        backgroundColor: Colors.green,
        content: Text(_isEdit
            ? 'Service updated successfully'
            : 'Service added successfully'),
      ));
    } catch (e) {
      messenger.showSnackBar(SnackBar(
        backgroundColor: Colors.red,
        content: Text('Failed to save service: $e'),
      ));
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isEdit ? 'Edit Service' : 'Add New Service',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _title,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Service Title',
                  prefixIcon: Icon(Icons.title),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Title is required'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _desc,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  alignLabelWithHint: true,
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(bottom: 44),
                    child: Icon(Icons.notes),
                  ),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Description is required'
                    : null,
              ),
              const SizedBox(height: 16),
              const Text('Choose an icon',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: serviceIcons.entries.map((e) {
                  final selected = e.key == _iconKey;
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _iconKey = e.key),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: selected ? AppTheme.teal : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected ? AppTheme.teal : Colors.grey.shade300,
                          width: 1.5,
                        ),
                      ),
                      child: Icon(e.value,
                          color: selected ? Colors.white : Colors.grey.shade700),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : Icon(_isEdit ? Icons.save : Icons.add),
                label: Text(_isEdit ? 'Save Changes' : 'Add Service'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
