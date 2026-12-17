# bash features: declare, associative arrays, arithmetic for, case fallthrough
declare -A m
m[apple]=red; m[lime]=green
m+=([plum]=purple)
echo "${m[apple]} ${#m[@]}"
for k in "${!m[@]}"; do echo "key $k=${m[$k]}"; done | sort
unset 'm[lime]'
echo "${#m[@]}"
a=(one two three four)
echo "${a[@]:1:2}" "${#a[@]}" "${!a[@]}"
for ((i = 0; i < 3; i++)); do printf '%d ' "$i"; done; echo
case x in x) echo first;& y) echo second;; z) echo third;; esac
case ab in a*) echo m1;;& *b) echo m2;; esac
echo {1..9..3} {a..e..2} {08..10}
declare -i n=3+4; n+=1; echo $n
declare -u up=shout; echo $up
x=1; declare -n ref=x; ref=9; echo $x
let "q = 3 * 4" "q += 1"; echo $q
echo $(( 2#1010 )) $(( 16#ff )) $(( 0x10 ))
s=hello; echo ${s@U} ${s@u} ${s^} ${s:1:3}
echo $'tab\there' | od -c | head -1 | tr -s ' '
shopt -s extglob; [[ foo == @(foo|bar) ]] && echo extglob
mapfile -t lines < <(printf 'l1\nl2\nl3\n'); echo "${lines[1]} ${#lines[@]}"
readarray -t -s 1 -n 1 mid <<< $'a\nb\nc'; echo "$mid"
words="a b  c"; for w in $words; do echo "[$w]"; done
IFS=, read -r p q <<< "1,2"; echo "$p+$q"
read -ra parts <<< "x y z"; echo "${parts[2]}"
type -t echo; type -t for
f() { local -i c=2; c+=3; echo $c; }; f
unset "m[plum]"; declare -p m
echo "${undefined:-fallback} ${nested:-${s}}"
printf -v padded '%03d' 7; echo $padded
f() { echo "${1:-you} ${1} ${2:-none} ${#1}"; }
f bob
