import os
import re

lib_dir = "d:/INFINIT LEARNING/glucare_app_pribadi/lib"
package_name = "glucare_app"

# 1. Build map of filename -> absolute package path
file_map = {}
for root, dirs, files in os.walk(lib_dir):
    for f in files:
        if f.endswith(".dart"):
            full_path = os.path.join(root, f).replace("\\", "/")
            # e.g., d:/.../lib/ui/screens/home/dashboard_screen.dart -> package:glucare_app/ui/screens/home/dashboard_screen.dart
            rel_path = full_path.split("/lib/")[1]
            pkg_path = f"package:{package_name}/{rel_path}"
            file_map[f] = pkg_path

# 2. Regex to find internal imports
# Matches import '...', import "..." where it's relative or package:glucare_app
# It will NOT match package:flutter/... or package:google_fonts/...
import_pattern = re.compile(r"""import\s+['"]((?:\./|\.\./|package:glucare_app/)[^'"]+)['"]""")

def replace_import(match):
    imported_path = match.group(1)
    basename = imported_path.split('/')[-1]
    
    if basename in file_map:
        return f"import '{file_map[basename]}'"
    else:
        # If not found (maybe it was deleted?), leave it as is
        return match.group(0)

# 3. Apply to all files
updated_files = 0
for root, dirs, files in os.walk(lib_dir):
    for f in files:
        if f.endswith(".dart"):
            full_path = os.path.join(root, f)
            with open(full_path, "r", encoding="utf-8") as file:
                content = file.read()
            
            new_content = import_pattern.sub(replace_import, content)
            
            if new_content != content:
                with open(full_path, "w", encoding="utf-8") as file:
                    file.write(new_content)
                updated_files += 1

print(f"Updated imports in {updated_files} files.")
