import 'package:flutter/material.dart';

import 'package:linguabridge/features/conversation/presentation/widgets/swap_button.dart';

class SplitPane extends StatelessWidget {
  const SplitPane({
    super.key,
    required this.childA,
    required this.childB,
    required this.onSwap,
  });

  final Widget childA;
  final Widget childB;
  final VoidCallback onSwap;

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    final bool isLandscape = size.width >= size.height;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Flex(
              direction: isLandscape ? Axis.horizontal : Axis.vertical,
              children: <Widget>[
                Expanded(child: childA),
                Container(
                  width: isLandscape ? 1 : null,
                  height: isLandscape ? null : 1,
                  color: colorScheme.outlineVariant,
                ),
                Expanded(child: childB),
              ],
            ),
            Positioned(
              left: isLandscape ? (constraints.maxWidth - 46) / 2 : null,
              top: isLandscape ? (constraints.maxHeight - 46) / 2 : (constraints.maxHeight - 46) / 2,
              right: isLandscape ? null : (constraints.maxWidth - 46) / 2,
              child: SwapButton(onTap: onSwap),
            ),
          ],
        );
      },
    );
  }
}
