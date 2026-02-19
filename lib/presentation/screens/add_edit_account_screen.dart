import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/entities/account_entity.dart';
import '../providers/account_provider.dart';
import '../widgets/custom_text_field.dart';

class AddEditAccountScreen extends StatefulWidget {
  final AccountEntity? account;

  const AddEditAccountScreen({super.key, this.account});

  @override
  State<AddEditAccountScreen> createState() => _AddEditAccountScreenState();
}

class _AddEditAccountScreenState extends State<AddEditAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _websiteNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _mobileController = TextEditingController();
  final _urlController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedIcon = '🔒';
  String _selectedCategory = 'Other';
  bool _isPasswordVisible = false;
  List<CustomField> _customFields = [];

  final List<String> _iconOptions = [
    '🔒',
    '📧',
    '🏦',
    '🛒',
    '🎮',
    '📱',
    '💼',
    '🎬',
    '🎵',
    '📷',
    '☁️',
    '💳',
    '🌐',
    '🔑',
    '📝',
    '⭐',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.account != null) {
      _websiteNameController.text = widget.account!.websiteName;
      _usernameController.text = widget.account!.username;
      _passwordController.text = widget.account!.password;
      _mobileController.text = widget.account!.mobile ?? '';
      _urlController.text = widget.account!.url ?? '';
      _descriptionController.text = widget.account!.description ?? '';
      _selectedIcon = widget.account!.icon;
      _selectedCategory = widget.account!.category ?? 'Other';
      _customFields = widget.account!.customFields ?? [];
    }
  }

  @override
  void dispose() {
    _websiteNameController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _mobileController.dispose();
    _urlController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _showIconPicker() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Select Icon', style: TextStyle(color: AppColors.textPrimary)),
        content: SizedBox(
          width: double.maxFinite,
          child: GridView.builder(
            shrinkWrap: true,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              childAspectRatio: 1,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: _iconOptions.length,
            itemBuilder: (context, index) {
              final icon = _iconOptions[index];
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedIcon = icon;
                  });
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: _selectedIcon == icon ? AppColors.primary.withOpacity(0.2) : AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _selectedIcon == icon ? AppColors.primary : Colors.transparent, width: 2),
                  ),
                  child: Center(child: Text(icon, style: const TextStyle(fontSize: 32))),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _addCustomField() {
    showDialog(
      context: context,
      builder: (context) {
        final labelController = TextEditingController();
        final valueController = TextEditingController();

        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Add Custom Field', style: TextStyle(color: AppColors.textPrimary)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(controller: labelController, hintText: 'Field Label', prefixIcon: Icons.label),
              const SizedBox(height: 16),
              CustomTextField(controller: valueController, hintText: 'Field Value', prefixIcon: Icons.note),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            TextButton(
              onPressed: () {
                if (labelController.text.isNotEmpty && valueController.text.isNotEmpty) {
                  setState(() {
                    _customFields.add(CustomField(label: labelController.text, value: valueController.text));
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _saveAccount() async {
    if (!_formKey.currentState!.validate()) return;

    final accountProvider = context.read<AccountProvider>();

    final account = AccountEntity(
      id: widget.account?.id ?? '',
      icon: _selectedIcon,
      websiteName: _websiteNameController.text.trim(),
      username: _usernameController.text.trim(),
      password: _passwordController.text,
      category: _selectedCategory,
      mobile: _mobileController.text.trim().isEmpty ? null : _mobileController.text.trim(),
      description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
      url: _urlController.text.trim().isEmpty ? null : _urlController.text.trim(),
      customFields: _customFields.isEmpty ? null : _customFields,
      createdAt: widget.account?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
    );

    final bool success;
    if (widget.account == null) {
      success = await accountProvider.addAccount(account);
    } else {
      success = await accountProvider.updateAccount(account);
    }

    if (!mounted) return;
    Navigator.pop(context); // Close loading dialog

    if (success) {
      Navigator.pop(context); // Close form screen
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.account == null ? 'Account added successfully' : 'Account updated successfully'),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(accountProvider.errorMessage), backgroundColor: AppColors.error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.account != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isEdit ? 'Edit Account' : 'Add Account',
          style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon Selector
              Center(
                child: GestureDetector(
                  onTap: _showIconPicker,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      gradient: AppColors.cardGradient,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.primary, width: 2),
                    ),
                    child: Center(child: Text(_selectedIcon, style: const TextStyle(fontSize: 50))),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Center(
                child: Text('Tap to change icon', style: TextStyle(color: AppColors.textHint, fontSize: 12)),
              ),
              const SizedBox(height: 24),

              // Website Name
              CustomTextField(
                controller: _websiteNameController,
                hintText: 'Website Name *',
                prefixIcon: Icons.language,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Website name is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Category
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  gradient: AppColors.cardGradient,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.surfaceLight),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedCategory,
                    isExpanded: true,
                    icon: const Icon(Icons.arrow_drop_down, color: AppColors.primary),
                    dropdownColor: AppColors.surface,
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 16),
                    items: AppConstants.categories
                        .where((cat) => cat != 'All')
                        .map((category) => DropdownMenuItem(value: category, child: Text(category)))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedCategory = value!;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Username/Email
              CustomTextField(
                controller: _usernameController,
                hintText: 'Username/Email *',
                prefixIcon: Icons.person,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Username/Email is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Password
              CustomTextField(
                controller: _passwordController,
                hintText: 'Password *',
                prefixIcon: Icons.lock,
                obscureText: !_isPasswordVisible,
                suffixIcon: IconButton(
                  icon: Icon(_isPasswordVisible ? Icons.visibility_off : Icons.visibility, color: AppColors.primary),
                  onPressed: () {
                    setState(() {
                      _isPasswordVisible = !_isPasswordVisible;
                    });
                  },
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Password is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Optional Fields Section
              const Text(
                'Optional Fields',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _mobileController,
                hintText: 'Mobile Number',
                prefixIcon: Icons.phone,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _urlController,
                hintText: 'Website URL',
                prefixIcon: Icons.link,
                keyboardType: TextInputType.url,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _descriptionController,
                hintText: 'Description',
                prefixIcon: Icons.description,
                maxLines: 3,
              ),
              const SizedBox(height: 24),

              // Custom Fields
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Custom Fields',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  TextButton.icon(
                    onPressed: _addCustomField,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Field'),
                  ),
                ],
              ),

              if (_customFields.isNotEmpty) ...[
                const SizedBox(height: 12),
                ..._customFields.asMap().entries.map((entry) {
                  final index = entry.key;
                  final field = entry.value;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: AppColors.cardGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                field.label,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(field.value, style: const TextStyle(color: AppColors.textPrimary, fontSize: 16)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: AppColors.error),
                          onPressed: () {
                            setState(() {
                              _customFields.removeAt(index);
                            });
                          },
                        ),
                      ],
                    ),
                  );
                }),
              ],

              const SizedBox(height: 32),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _saveAccount,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(
                    isEdit ? 'Update Account' : 'Save Account',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
