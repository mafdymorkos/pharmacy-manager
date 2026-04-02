import 'package:flutter/material.dart';

class CustomAddFlatingBTN extends StatelessWidget {
  final WidgetBuilder destination;
  const CustomAddFlatingBTN({
    super.key,
    required this.destination,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: destination),
        );
      },
      child: const Icon(Icons.add),
    );
  }
}