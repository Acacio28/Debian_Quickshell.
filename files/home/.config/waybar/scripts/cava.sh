#!/bin/bash
# /* ---- 💫 https://github.com/Acacio28 💫 ---- */

# waybar cava pipeline: raw ascii -> pango gradient blocks
cfg="$HOME/.config/cava/waybar"

# gradient stops come from the wallust-generated cava config,
# bar count from the raw (waybar) config
colorcfg="$HOME/.config/cava/config"
mapfile -t stops < <(awk -F"'" '/^gradient_color_[0-9]+ *=/{print $2}' "$colorcfg" 2>/dev/null | tr -d '#' | grep -E '^[0-9a-fA-F]{6}$')
[ ${#stops[@]} -ge 2 ] || stops=(c45161 e094a0 f2b6c0 f2dde1 cbc7d8 8db7d2 5e62a9 434279)
bars=$(awk '/^bars *=/{print $3; exit}' "$cfg" 2>/dev/null)
[[ "$bars" =~ ^[0-9]+$ ]] && (( bars > 0 )) || bars=12

n=${#stops[@]}
colors=()
for ((i=0; i<bars; i++)); do
    p=$(( bars>1 ? i*(n-1)*1000/(bars-1) : 0 ))
    idx=$((p/1000)); f=$((p%1000))
    j=$(( idx+1 < n ? idx+1 : n-1 ))
    ca=${stops[idx]}; cb=${stops[j]}
    r=$(( 16#${ca:0:2} + (16#${cb:0:2} - 16#${ca:0:2})*f/1000 ))
    g=$(( 16#${ca:2:2} + (16#${cb:2:2} - 16#${ca:2:2})*f/1000 ))
    b=$(( 16#${ca:4:2} + (16#${cb:4:2} - 16#${ca:4:2})*f/1000 ))
    printf -v c '#%02x%02x%02x' "$r" "$g" "$b"
    colors+=("$c")
done

cava -p "$cfg" | sed -u 's/;//g;s/0/ /g;s/1/▁/g;s/2/▂/g;s/3/▃/g;s/4/▄/g;s/5/▅/g;s/6/▆/g;s/7/█/g' | while IFS= read -r line; do
    if [[ "$line" =~ ^[[:space:]]*$ ]]; then
        printf '{"text":"","class":"silent"}\n'
    else
        out=""
        for ((j=0; j<${#line}; j++)); do
            out+="<span foreground='${colors[j]:-${colors[0]}}'>${line:j:1}</span>"
        done
        printf '{"text":"%s","class":"active"}\n' "$out"
    fi
done
