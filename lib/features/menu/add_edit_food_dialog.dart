import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../models/food_item.dart';
import 'menu_provider.dart';

class AddEditFoodDialog extends StatefulWidget {
  final FoodItem? foodItem;

  const AddEditFoodDialog({super.key, this.foodItem});

  @override
  State<AddEditFoodDialog> createState() => _AddEditFoodDialogState();
}

class _AddEditFoodDialogState extends State<AddEditFoodDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late String _selectedCategory;
  String? _imagePath;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.foodItem?.name ?? '');
    _priceController = TextEditingController(
        text: widget.foodItem != null ? widget.foodItem!.price.toStringAsFixed(2) : '');
    _selectedCategory = widget.foodItem?.category ?? MenuProvider.formCategories.first;
    _imagePath = widget.foodItem?.imagePath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final menuProvider = Provider.of<MenuProvider>(context, listen: false);
    final path = await menuProvider.pickAndSaveImage(source);
    if (path != null) {
      setState(() {
        _imagePath = path;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.foodItem != null;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: AppColors.cardElevated,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        isEditing ? 'កែប្រែមុខម្ហូប (Edit Food)' : 'បន្ថែមមុខម្ហូប (Add Food)',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
                const SizedBox(height: 12),

                // Image Picker Preview Container
                Center(
                  child: Stack(
                    children: [
                      Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          color: AppColors.inputBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: _imagePath != null && File(_imagePath!).existsSync()
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Image.file(
                                  File(_imagePath!),
                                  fit: BoxFit.cover,
                                ),
                              )
                            : const Center(
                                child: Icon(Icons.fastfood, size: 48, color: AppColors.primaryAmber),
                              ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Row(
                          children: [
                            InkWell(
                              onTap: () => _pickImage(ImageSource.camera),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: AppColors.primaryAmber,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.camera_alt, size: 16, color: Colors.black),
                              ),
                            ),
                            const SizedBox(width: 4),
                            InkWell(
                              onTap: () => _pickImage(ImageSource.gallery),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: AppColors.accentGold,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.photo_library, size: 16, color: Colors.black),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Food Name Input
                const Text('ឈ្មោះមុខម្ហូប (Food Name):', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                TextFormField(
                  controller: _nameController,
                  validator: (v) => v == null || v.trim().isEmpty ? 'សូមបញ្ចូលឈ្មោះមុខម្ហូប' : null,
                  decoration: const InputDecoration(
                    hintText: 'ឧ. ស៊ុបគោជុំពិសេស',
                    prefixIcon: Icon(Icons.restaurant_menu, color: AppColors.primaryAmber),
                  ),
                ),

                const SizedBox(height: 12),

                // Price Input
                const Text('តម្លៃ USD (Price \$):', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                TextFormField(
                  controller: _priceController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'សូមបញ្ចូលតម្លៃ';
                    if (double.tryParse(v.trim()) == null) return 'តម្លៃមិនត្រឹមត្រូវ';
                    return null;
                  },
                  decoration: const InputDecoration(
                    hintText: 'ឧ. 8.50',
                    prefixIcon: Icon(Icons.attach_money, color: AppColors.primaryAmber),
                  ),
                ),

                const SizedBox(height: 12),

                // Category Dropdown
                const Text('ប្រភេទ (Category):', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory,
                  dropdownColor: AppColors.cardElevated,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.category, color: AppColors.primaryAmber),
                  ),
                  items: MenuProvider.formCategories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedCategory = val);
                  },
                ),

                const SizedBox(height: 20),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isSaving
                        ? null
                        : () async {
                            if (!_formKey.currentState!.validate()) return;
                            setState(() => _isSaving = true);

                            final menuProvider = Provider.of<MenuProvider>(context, listen: false);
                            final foodItem = FoodItem(
                              id: widget.foodItem?.id,
                              name: _nameController.text.trim(),
                              price: double.parse(_priceController.text.trim()),
                              category: _selectedCategory,
                              imagePath: _imagePath,
                            );

                            bool success;
                            if (isEditing) {
                              success = await menuProvider.updateFoodItem(foodItem);
                            } else {
                              success = await menuProvider.addFoodItem(foodItem);
                            }

                            if (mounted) {
                              setState(() => _isSaving = false);
                              if (success) {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(isEditing ? 'បានធ្វើបច្ចុប្បន្នភាពរួចរាល់' : 'បានបន្ថែមមុខម្ហូបថ្មីរួចរាល់')),
                                );
                              }
                            }
                          },
                    child: _isSaving
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                        : Text(isEditing ? 'រក្សាទុកការកែប្រែ' : 'បន្ថែមមុខម្ហូប'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
