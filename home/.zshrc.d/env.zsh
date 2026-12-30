# drops repeated entries when shells are nested, like inside tmux
typeset -U path

path=(~/.local/bin ~/.cargo/bin ~/.bun/bin $path)
export PATH
