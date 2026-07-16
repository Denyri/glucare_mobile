import os
import re

lib_dir = "d:/INFINIT LEARNING/glucare_app_pribadi/lib"
package_name = "glucare_app"

file_map = {}
for root, dirs, files in os.walk(lib_dir):
    for f in files:
        if f.endswith(".dart"):
            full_path = os.path.join(root, f).replace("\\", "/")
            rel_path = full_path.split("/lib/")[1]
            pkg_path = f"package:{package_name}/{rel_path}"
            file_map[f] = pkg_path

# Match ANY import 'filename.dart' inside ui/screens/auth
auth_dir = os.path.join(lib_dir, "ui", "screens", "auth")
for f in os.listdir(auth_dir):
    if not f.endswith(".dart"):
        continue
    full_path = os.path.join(auth_dir, f)
    with open(full_path, "r", encoding="utf-8") as file:
        content = file.read()
    
    # replace import 'controller or service' with absolute
    def replacer(match):
        basename = match.group(1)
        if basename in file_map:
            return f"import '{file_map[basename]}'"
        return match.group(0)

    new_content = re.sub(r"""import\s+['"]([^/]+(?:_controller|_service)\.dart)['"]""", replacer, content)
    
    if new_content != content:
        with open(full_path, "w", encoding="utf-8") as file:
            file.write(new_content)
        print(f"Updated {f}")
