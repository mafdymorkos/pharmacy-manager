import 'package:flutter/material.dart';
import 'package:pharmacy_manager/features/pharmacy/presentation/pharmacy_list_screen.dart';

class AppScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final Widget? floatingActionButton;
  final bool isMainScreen;
  final Widget? bottomNavigationBar;

  const AppScaffold({
    super.key,
    required this.title,
    required this.body,
    this.floatingActionButton,
    this.isMainScreen = false,
    this.bottomNavigationBar,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(title),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const PharmacyListScreen()),
                (route) => false,
              );
            },
            icon: const Icon(Icons.home_rounded),
          ),
        ],

        // Back button يظهر بس لو مش main screen
        leading:
            isMainScreen
                ? null
                : IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
      ),
      bottomNavigationBar: bottomNavigationBar,

      body: body,
      floatingActionButton: floatingActionButton,
    );
  }
}
