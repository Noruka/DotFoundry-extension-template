#!/usr/bin/env bash
# Da a la extensión su nombre después de «Use this template»: ./rename.sh Contoso.Sales [contoso.sales]
# Cambia MyCompany.MyExtension (proyecto, espacio de nombres, pruebas, traducciones), el id mycompany.myextension y el
# editor MyCompany. El id es el segundo argumento o, si falta, el nombre en minúsculas. Luego se borra a sí mismo.
set -euo pipefail
name="${1:?Uso: ./rename.sh Empresa.Extension [id]}"
id="${2:-$(echo "$name" | tr '[:upper:]' '[:lower:]')}"
publisher="${name%%.*}"
[[ "$name" =~ ^[A-Za-z_][A-Za-z0-9_]*(\.[A-Za-z_][A-Za-z0-9_]*)*$ ]] || { echo "Nombre no válido: $name" >&2; exit 1; }
[[ "$id" =~ ^[a-z0-9]+([._-][a-z0-9]+)*$ ]] || { echo "Id no válido (minúsculas, cifras, punto, guion): $id" >&2; exit 1; }

files=$(grep -rlI --exclude-dir=.git --exclude=rename.sh -e 'MyCompany' -e 'mycompany' .)
for f in $files; do
  sed -i.bak -e "s/MyCompany\.MyExtension/$name/g" -e "s/mycompany\.myextension/$id/g" -e "s/MyCompany/$publisher/g" "$f" && rm "$f.bak"
done
for f in $(find . -path ./.git -prune -o -name '*MyCompany.MyExtension*' -print | sort -r); do
  mv "$f" "$(dirname "$f")/$(basename "$f" | sed "s/MyCompany\.MyExtension/$name/g")"
done
rm -- "$0"
echo "Extensión $name (id $id) lista. Prueba: dotnet test --project $name.Tests"
