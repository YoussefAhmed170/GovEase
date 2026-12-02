
import 'package:flutter/material.dart';

import 'package:gov_ease/features/branches/data/branch_service.dart';
import 'package:gov_ease/core/constants/app_colors.dart';
import 'package:gov_ease/features/branches/constants/branch_colors.dart';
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
  final TextEditingController searchController =
      TextEditingController();

  final BranchService _branchService = BranchService();

  List<Branch> allBranches = [];
  List<Branch>? serviceFilteredBranches;

  String searchText = '';
  String? selectedRegion;
  String? selectedService;
  String? selectedBranchId;
  String? errorMessage;

  bool isMap = false;
  bool isLoading = true;
  bool isServiceLoading = false;

  final Map<String, String> serviceIds = {
    'استخراج شهادة ميلاد': 'service_0',
    'توثيق عقد زواج': 'service_1',
    'تجديد البطاقة الشخصية': 'service_2',
    'إصدار جواز سفر': 'service_3',
    'تجديد رخصة القيادة': 'service_4',
    'نقل ملكية مركبة': 'service_5',
    'توثيق وكالة عامة': 'service_6',
    'استخراج سند ملكية': 'service_7',
    'شهادة براءة ذمة ضريبية': 'service_8',
    'كشف حساب تأميني': 'service_9',
    'طلب رخصة بناء': 'service_10',
  };

  @override
  void initState() {
    super.initState();
    loadBranches();
  }

  Future<void> loadBranches() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final branches = await _branchService.getBranches();

      if (!mounted) return;

      setState(() {
        allBranches = branches;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }
  Future<void> loadBranchesForService(String serviceName) async {
  final serviceId = serviceIds[serviceName];

  if (serviceId == null) {
    setState(() {
      errorMessage = 'لم يتم العثور على ID الخاص بهذه الخدمة';
    });
    return;
  }

  setState(() {
    isServiceLoading = true;
    errorMessage = null;
  });

  try {
    debugPrint('========== SERVICE FILTER ==========');
    debugPrint('Selected Service: $serviceName');
    debugPrint('Service ID: $serviceId');

    final branches =
        await _branchService.getBranchesForService(serviceId);

    debugPrint('Returned Branches: ${branches.length}');

    for (final branch in branches) {
      debugPrint('${branch.id} - ${branch.name}');
    }

    debugPrint('====================================');

    if (!mounted) return;

    setState(() {
      serviceFilteredBranches = branches;
      isServiceLoading = false;
    });
  } catch (e) {
    if (!mounted) return;

    setState(() {
      errorMessage = e.toString();
      isServiceLoading = false;
    });
  }
}
/*
  Future<void> loadBranchesForService(String serviceName) async {
    final serviceId = serviceIds[serviceName];

    if (serviceId == null) {
      setState(() {
        errorMessage = 'لم يتم العثور على ID الخاص بهذه الخدمة';
      });
      return;
    }

    setState(() {
      isServiceLoading = true;
      errorMessage = null;
    });

    try {
      final branches =
          await _branchService.getBranchesForService(serviceId);

      if (!mounted) return;

      setState(() {
        serviceFilteredBranches = branches;
        isServiceLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isServiceLoading = false;
      });
    }
  }*/

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<String> get regions {
    return allBranches
        .map((branch) => branch.region)
        .toSet()
        .toList();
  }

  List<String> get allServices {
    return allBranches
        .expand((branch) => branch.services)
        .map((service) => service.trim())
        .where((service) => service.isNotEmpty)
        .toSet()
        .toList();
  }

  List<Branch> get filteredBranches {
    final sourceBranches =
        selectedService == null
            ? allBranches
            : serviceFilteredBranches ?? [];

    return sourceBranches.where((branch) {
      final matchesSearch =
          branch.name.toLowerCase().contains(searchText.toLowerCase()) ||
          branch.region.toLowerCase().contains(searchText.toLowerCase());

      final matchesRegion =
          selectedRegion == null ||
          branch.region == selectedRegion;

      return matchesSearch && matchesRegion;
    }).toList();
  }

  void resetFilters() {
    setState(() {
      searchController.clear();
      searchText = '';
      selectedRegion = null;
      selectedService = null;
      selectedBranchId = null;
      serviceFilteredBranches = null;
      errorMessage = null;
    });
  }

  void openBranchDetails(Branch branch) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return BranchDetailsScreen(branch: branch);
        },
      ),
    );
  }

  Future<void> pickService() async {
    final pickedService = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: SafeArea(
            child: ListView(
              shrinkWrap: true,
              children: [
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'تصفية حسب الخدمة',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ListTile(
                  title: const Text(
                    'كل الخدمات',
                    textAlign: TextAlign.right,
                  ),
                  trailing: selectedService == null
                      ? const Icon(Icons.check)
                      : null,
                  onTap: () {
                    Navigator.pop(context, '');
                  },
                ),
                for (final service in allServices)
                  ListTile(
                    title: Text(
                      service,
                      textAlign: TextAlign.right,
                    ),
                    trailing: selectedService == service
                        ? const Icon(Icons.check)
                        : null,
                    onTap: () {
                      Navigator.pop(context, service);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );

    if (pickedService == null) return;

    if (pickedService.isEmpty) {
      setState(() {
        selectedService = null;
        serviceFilteredBranches = null;
        errorMessage = null;
      });
      return;
    }

    setState(() {
      selectedService = pickedService;
      selectedBranchId = null;
    });

    await loadBranchesForService(pickedService);
  }

  @override
  Widget build(BuildContext context) {
    final branches = filteredBranches;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'الفروع',
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${branches.length} من ${allBranches.length} فروع',
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textHint,
                ),
              ),
            ],
          ),
        ),
        body: isLoading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : errorMessage != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 48,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'حدث خطأ أثناء تحميل الفروع',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 12),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: selectedService == null
                                ? loadBranches
                                : () => loadBranchesForService(
                                      selectedService!,
                                    ),
                            child: const Text('إعادة المحاولة'),
                          ),
                        ],
                      ),
                    ),
                  )
                : Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          16,
                          8,
                          16,
                          0,
                        ),
                        child: BranchSearchField(
                          controller: searchController,
                          onChanged: (value) {
                            setState(() {
                              searchText = value;
                            });
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: ListMapToggle(
                                isMap: isMap,
                                onChanged: (value) {
                                  setState(() {
                                    isMap = value;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            buildServiceButton(),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      RegionChips(
                        regions: regions,
                        selected: selectedRegion,
                        onSelected: (value) {
                          setState(() {
                            selectedRegion = value;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: isServiceLoading
                            ? const Center(
                                child: CircularProgressIndicator(),
                              )
                            : branches.isEmpty
                                ? BranchEmptyState(
                                    onReset: resetFilters,
                                  )
                                : isMap
                                    ? buildMapView(branches)
                                    : buildListView(branches),
                      ),
                    ],
                  ),
      ),
    );
  }

  Widget buildServiceButton() {
    final isSelected = selectedService != null;

    return GestureDetector(
      onTap: pickService,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppColors.secondary
                : BranchColors.softBorder,
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.tune),
            const SizedBox(width: 6),
            Text(
              'الخدمة',
              style: TextStyle(
                color: isSelected
                    ? AppColors.secondary
                    : AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildListView(List<Branch> branches) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: branches.length,
      separatorBuilder: (context, index) {
        return const SizedBox(height: 12);
      },
      itemBuilder: (context, index) {
        final branch = branches[index];

        return BranchCard(
          branch: branch,
          onTap: () {
            openBranchDetails(branch);
          },
        );
      },
    );
  }

  Widget buildMapView(List<Branch> branches) {
    final selectedBranch = branches.firstWhere(
      (branch) => branch.id == selectedBranchId,
      orElse: () => branches.first,
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        StaticMapView(
          branches: branches,
          selectedId: selectedBranch.id,
          height: 340,
          onPinTap: (branch) {
            setState(() {
              selectedBranchId = branch.id;
            });
          },
        ),
        const SizedBox(height: 16),
        BranchCard(
          branch: selectedBranch,
          onTap: () {
            openBranchDetails(selectedBranch);
          },
        ),
      ],
    );
  }
}
