# zsh syntax in a .zsh file
name="hello world"
arr=(cherry apple banana apple)
echo ${(U)name}
echo ${(C)name}
echo ${(j:,:)arr}
echo ${(o)arr}
echo ${(Ou)arr}
echo ${(s: :)name} | wc -w | tr -d ' '
parts=(${(s:,:)"a,b,c"})
echo ${#parts} $parts[2]
echo ${arr[1]} ${arr[-1]} ${arr[2,3]}
f=/usr/local/lib/file.tar.gz
echo ${f:t} ${f:h} ${f:r} ${f:e} ${f:t:r}
echo $f:t
echo ${+name} ${+nope}
echo ${(L)${(U)name}}
typeset -A m
m[one]=1
m[two]=2
echo ${(ko)m}
echo ${(t)arr} ${(t)name} ${(t)m}
for x (a b c) echo item $x
for y (d e) {
    echo brace $y
}
foreach z (f g)
    echo each $z
end
repeat 2 echo again
n=2
repeat $n do
    echo loop
done
print -l one two
print -n no-newline; echo
print -P '%%done'
setopt extended_glob no_beep
setopt | grep -c glob
typeset -U u
u=(x y x z y)
echo $u
precmd() { :; }
add-zsh-hook chpwd my_hook
echo $chpwd_functions
zstyle ':completion:*' menu select
zstyle -s ':completion:foo' menu val && echo "zstyle $val"
whence -w echo
is-at-least 5.1 && echo atleast
alias -g G="| grep"
eval "print -l alpha beta G beta"
v=$(( 3 + 4 ))
echo $v
[[ $name == hello* ]] && echo match
upper() { echo ${1:u} }
upper quiet
# zsh syntax that real plugins use
if [[ a == a ||
      b == c ]]; then echo multiline-cond; fi
OSTYPE=msys
[[ $OSTYPE == (cygwin|msys) ]] && echo alt-pattern
setopt ksh_arrays; [[ -o KSH_ARRAYS ]] && echo opt-on; unsetopt ksh_arrays
zl=(foo bar baz)
echo ${zl:#ba*} / ${(M)zl:#ba*}
zp=rel; echo ${${(M)zp:#/*}:-/base/$zp}
() { echo anon $1 } arg
zt() { { echo body; return 3 } always { echo cleanup } }
zt; echo always-status=$?
ze(){}
ze && echo empty-fn
: ${ZDEF=5}; echo zdef=$ZDEF
zo() { local -A opts; zparseopts -E -D -A opts -- c x:; echo "${(k)opts} [$*] ${opts[-x]}"; (( ${+opts[-c]} )) && echo has-c }
zo -c foo -x 3 bar
exec {zfd}>|/tmp/spire-zfd-test
print fdline >&$zfd
cat /tmp/spire-zfd-test
echo closed 2>&-
sleep 0 &!
echo disowned
# subscript flags, special arrays, $#name, $+name
fp=(/a /b /c)
echo ${fp[(i)/b]} ${fp[(ie)/zz]} ${fp[(r)/c]} ${fp[(I)/*]}
(( ${fp[(ie)/zz]} > ${#fp} )) && echo not-in-fp
echo $#fp $+fp $+nope_var
hasf(){ :; }
echo $+functions[hasf] ${+functions[nope_fn]} $+commands[sh]
# POSIX classes, short if, ;|, for with several names, comments in arrays
[[ a == [[:alpha:]] ]] && [[ 1 != [[:alpha:]] ]] && echo classes
case "(" in \() echo paren ;; esac
if [[ 1 == 1 ]] { echo short-if } else { echo no }
case ab in a*) echo a ;| *b) echo b ;; esac
for k v in x 1 y 2; do echo "$k=$v"; done
arr=(
  one # first
  two # it's the second
)
echo $#arr
[[ -n /nonexistent/x.(so|bundle)(#qN) ]] || echo no-module
