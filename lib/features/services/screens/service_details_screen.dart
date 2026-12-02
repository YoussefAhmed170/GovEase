import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';
import 'package:gov_ease/features/booking/screens/booking_screen.dart';
import 'package:gov_ease/features/branches/data/branch_service.dart';
import 'package:gov_ease/features/branches/models/branch_model.dart';
import 'package:gov_ease/features/branches/screens/branch_details_screen.dart';
import 'package:gov_ease/features/branches/screens/branches_screen.dart';
import 'package:gov_ease/features/services/models/service_model.dart';

class ServiceDetailsScreen extends StatefulWidget {
  final ServiceModel service;
  const ServiceDetailsScreen({super.key, required this.service});

  @override
  State<ServiceDetailsScreen> createState() => _ServiceDetailsScreenState();
}

class _ServiceDetailsScreenState extends State<ServiceDetailsScreen> {
  int selectedDocsCount = 0;
  List<bool> selectedDocs = [];
  late Future<List<Branch>> _branchesFuture;

  Future<List<Branch>> _loadBranches() {
    return BranchService().getBranchesForService(widget.service.id);
  }

  @override
  void initState() {
    super.initState();
    selectedDocs = List.filled(widget.service.requiredDocuments.length, false);
    _branchesFuture = _loadBranches();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Row(
          spacing: 10,
          textDirection: TextDirection.rtl,
          children: [
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: Icon(Icons.arrow_forward_ios),
            ),
            Text(
              "تفاصيل الخدمة",
              style: TextStyle(color: AppColors.textPrimary),
            ),
          ],
        ),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SizedBox(
          width: double.infinity,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              textDirection: TextDirection.rtl,
              spacing: 10,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: AppColors.iconBackground,
                  ),
                  child: SizedBox(
                    child: Image.asset(
                      widget.service.iconPath,
                      width: 26,
                      height: 26,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                Text(
                  widget.service.category,
                  style: TextStyle(color: AppColors.secondary, fontSize: 13),
                ),
                Text(
                  widget.service.name,
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 24),
                ),
                Text(
                  textAlign: TextAlign.right,
                  widget.service.description,
                  style: TextStyle(color: AppColors.textHint),
                ),
                Container(
                  height: 72,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: Colors.white,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(15.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      textDirection: TextDirection.rtl,
                      children: [
                        Column(
                          children: [
                            Text(
                              "الرسوم",
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textHint,
                              ),
                            ),
                            Text(
                              '${widget.service.fee} جنيه',
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: double.infinity,
                          child: VerticalDivider(thickness: 1),
                        ),
                        Column(
                          children: [
                            Text(
                              "مدة الانجاز",
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textHint,
                              ),
                            ),
                            Text(
                              widget.service.processingDuration,
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: double.infinity,
                          child: VerticalDivider(thickness: 1),
                        ),
                        Column(
                          children: [
                            Text(
                              "طريقة الحجز",
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textHint,
                              ),
                            ),
                            Text(
                              widget.service.bookingMethod,
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: Colors.white,
                  ),
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Column(
                        children: [
                          ExpansionTile(
                            expandedAlignment: Alignment.centerRight,
                            expandedCrossAxisAlignment:
                                CrossAxisAlignment.start,
                            leading: Image.asset(
                              "assets/services_images/File Text Icon.png",
                            ),
                            title: Text(
                              "المستندات المطلوبة",
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 18,
                              ),
                            ),
                            subtitle: Text(
                              '$selectedDocsCount / ${widget.service.requiredDocuments.length} جاهزة',
                              style: TextStyle(fontSize: 12),
                            ),
                            shape: RoundedRectangleBorder(
                              side: BorderSide.none,
                            ),
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(right: 16),
                                child: Text(
                                  "ضع علامة على ما جهّزته لتتأكد من اكتمال ملفك",
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textHint,
                                  ),
                                ),
                              ),
                              Column(
                                children: [
                                  for (
                                    int index = 0;
                                    index < selectedDocs.length;
                                    index++
                                  )
                                    CheckboxListTile(
                                      value: selectedDocs[index],
                                      title: Text(
                                        widget.service.requiredDocuments[index],
                                        style: TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 14,
                                        ),
                                      ),
                                      onChanged: (value) {
                                        if (!selectedDocs[index]) {
                                          setState(() {
                                            selectedDocs[index] = true;
                                            selectedDocsCount++;
                                          });
                                        } else {
                                          setState(() {
                                            selectedDocs[index] = false;
                                            selectedDocsCount--;
                                          });
                                        }
                                      },
                                    ),
                                ],
                              ),
                            ],
                          ),
                          Divider(thickness: 1),
                          ExpansionTile(
                            expandedAlignment: Alignment.centerRight,
                            expandedCrossAxisAlignment:
                                CrossAxisAlignment.start,
                            shape: RoundedRectangleBorder(
                              side: BorderSide.none,
                            ),
                            leading: Image.asset(
                              "assets/services_images/Shield Check Icon.png",
                            ),
                            title: Text(
                              "الأهلية والشروط",
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 18,
                              ),
                            ),
                            children: [
                              Column(
                                children: [
                                  for (
                                    int index = 0;
                                    index <
                                        widget
                                            .service
                                            .eligibilityConditions
                                            .length;
                                    index++
                                  )
                                    Padding(
                                      padding: const EdgeInsets.only(right: 16),
                                      child: Text(
                                        widget
                                            .service
                                            .eligibilityConditions[index],
                                        style: TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                          Divider(thickness: 1),
                          ExpansionTile(
                            expandedAlignment: Alignment.centerRight,
                            expandedCrossAxisAlignment:
                                CrossAxisAlignment.start,
                            shape: RoundedRectangleBorder(
                              side: BorderSide.none,
                            ),
                            leading: Image.asset(
                              'assets/services_images/List Ordered Icon.png',
                            ),
                            title: Text(
                              "خطوات الإجراء",
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 18,
                              ),
                            ),
                            children: [
                              for (
                                int index = 0;
                                index < widget.service.steps.length;
                                index++
                              )
                                Padding(
                                  padding: const EdgeInsets.only(right: 16),
                                  child: Text(
                                    '${index + 1}- ${widget.service.steps[index]}',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Text(
                  "فروع تقدّم هذه الخدمة",
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 18,
                  ),
                ),
                FutureBuilder<List<Branch>>(
                  future: _branchesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Column(
                          children: [
                            const Text(
                              'تعذر تحميل الفروع',
                              textAlign: TextAlign.center,
                            ),
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _branchesFuture = _loadBranches();
                                });
                              },
                              child: const Text('إعادة المحاولة'),
                            ),
                          ],
                        ),
                      );
                    }

                    final branches = snapshot.data ?? [];

                    return Column(
                      children: [
                        for (Branch branch in branches)
                          Directionality(
                            textDirection: TextDirection.rtl,
                            child: ListTile(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => BranchDetailsScreen(
                                      branch: branch,
                                      service: widget.service,
                                    ),
                                  ),
                                );
                              },
                              leading: Image.asset(
                                "assets/services_images/Map Pin Icon.png",
                              ),
                              title: Text(
                                branch.name,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              subtitle: Text(
                                '${branch.distanceKm}',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              trailing: Icon(Icons.arrow_forward_ios),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
          ),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BookingScreen(service: widget.service),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                  ),
                  child: const Text(
                    'احجز هذه الخدمة',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BranchesScreen(service: widget.service),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(),
                  child: const Text(
                    'ابحث عن فرع',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
