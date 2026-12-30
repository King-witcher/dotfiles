case $(uname -s) in
  Linux) alias ls="ls --color=auto" ;;
  *)     alias ls="ls -G" ;;
esac
alias ll="ls -lh"
alias la="ll -a"

alias path='echo $PATH | tr : "\n"'

alias npr="npm run"
alias npi="npm install"
alias npb="npm run build"
