import 'package:flutter/material.dart';

class ServiceModel {
  String name;
  String category;
  String description;
  String bookingMethod;
  String processingDuration;
  double fee;
  List<String> requiredDocuments;
  List<String> eligibilityConditions;
  List<String> steps;
  String iconPath;

  ServiceModel({
    required this.name,
    required this.category,
    required this.description,
    required this.bookingMethod,
    required this.processingDuration,
    required this.fee,
    required this.requiredDocuments,
    required this.eligibilityConditions,
    required this.steps,
    required this.iconPath,
  });
}
