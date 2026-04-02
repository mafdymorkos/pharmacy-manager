import 'package:flutter/material.dart';
import 'package:pharmacy_manager/models/batch_model.dart';

class BatchListItem extends StatelessWidget {
  final BatchModel batch;
  final DateTime expiry;
  final double quantity;
  final double cost;

  final bool expiringSoon;
  final bool isExpired;
  final bool isOutOfStock;
  final bool isPaused;

  final void Function(bool)? onTogglePause;
  final VoidCallback? onClearBatch;

  const BatchListItem({
    super.key,
    required this.batch,
    required this.expiry,
    required this.quantity,
    required this.cost,
    required this.expiringSoon,
    required this.isExpired,
    required this.isOutOfStock,
    required this.isPaused,
    this.onTogglePause,
    this.onClearBatch,
  });

  @override
  Widget build(BuildContext context) {
    Color iconColor = Colors.blue;
    Color pauseColor = const Color.fromARGB(0, 155, 39, 176);
    String statusText = '';
    String pauseStatusText = '';
    IconData? trailingIcon;
    IconData? pauseIcon;

    if (isExpired) {
      iconColor = Colors.red;
      statusText = 'Expired';
      trailingIcon = Icons.cancel;
    } else if (isPaused) {
      pauseColor = Colors.purple;
      pauseStatusText = 'Paused';
      pauseIcon = Icons.pause_circle;
    } else if (isOutOfStock) {
      iconColor = Colors.grey;
      statusText = 'Out of Stock';
      trailingIcon = Icons.remove_shopping_cart;
    } else if (expiringSoon) {
      iconColor = Colors.orange;
      statusText = 'Expiring Soon';
      trailingIcon = Icons.warning;
    }

    return Card(
      color: isPaused ? Colors.purple.shade50 : null,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2, color: iconColor, size: 28),
            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Qty: $quantity',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: isOutOfStock ? Colors.grey : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('Expiry: ${expiry.day}/${expiry.month}/${expiry.year}'),
                  Text('Cost: $cost EGP'),
                  if (statusText.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        statusText,
                        style: TextStyle(
                          color: iconColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  if (pauseStatusText.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        pauseStatusText,
                        style: TextStyle(
                          color: pauseColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (trailingIcon != null) Icon(trailingIcon, color: iconColor),

                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Pause?'),
                    Switch(
                      value: isPaused,
                      onChanged: (value) {
                        if (onTogglePause != null) {
                          onTogglePause!(value);
                        }
                      },
                    ),
                  ],
                ),

                if (pauseIcon != null) Icon(pauseIcon, color: pauseColor),

                const SizedBox(height: 8),

                if (!isOutOfStock)
                  TextButton.icon(
                    onPressed: onClearBatch,
                    icon: const Icon(Icons.cleaning_services, color: Colors.red),
                    label: const Text(
                      'Clear',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}