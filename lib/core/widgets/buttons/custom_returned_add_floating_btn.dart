import 'package:flutter/material.dart';

class CustomReturnedAddFlatingBTN extends StatelessWidget {
  final WidgetBuilder destination;
  final VoidCallback? onReturn;
  const CustomReturnedAddFlatingBTN({
    super.key,
    required this.destination, this.onReturn,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      child: const Icon(Icons.add),

      onPressed: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: destination,
          ),
        );

        if (onReturn != null) {
          onReturn!();
        }
      },
    );
  }
}