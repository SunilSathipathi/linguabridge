import 'package:flutter/material.dart';

class SwapButton extends StatefulWidget {
  const SwapButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  State<SwapButton> createState() => _SwapButtonState();
}

class _SwapButtonState extends State<SwapButton> {
  double _turns = 0;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      label: 'Swap the two languages, button',
      child: Material(
        color: colorScheme.surfaceContainerHigh,
        shape: const CircleBorder(),
        elevation: 1,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () {
            setState(() {
              _turns += 0.5;
            });
            widget.onTap();
          },
          child: SizedBox(
            width: 46,
            height: 46,
            child: Center(
              child: AnimatedRotation(
                turns: _turns,
                duration: const Duration(milliseconds: 300),
                child: Icon(
                  Icons.swap_vert_rounded,
                  size: 24,
                  color: colorScheme.primary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
