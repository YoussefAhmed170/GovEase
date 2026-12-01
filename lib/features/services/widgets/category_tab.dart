import 'package:flutter/material.dart';
import 'package:gov_ease/features/services/data/sample_categories.dart';

class CategoryTab extends StatelessWidget {
  final String selectedCategory;
  final ValueChanged<String> onCategorySelect;

  const CategoryTab({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelect,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 45,
      width: double.infinity,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        reverse: true,
        itemCount: sampleCategories.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(left: 8, right: 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {
                onCategorySelect(sampleCategories[index]);
              },
              child: Container(
                decoration: BoxDecoration(
                  color: (selectedCategory == sampleCategories[index]
                      ? Color(0xFF16324F)
                      : Colors.white),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    style: BorderStyle.solid,
                    color: Colors.grey,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(
                    top: 10,
                    bottom: 10,
                    right: 20,
                    left: 20,
                  ),
                  child: Text(
                    sampleCategories[index],
                    style: TextStyle(
                      color: (selectedCategory == sampleCategories[index]
                          ? Colors.white
                          : Colors.black),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
