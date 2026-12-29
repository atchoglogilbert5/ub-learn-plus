import 'package:flutter/material.dart';
import 'package:ub_content/ub_content.dart';

// Placeholder: lists the shared courses until the quiz screens are designed.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListView(padding: const EdgeInsets.all(16), children: [
        for (final course in courses)
          ListTile(
            leading: Image.asset(course.image, package: contentPackage, width: 80, excludeFromSemantics: true),
            title: Text(course.title),
            subtitle: const Text('No quiz yet'),
          ),
      ]),
    ),
  );
}
