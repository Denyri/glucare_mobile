import re

file_path = "d:/INFINIT LEARNING/glucare_app_pribadi/lib/main.dart"

with open(file_path, "r", encoding="utf-8") as f:
    content = f.read()

content = content.replace("import 'screens/", "import 'package:glucare_app/ui/screens/")
content = content.replace("import 'core/services/", "import 'package:glucare_app/logic/services/")

with open(file_path, "w", encoding="utf-8") as f:
    f.write(content)

print("Fixed main.dart imports")
