import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';
import 'package:gov_ease/features/branches/constants/branch_colors.dart';
import 'package:gov_ease/features/branches/data/mock_branches.dart';
import 'package:gov_ease/features/branches/models/branch_model.dart';
import 'package:gov_ease/features/branches/screens/branch_details_screen.dart';
import 'package:gov_ease/features/branches/widgets/branch_card.dart';
import 'package:gov_ease/features/branches/widgets/branch_empty_state.dart';
import 'package:gov_ease/features/branches/widgets/branch_search_field.dart';
import 'package:gov_ease/features/branches/widgets/list_map_toggle.dart';
import 'package:gov_ease/features/branches/widgets/region_chips.dart';
import 'package:gov_ease/features/branches/widgets/static_map_view.dart';

class BranchesScreen extends StatefulWidget {
  const BranchesScreen({super.key});

  @override
  State<BranchesScreen> createState() => _BranchesScreenState();
}

class _BranchesScreenState extends State<BranchesScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _query = '';
  String? _region; 
  String? _service; 
  bool _isMap = false;
  String? _selectedId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> get _regions =>
      mockBranches.map((b) => b.region).toSet().toList();

  List<String> get _allServices =>
      mockBranches.expand((b) => b.services).toSet().toList();

  List<Branch> get _filtered {
    final q = _query.trim();
    return mockBranches.where((b) {
      final matchesQuery = q.isEmpty || b.name.contains(q) || b.region.contains(q);
      final matchesRegion = _region == null || b.region == _region;
      final matchesService = _service == null || b.services.contains(_service);
      return matchesQuery && matchesRegion && matchesService;
    }).toList();
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _query = '';
      _region = null;
      _service = null;
    });
  }

  void _openDetails(Branch branch) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => BranchDetailsScreen(branch: branch)),
    );
  }

  Future<void> _pickService() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Text(
                'تصفية حسب الخدمة',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            ListTile(
              title: const Text('كل الخدمات'),
              trailing: _service == null
                  ? const Icon(Icons.check, color: AppColors.secondary)
                  : null,
              onTap: () => Navigator.pop(ctx, ''),
            ),
            for (final s in _allServices)
              ListTile(
                title: Text(s),
                trailing: _service == s
                    ? const Icon(Icons.check, color: AppColors.secondary)
                    : null,
                onTap: () => Navigator.pop(ctx, s),
              ),
          ],
        ),
      ),
    );

    if (picked == null) return;
    setState(() => _service = picked.isEmpty ? null : picked);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'الفروع',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '${filtered.length} من ${mockBranches.length} فروع',
              style: const TextStyle(color: AppColors.textHint, fontSize: 12),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: BranchSearchField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: ListMapToggle(
                    isMap: _isMap,
                    onChanged: (v) => setState(() => _isMap = v),
                  ),
                ),
                const SizedBox(width: 12),
                _buildServiceButton(),
              ],
            ),
          ),
          const SizedBox(height: 12),
          RegionChips(
            regions: _regions,
            selected: _region,
            onSelected: (v) => setState(() => _region = v),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: filtered.isEmpty
                ? BranchEmptyState(onReset: _resetFilters)
                : (_isMap ? _buildMapView(filtered) : _buildListView(filtered)),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceButton() {
    final active = _service != null;
    final color = active ? AppColors.secondary : AppColors.primary;

    return GestureDetector(
      onTap: _pickService,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: active ? AppColors.secondary : BranchColors.softBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.tune, size: 18, color: color),
            const SizedBox(width: 6),
            Text(
              'الخدمة',
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListView(List<Branch> branches) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: branches.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) => BranchCard(
        branch: branches[i],
        onTap: () => _openDetails(branches[i]),
      ),
    );
  }

  Widget _buildMapView(List<Branch> branches) {
    final selected = branches.firstWhere(
      (b) => b.id == _selectedId,
      orElse: () => branches.first,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        StaticMapView(
          branches: branches,
          selectedId: selected.id,
          height: 340,
          onPinTap: (b) => setState(() => _selectedId = b.id),
        ),
        const SizedBox(height: 16),
        BranchCard(branch: selected, onTap: () => _openDetails(selected)),
      ],
    );
  }
}
