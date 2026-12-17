#!/usr/bin/bash

user_themes=$HOME/.config/omarchy/themes
stock_themes=$OMARCHY_PATH/themes

while IFS= read -r name; do
  [[ -n $name && $name != */* && $name != . && $name != .. ]] || continue
  colors=$user_themes/$name/colors.toml
  if [[ ! -f $colors && -d $stock_themes/$name && ! -f $user_themes/$name/light.mode ]]; then
    colors=$stock_themes/$name/colors.toml
  fi

  mode=$(omarchy-theme-color --file "$colors" mode dark)
  [[ $mode == light ]] || mode=dark
  origin=stock
  [[ ! -d $user_themes/$name || -d $stock_themes/$name ]] || origin=custom
  printf '%s\t%s\t%s\n' "$name" "$mode" "$origin"
done < <(omarchy-theme-list --folders)
