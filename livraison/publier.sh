#!/bin/bash
# Exécuté dans le dépôt public : assemble l'APK reçu, le contrôle et crée la release v<versionCode>.
set -euo pipefail
cd "$(dirname "$0")"
code=$(cat code.txt) titre=$(cat titre.txt) apk="$(cat fichier.txt)"
[[ $code =~ ^[1-9][0-9]{0,8}$ ]] || { echo "versionCode incorrect : $code" >&2; exit 1; }
cat morceau-* > "$apk"
echo "$(cat sha256.txt)  $apk" | sha256sum -c -
if gh release view "v$code" --json tagName >/dev/null 2>&1; then
  gh release upload "v$code" "$apk" --clobber
else
  gh release create "v$code" "$apk" --title "$titre" --notes-file nouveautes.md --target main --latest
fi
# On garde les 5 dernières versions.
gh release list --limit 100 --json tagName,createdAt --jq 'sort_by(.tagName | ltrimstr("v") | tonumber? // 0) | reverse | .[5:] | .[].tagName' \
  | while read -r t; do gh release delete "$t" --yes --cleanup-tag; done
