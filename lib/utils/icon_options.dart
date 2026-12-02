import 'package:flutter/material.dart';

/// Icons are stored in Firestore as a String key and mapped back to IconData.
const Map<String, IconData> serviceIcons = {
  'build': Icons.build,
  'cleaning': Icons.cleaning_services,
  'plumbing': Icons.plumbing,
  'electrical': Icons.electrical_services,
  'car': Icons.car_repair,
  'laptop': Icons.laptop_mac,
  'delivery': Icons.local_shipping,
  'design': Icons.design_services,
  'health': Icons.medical_services,
  'school': Icons.school,
  'food': Icons.restaurant,
  'camera': Icons.camera_alt,
};

IconData iconFor(String key) => serviceIcons[key] ?? Icons.miscellaneous_services;

final RegExp emailRegex = RegExp(r'^[\w\.\-+]+@([\w\-]+\.)+[\w\-]{2,}$');
