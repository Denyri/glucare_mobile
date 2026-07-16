import re

auth_service_path = "d:/INFINIT LEARNING/glucare_app_pribadi/lib/logic/services/auth_service.dart"
auth_provider_path = "d:/INFINIT LEARNING/glucare_app_pribadi/lib/logic/providers/auth_provider.dart"

with open(auth_service_path, "r", encoding="utf-8") as f:
    content = f.read()
content = content.replace("import 'custom_user.dart';", "import 'package:glucare_app/data/models/custom_user.dart';")
with open(auth_service_path, "w", encoding="utf-8") as f:
    f.write(content)

with open(auth_provider_path, "r", encoding="utf-8") as f:
    content = f.read()
content = content.replace("import 'auth_service.dart';", "import 'package:glucare_app/logic/services/auth_service.dart';")
content = content.replace("import 'custom_user.dart';", "import 'package:glucare_app/data/models/custom_user.dart';")
with open(auth_provider_path, "w", encoding="utf-8") as f:
    f.write(content)

print("Fixed auth service and provider imports")
