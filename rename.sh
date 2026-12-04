#!/usr/bin/env bash
# Names the extension after "Use this template": ./rename.sh Contoso.Sales [contoso.sales]
# Replaces MyCompany.MyExtension (project, namespace, tests, translations), the id mycompany.myextension and the
# publisher MyCompany. The id is the second argument or, if missing, the name in lowercase. Then it deletes itself.
set -euo pipefail
name="${1:?Usage: ./rename.sh Company.Extension [id]}"
id="${2:-$(echo "$name" | tr '[:upper:]' '[:lower:]')}"
publisher="${name%%.*}"
[[ "$name" =~ ^[A-Za-z_][A-Za-z0-9_]*(\.[A-Za-z_][A-Za-z0-9_]*)*$ ]] || { echo "Invalid name: $name" >&2; exit 1; }
[[ "$id" =~ ^[a-z0-9]+([._-][a-z0-9]+)*$ ]] || { echo "Invalid id (lowercase letters, digits, dot, dash): $id" >&2; exit 1; }

files=$(grep -rlI --exclude-dir=.git --exclude=rename.sh -e 'MyCompany' -e 'mycompany' .)
for f in $files; do
  sed -i.bak -e "s/MyCompany\.MyExtension/$name/g" -e "s/mycompany\.myextension/$id/g" -e "s/MyCompany/$publisher/g" "$f" && rm "$f.bak"
done
for f in $(find . -path ./.git -prune -o -name '*MyCompany.MyExtension*' -print | sort -r); do
  mv "$f" "$(dirname "$f")/$(basename "$f" | sed "s/MyCompany\.MyExtension/$name/g")"
done
rm -- "$0"
echo "Extension $name (id $id) is ready. Test it with: dotnet test --project $name.Tests"
