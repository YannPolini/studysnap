import 'package:material_ui/material_ui.dart';

class AppPage extends StatelessWidget {
  final List<Widget> children;

  const AppPage({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
            children: children,
          ),
        ),
      ),
    );
  }
}
