#!/bin/sh
# Prints seven characters, oldest day first and today last: 1 = you committed that day, 0 = you didn't.
# Reads only local git history in ~/Projects and ~/rice-dotfiles. No network.
me="$(git config --global user.email)"; [ -n "$me" ] || exit 1
days="$(find "$HOME/Projects" "$HOME/rice-dotfiles" -maxdepth 4 -name node_modules -prune -o -name .git -print 2>/dev/null | while IFS= read -r g; do
  git --no-pager -C "$(dirname "$g")" log --all --no-show-signature --since='8 days ago' --fixed-strings --author="$me" --format=%cd --date=format-local:%F 2>/dev/null
done | sort -u)"
out=""
for i in 6 5 4 3 2 1 0; do case "$days" in *"$(date -d "$i days ago" +%F)"*) out="${out}1";; *) out="${out}0";; esac; done
echo "$out"
