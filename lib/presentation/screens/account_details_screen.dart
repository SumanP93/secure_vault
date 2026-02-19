import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../domain/entities/account_entity.dart';
import '../providers/account_provider.dart';
import '../providers/biometric_provider.dart';
import 'add_edit_account_screen.dart';

class AccountDetailsScreen extends StatefulWidget {
  final AccountEntity account;

  const AccountDetailsScreen({super.key, required this.account});

  @override
  State<AccountDetailsScreen> createState() => _AccountDetailsScreenState();
}

class _AccountDetailsScreenState extends State<AccountDetailsScreen> {
  bool _isPasswordVisible = false;

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copied to clipboard'),
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _deleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Delete Account', style: TextStyle(color: AppColors.textPrimary)),
        content: Text(
          'Are you sure you want to delete ${widget.account.websiteName}? This action cannot be undone.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final accountProvider = context.read<AccountProvider>();
      final success = await accountProvider.deleteAccount(widget.account.id);

      if (!mounted) return;

      if (success) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Account deleted successfully'), backgroundColor: AppColors.success),
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(accountProvider.errorMessage), backgroundColor: AppColors.error));
      }
    }
  }

  Future<void> _editAccount() async {
    final biometricProvider = context.read<BiometricProvider>();

    if (biometricProvider.isEnabled) {
      final authenticated = await biometricProvider.authenticate(reason: 'Authenticate to edit account');

      if (!authenticated) return;
    }

    if (!mounted) return;

    Navigator.push(context, MaterialPageRoute(builder: (_) => AddEditAccountScreen(account: widget.account)));
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy - hh:mm a');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Account Details',
          style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: AppColors.primary),
            onPressed: _editAccount,
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: AppColors.error),
            onPressed: _deleteAccount,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: AppColors.cardGradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(child: Text(widget.account.icon, style: const TextStyle(fontSize: 40))),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.account.websiteName,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    textAlign: TextAlign.center,
                  ),
                  if (widget.account.category != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        widget.account.category!,
                        style: const TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Username/Email Field
            _buildDetailCard(
              title: 'Username/Email',
              value: widget.account.username,
              icon: Icons.person,
              onCopy: () => _copyToClipboard(widget.account.username, 'Username'),
            ),
            const SizedBox(height: 16),

            // Password Field
            _buildDetailCard(
              title: 'Password',
              value: _isPasswordVisible ? widget.account.password : '••••••••••••',
              icon: Icons.lock,
              onCopy: () => _copyToClipboard(widget.account.password, 'Password'),
              trailing: IconButton(
                icon: Icon(_isPasswordVisible ? Icons.visibility_off : Icons.visibility, color: AppColors.primary),
                onPressed: () {
                  setState(() {
                    _isPasswordVisible = !_isPasswordVisible;
                  });
                },
              ),
            ),

            // Optional Fields
            if (widget.account.mobile != null) ...[
              const SizedBox(height: 16),
              _buildDetailCard(
                title: 'Mobile',
                value: widget.account.mobile!,
                icon: Icons.phone,
                onCopy: () => _copyToClipboard(widget.account.mobile!, 'Mobile'),
              ),
            ],

            if (widget.account.url != null) ...[
              const SizedBox(height: 16),
              _buildDetailCard(
                title: 'Website URL',
                value: widget.account.url!,
                icon: Icons.link,
                onCopy: () => _copyToClipboard(widget.account.url!, 'URL'),
              ),
            ],

            if (widget.account.description != null) ...[
              const SizedBox(height: 16),
              _buildDetailCard(title: 'Description', value: widget.account.description!, icon: Icons.description),
            ],

            // Custom Fields
            if (widget.account.customFields != null && widget.account.customFields!.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text(
                'Custom Fields',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 12),
              ...widget.account.customFields!.map(
                (field) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _buildDetailCard(
                    title: field.label,
                    value: field.value,
                    icon: Icons.note,
                    onCopy: () => _copyToClipboard(field.value, field.label),
                  ),
                ),
              ),
            ],

            // Metadata
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildMetadataRow('Created', dateFormat.format(widget.account.createdAt)),
                  const Divider(color: AppColors.surfaceLight, height: 24),
                  _buildMetadataRow('Last Updated', dateFormat.format(widget.account.updatedAt)),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailCard({
    required String title,
    required String value,
    required IconData icon,
    VoidCallback? onCopy,
    Widget? trailing,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceLight, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(value, style: const TextStyle(fontSize: 16, color: AppColors.textPrimary)),
              ),
              if (trailing != null)
                trailing
              else if (onCopy != null)
                IconButton(
                  icon: const Icon(Icons.copy, size: 20, color: AppColors.primary),
                  onPressed: onCopy,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetadataRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
        Text(
          value,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
