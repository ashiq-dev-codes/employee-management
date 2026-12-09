import 'package:employee_management/shared/constant/constants.dart';
import 'package:material_ui/material_ui.dart';

/// One row of a grid whose cells grow with their content (nothing is clipped at
/// large text sizes). Cells in a row share the tallest cell's height.
class AdaptiveRow extends StatelessWidget {
  const AdaptiveRow({super.key, required this.columns, required this.children});

  final int columns;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final cells = [
      for (var i = 0; i < columns; i++)
        Expanded(child: i < children.length ? children[i] : const SizedBox()),
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: kGap),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: kGap,
          children: cells,
        ),
      ),
    );
  }
}
