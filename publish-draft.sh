#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
repo='FruitaBus/FRUIT-Advanced-Tanks'
tag='v0.1.0'
[[ -f mod/modinfo.lua && -f release-assets/FRUIT-Advanced-Tanks-v0.1.0.sdz && -f README.md ]] || { echo 'Wrong folder or incomplete kit.' >&2; exit 1; }
grep -Fq "FRUITAdvancedTanks" mod/modinfo.lua || { echo 'Wrong mod.' >&2; exit 1; }
command -v gh >/dev/null || { echo 'Install GitHub CLI first.' >&2; exit 1; }
gh auth status
(cd release-assets && shasum -a 256 -c SHA256SUMS.txt)
# Create a private repository first, so rights can be reviewed before publication.
if [[ ! -d .git ]]; then
  if gh repo view "$repo" >/dev/null 2>&1; then echo "Repository already exists. Clone it and reconcile before pushing. No changes made." >&2; exit 1; fi
  git init -b main
  git add .
  git commit -m 'Initial Advanced Tanks Mod v0.1.0'
  gh repo create "$repo" --private --source=. --remote=origin --push --description 'F.R.U.I.T. Industries Advanced Tanks expansion for Zero-K'
else
  remote=$(git remote get-url origin 2>/dev/null || true)
  case "$remote" in "https://github.com/$repo"|"https://github.com/$repo.git"|"git@github.com:$repo.git") ;; *) echo "Unexpected origin: $remote. No changes made." >&2; exit 1;; esac
  [[ -z $(git status --porcelain) ]] || { echo 'Uncommitted files; review before continuing.' >&2; exit 1; }
  git push origin main
fi
if gh release view "$tag" --repo "$repo" >/dev/null 2>&1; then
  echo "Release already exists. No release changes made."
  gh release view "$tag" --repo "$repo" --web
  exit 0
fi
gh release create "$tag" release-assets/FRUIT-Advanced-Tanks-v0.1.0.sdz release-assets/FRUIT-Advanced-Tanks-v0.1.0-Source.zip release-assets/*.sha256 release-assets/SHA256SUMS.txt release-assets/START_HERE.txt release-assets/VALIDATION.txt --repo "$repo" --target main --title 'F.R.U.I.T Industries - Advanced Tanks Mod v.0.1.0' --notes-file RELEASE_NOTES.md --draft --prerelease --latest=false
gh release view "$tag" --repo "$repo" --web
