import 'dart:io';

void fixImports(String filePath) {
  final file = File(filePath);
  if (!file.existsSync()) return;

  String content = file.readAsStringSync();
  bool changed = false;

  final replacements = {
    // For main_nav_shell.dart
    "import '../constants/app_colors.dart';": "import '../../constants/app_colors.dart';",
    "import '../../screens/home/dashboard_screen.dart';": "import '../../../screens/home/dashboard_screen.dart';",
    "import '../../screens/analysis/analysis_screen.dart';": "import '../../../screens/analysis/analysis_screen.dart';",
    "import '../../screens/recommendation/recommendation_screen.dart';": "import '../../../screens/recommendation/recommendation_screen.dart';",
    "import '../../screens/progress/progress_screen.dart';": "import '../../../screens/progress/progress_screen.dart';",
    "import '../../screens/profile/profile_screen.dart';": "import '../../../screens/profile/profile_screen.dart';",
    "import '../services/notification_service.dart';": "import '../../services/notification_service.dart';",

    // For network_banner_wrapper.dart
    "import '../providers/network_provider.dart';": "import '../../providers/network_provider.dart';",

    // General replacements if they didn't match the exact string above (just in case)
  };

  for (final entry in replacements.entries) {
    if (content.contains(entry.key)) {
      content = content.replaceAll(entry.key, entry.value);
      changed = true;
    }
  }

  if (changed) {
    file.writeAsStringSync(content);
    print('Fixed imports in \$filePath');
  }
}

void main() {
  fixImports('lib/core/widgets/layout/main_nav_shell.dart');
  fixImports('lib/core/widgets/layout/network_banner_wrapper.dart');
  fixImports('lib/core/widgets/common/app_text_field.dart');
  fixImports('lib/core/widgets/common/primary_button.dart');
  fixImports('lib/core/widgets/auth/social_login_button.dart');
}
