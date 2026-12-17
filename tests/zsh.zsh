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
