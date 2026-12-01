import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';

import 'package:gov_ease/features/services/data/sample_categories.dart';

import 'package:gov_ease/features/services/models/service_model.dart';
import 'package:gov_ease/features/services/screens/service_details_screen.dart';
import 'package:gov_ease/features/services/widgets/category_tab.dart';
import 'package:gov_ease/features/services/widgets/service_card.dart';
import 'package:gov_ease/features/services/data/services_repository.dart';

class ServicesCatalogScreen extends StatefulWidget {
  const ServicesCatalogScreen({super.key});

  @override
  State<ServicesCatalogScreen> createState() => _ServicesCatalogState();
}

class _ServicesCatalogState extends State<ServicesCatalogScreen> {
  final FocusNode _searchFocusNode = FocusNode();
  String _category = "الكل";
  String _searchText = "";
  List<ServiceModel> _services = [];
  bool _isLoading = true;
  final searchController = TextEditingController();

  Future<void> _loadServices() async {
    try {
      final services = await ServicesRepository().getServices();

      if (!mounted) return;

      setState(() {
        _services = services;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Failed to load services: $e');

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadServices();
  }

  @override
  void dispose() {
    searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    List<ServiceModel> filterdServices = _category == "الكل"
        ? _services
        : _services.where((element) => element.category == _category).toList();
    if (_searchText.isNotEmpty) {
      filterdServices = filterdServices
          .where((element) => element.name.contains(_searchText))
          .toList();
    }
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Align(
          alignment: AlignmentGeometry.centerRight,
          child: Text(
            "الخدمات الحكومية",
            style: TextStyle(
              fontSize: 24,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          spacing: 20,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              " ${_services.length} خدمة في ${sampleCategories.length - 1} جهات ",
              textDirection: TextDirection.rtl,
              style: TextStyle(color: AppColors.textHint),
            ),
            TextField(
              onTapOutside: (event) => FocusScope.of(context).unfocus(),
              focusNode: _searchFocusNode,
              controller: searchController,
              onChanged: (value) => setState(() {
                _searchText = value;
              }),
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(
                hintTextDirection: TextDirection.rtl,
                hintText: "ابحث باسم الخدمة",
                hintStyle: TextStyle(color: AppColors.textHint),
                suffixIcon: Icon(Icons.search_rounded),
                prefixIcon: _searchText.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          setState(() {
                            searchController.clear();
                            _searchText = "";
                          });
                        },
                        icon: Icon(Icons.close),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey),
                ),
              ),
            ),
            CategoryTab(
              selectedCategory: _category,
              onCategorySelect: (value) {
                setState(() {
                  _category = value;
                });
              },
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filterdServices.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.only(top: 50),
                      child: SingleChildScrollView(
                        child: Column(
                          spacing: 20,
                          children: [
                            CircleAvatar(
                              radius: 30,
                              backgroundColor: AppColors.iconBackground,
                              child: Image.asset(
                                "assets/services_images/Search X Icon.png",
                                width: 30,
                                height: 30,
                                fit: .contain,
                              ),
                            ),
                            Text(
                              "لا توجد خدمات مطابقة",
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 20,
                              ),
                            ),
                            SizedBox(
                              width: 300,
                              child: Text(
                                " لم نجد نتائج ل '${_searchText}' جرب كلمة اخري او تصفح كل الخدمات",
                                textDirection: TextDirection.rtl,
                                textAlign: TextAlign.center,
                                style: TextStyle(color: AppColors.textHint),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: filterdServices.length,
                      itemBuilder: (context, index) {
                        final service = filterdServices[index];

                        final bool categoryChanged =
                            index == 0 ||
                            filterdServices[index].category !=
                                filterdServices[index - 1].category;

                        return Padding(
                          padding: const EdgeInsets.only(top: 8, bottom: 8),
                          child: Column(
                            textDirection: TextDirection.rtl,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (categoryChanged)
                                Text(
                                  service.category,
                                  style: TextStyle(
                                    color: AppColors.textHint,
                                    fontSize: 18,
                                  ),
                                ),

                              InkWell(
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          ServiceDetailsScreen(
                                            service: service,
                                          ),
                                    ),
                                  );
                                  _searchFocusNode.unfocus();
                                },
                                child: ServiceCard(service: service),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
