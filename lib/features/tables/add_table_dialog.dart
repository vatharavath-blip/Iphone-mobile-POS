import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import 'table_provider.dart';

class AddTableDialog extends StatefulWidget {
  const AddTableDialog({super.key});

  @override
  State<AddTableDialog> createState() => _AddTableDialogState();
}

class _AddTableDialogState extends State<AddTableDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _numberController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final tableProvider = Provider.of<TableProvider>(context, listen: false);
    final nextNum = (tableProvider.tables.length + 1).toString().padLeft(2, '0');
    _numberController = TextEditingController(text: nextNum);
  }

  @override
  void dispose() {
    _numberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: AppColors.cardElevated,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'បន្ថែមតុថ្មី (Add Table)',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.textMuted),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('លេខតុ (Table Number):', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _numberController,
                keyboardType: TextInputType.text,
                validator: (v) => v == null || v.trim().isEmpty ? 'សូមបញ្ចូលលេខតុ' : null,
                decoration: const InputDecoration(
                  hintText: 'ឧ. 07, VIP-01',
                  prefixIcon: Icon(Icons.table_restaurant, color: AppColors.primaryAmber),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: _isSaving
                      ? null
                      : () async {
                          if (!_formKey.currentState!.validate()) return;
                          setState(() => _isSaving = true);

                          final tableProvider = Provider.of<TableProvider>(context, listen: false);
                          final success = await tableProvider.addTable(_numberController.text.trim());

                          if (mounted) {
                            setState(() => _isSaving = false);
                            if (success) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('បានបន្ថែមតុថ្មីរួចរាល់')),
                              );
                            }
                          }
                        },
                  child: _isSaving
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                      : const Text('បន្ថែមតុ'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
