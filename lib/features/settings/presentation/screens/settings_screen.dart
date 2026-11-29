import 'package:idre/features/settings/presentation/widgets/theme_segmented_button.dart';
import 'package:material_ui/material_ui.dart';

class SettingsScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Settings'),
            SizedBox(height: 16),
            ThemeSegmentedButton(),
          ],
        ),
      ),
    );
  }
}
