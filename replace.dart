import 'package:path/path.dart' as p;
import 'dart:io';

void main() {
  final dir = Directory('lib');
  int updated = 0;
  for (final entity in dir.listSync(recursive: true)) {
    if (entity is File && entity.path.endsWith('.dart')) {
      final content = entity.readAsStringSync();
      var newContent = content;
      newContent = newContent.replaceAll('المصروفات', 'الخرج');
      newContent = newContent.replaceAll('المصروف', 'الخرج');
      newContent = newContent.replaceAll('مصروف', 'خرج');
      
      if (content != newContent) {
        entity.writeAsStringSync(newContent);
        print('Updated ${entity.path}');
        updated++;
      }
    }
  }
  print('Total updated: $updated files.');
}
