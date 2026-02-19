import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../providers/account_provider.dart';
import '../providers/biometric_provider.dart';
import '../widgets/account_card.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/sort_filter_bottom_sheet.dart';
import 'add_edit_account_screen.dart';
import 'account_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showSortFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const SortFilterBottomSheet(),
    );
  }

  void _showBackupMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: AppColors.textHint, borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 20),
            const Text(
              'Backup & Restore',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.backup, color: AppColors.primary),
              title: const Text('Backup Accounts', style: TextStyle(color: AppColors.textPrimary)),
              subtitle: const Text(
                'Export all accounts to file',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
              onTap: () {
                Navigator.pop(context);
                _backupAccounts();
              },
            ),
            ListTile(
              leading: const Icon(Icons.restore, color: AppColors.primary),
              title: const Text('Restore Accounts', style: TextStyle(color: AppColors.textPrimary)),
              subtitle: const Text(
                'Import accounts from backup file',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
              onTap: () {
                Navigator.pop(context);
                _restoreAccounts();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _backupAccounts() async {
    final accountProvider = context.read<AccountProvider>();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
    );

    final filePath = await accountProvider.backupAccounts();

    if (!mounted) return;
    Navigator.pop(context);

    if (filePath != null) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Backup Successful', style: TextStyle(color: AppColors.textPrimary)),
          content: const Text(
            'Your accounts have been backed up successfully. The file has been saved to your device.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
        ),
      );
    } else {
      _showErrorDialog(accountProvider.errorMessage);
    }
  }

  Future<void> _restoreAccounts() async {
    final accountProvider = context.read<AccountProvider>();
    final fileHelper = accountProvider.fileHelper;

    try {
      final filePath = await fileHelper.pickBackupFile();

      if (filePath == null) return;

      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );

      final success = await accountProvider.restoreAccounts(filePath);

      if (!mounted) return;
      Navigator.pop(context);

      if (success) {
        _showSuccessDialog('Accounts restored successfully!');
      } else {
        _showErrorDialog(accountProvider.errorMessage);
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      _showErrorDialog('Failed to restore accounts: $e');
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Error', style: TextStyle(color: AppColors.error)),
        content: Text(message, style: const TextStyle(color: AppColors.textSecondary)),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
      ),
    );
  }

  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Success', style: TextStyle(color: AppColors.success)),
        content: Text(message, style: const TextStyle(color: AppColors.textSecondary)),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          'SecureVault',
          style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list, color: AppColors.textPrimary),
            onPressed: _showSortFilterSheet,
          ),
          IconButton(
            icon: const Icon(Icons.backup, color: AppColors.textPrimary),
            onPressed: _showBackupMenu,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SearchBarWidget(
              controller: _searchController,
              onChanged: (value) {
                context.read<AccountProvider>().searchAccounts(value);
              },
            ),
          ),
          Expanded(
            child: Consumer<AccountProvider>(
              builder: (context, provider, child) {
                if (provider.state == AccountState.loading) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.primary));
                }

                if (provider.state == AccountState.error) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 80, color: AppColors.error),
                        const SizedBox(height: 20),
                        Text(
                          provider.errorMessage,
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () => provider.loadAccounts(),
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                if (provider.accounts.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.lock_open, size: 80, color: AppColors.textHint),
                        const SizedBox(height: 20),
                        Text(
                          provider.searchQuery.isNotEmpty ? 'No accounts found' : 'No accounts yet',
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 18),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          provider.searchQuery.isNotEmpty
                              ? 'Try a different search'
                              : 'Tap + to add your first account',
                          style: TextStyle(color: AppColors.textHint, fontSize: 14),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () => provider.loadAccounts(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.accounts.length,
                    itemBuilder: (context, index) {
                      final account = provider.accounts[index];
                      return AccountCard(
                        account: account,
                        onTap: () async {
                          final biometricProvider = context.read<BiometricProvider>();

                          if (biometricProvider.isEnabled) {
                            final authenticated = await biometricProvider.authenticate(
                              reason: 'Authenticate to view account details',
                            );

                            if (!authenticated) return;
                          }

                          if (!mounted) return;

                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => AccountDetailsScreen(account: account)),
                          );
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const AddEditAccountScreen()));
        },
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add),
        label: const Text('Add Account'),
      ),
    );
  }
}
