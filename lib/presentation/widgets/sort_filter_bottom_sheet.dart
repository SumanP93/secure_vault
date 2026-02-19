import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../providers/account_provider.dart';

class SortFilterBottomSheet extends StatelessWidget {
  const SortFilterBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final accountProvider = context.watch<AccountProvider>();
    final categoryCount = accountProvider.getCategoryCount();

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(color: AppColors.textHint, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 20),

              // Title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Sort & Filter',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  if (accountProvider.selectedCategory != 'All' || accountProvider.sortBy != AppConstants.sortByDate)
                    TextButton(
                      onPressed: () {
                        accountProvider.clearFilters();
                      },
                      child: const Text('Clear All'),
                    ),
                ],
              ),
              const SizedBox(height: 20),

              // Sort Section
              const Text(
                'Sort By',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 12),
              _buildSortOption(
                context,
                'Date Modified',
                AppConstants.sortByDate,
                Icons.calendar_today,
                accountProvider,
              ),
              _buildSortOption(context, 'Name', AppConstants.sortByName, Icons.sort_by_alpha, accountProvider),
              _buildSortOption(context, 'Category', AppConstants.sortByCategory, Icons.category, accountProvider),

              const SizedBox(height: 24),
              const Divider(color: AppColors.surfaceLight),
              const SizedBox(height: 16),

              // Category Filter Section
              const Text(
                'Filter by Category',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppConstants.categories.map((category) {
                  final count = categoryCount[category] ?? 0;
                  final isSelected = accountProvider.selectedCategory == category;

                  return FilterChip(
                    label: Text('$category ($count)'),
                    selected: isSelected,
                    onSelected: (selected) {
                      accountProvider.filterByCategory(category);
                    },
                    backgroundColor: AppColors.surfaceLight,
                    selectedColor: AppColors.primary.withOpacity(0.3),
                    labelStyle: TextStyle(
                      color: isSelected ? AppColors.primary : AppColors.textSecondary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    side: BorderSide(color: isSelected ? AppColors.primary : Colors.transparent),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSortOption(BuildContext context, String title, String value, IconData icon, AccountProvider provider) {
    final isSelected = provider.sortBy == value;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            provider.sortAccounts(value);
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary.withOpacity(0.1) : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isSelected ? AppColors.primary : AppColors.surfaceLight),
            ),
            child: Row(
              children: [
                Icon(icon, color: isSelected ? AppColors.primary : AppColors.textSecondary, size: 20),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    color: isSelected ? AppColors.primary : AppColors.textPrimary,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                const Spacer(),
                if (isSelected) const Icon(Icons.check_circle, color: AppColors.primary, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
