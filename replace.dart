import 'dart:io';

void main() {
  final dir = Directory('lib');
  if (!dir.existsSync()) return;

  final replacements = {
    'AppColors.mainBlue': 'AppColors.primary',
    'AppColors.textDark': 'AppColors.textPrimary',
    'AppColors.textMedium': 'AppColors.textSecondary',
    'AppColors.mainRed': 'AppColors.error',
    'AppColors.bgGray': 'AppColors.background',
    'AppColors.bgLightBlue': 'AppColors.background',
    'AppColors.lightBlueBg': 'AppColors.tertiary',
    'AppColors.settingsBg': 'AppColors.background',
  };

  final entities = dir.listSync(recursive: true);
  for (var entity in entities) {
    if (entity is File && entity.path.endsWith('.dart')) {
      var content = entity.readAsStringSync();
      var changed = false;
      replacements.forEach((key, value) {
        if (content.contains(key)) {
          content = content.replaceAll(key, value);
          changed = true;
        }
      });
      if (changed) {
        entity.writeAsStringSync(content);
        print('Updated \${entity.path}');
      }
    }
  }
}
