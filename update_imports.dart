import 'dart:io';

void main() {
  final directory = Directory('lib');
  final files = directory.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'));

  int updatedFiles = 0;

  for (final file in files) {
    String content = file.readAsStringSync();
    bool changed = false;

    // Mapping of old imports to new imports.
    // Note: Since we don't know the exact relative path depth, we can just replace the trailing part of the path,
    // assuming they are imported as something like `../../core/widgets/app_text_field.dart`.

    final replacements = {
      'core/widgets/social_login_button.dart': 'core/widgets/auth/social_login_button.dart',
      'core/widgets/app_text_field.dart': 'core/widgets/common/app_text_field.dart',
      'core/widgets/primary_button.dart': 'core/widgets/common/primary_button.dart',
      'core/widgets/app_bottom_nav.dart': 'core/widgets/layout/app_bottom_nav.dart',
      'core/widgets/main_nav_shell.dart': 'core/widgets/layout/main_nav_shell.dart',
      'core/widgets/network_banner_wrapper.dart': 'core/widgets/layout/network_banner_wrapper.dart',
      
      // Also handle absolute package imports if any
      'package:glucare_app/core/widgets/social_login_button.dart': 'package:glucare_app/core/widgets/auth/social_login_button.dart',
      'package:glucare_app/core/widgets/app_text_field.dart': 'package:glucare_app/core/widgets/common/app_text_field.dart',
      'package:glucare_app/core/widgets/primary_button.dart': 'package:glucare_app/core/widgets/common/primary_button.dart',
      'package:glucare_app/core/widgets/app_bottom_nav.dart': 'package:glucare_app/core/widgets/layout/app_bottom_nav.dart',
      'package:glucare_app/core/widgets/main_nav_shell.dart': 'package:glucare_app/core/widgets/layout/main_nav_shell.dart',
      'package:glucare_app/core/widgets/network_banner_wrapper.dart': 'package:glucare_app/core/widgets/layout/network_banner_wrapper.dart',
    };

    for (final entry in replacements.entries) {
      if (content.contains(entry.key)) {
        content = content.replaceAll(entry.key, entry.value);
        changed = true;
      }
    }

    if (changed) {
      file.writeAsStringSync(content);
      updatedFiles++;
      print('Updated ${file.path}');
    }
  }

  print('Total files updated: \$updatedFiles');
}
