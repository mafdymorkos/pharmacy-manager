import 'package:flutter/material.dart';

class ProductActionsFab extends StatefulWidget {
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ProductActionsFab({
    super.key,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<ProductActionsFab> createState() => _ProductActionsFabState();
}

class _ProductActionsFabState extends State<ProductActionsFab>
    with SingleTickerProviderStateMixin {
  bool _isOpen = false;

  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
  }

  void _toggle() {
    setState(() {
      _isOpen = !_isOpen;
      _isOpen ? _controller.forward() : _controller.reverse();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required Color color,
    double offset = 0,
  }) {
    return Transform.translate(
      offset: Offset(0, -offset * _animation.value),
      child: Opacity(
        opacity: _animation.value,
        child: FloatingActionButton.extended(
          heroTag: label,
          onPressed: () {
            _toggle();
            onTap();
          },
          backgroundColor: color,
          icon: Icon(icon),
          label: Text(label),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      height: 260,
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          /// Edit Product
          _buildAction(
            icon: Icons.edit,
            label: 'Edit',
            color: Colors.orange,
            offset: 140,
            onTap: widget.onEdit,
          ),

          /// Delete Product
          _buildAction(
            icon: Icons.delete,
            label: 'Delete',
            color: Colors.red,
            offset: 210,
            onTap: widget.onDelete,
          ),

          /// Main FAB
          FloatingActionButton(
            heroTag: 'main_fab',
            onPressed: _toggle,
            child: AnimatedIcon(
              icon: AnimatedIcons.menu_close,
              progress: _animation,
            ),
          ),
        ],
      ),
    );
  }
}
