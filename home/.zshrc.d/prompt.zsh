autoload -Uz vcs_info
precmd() { vcs_info }
zstyle ':vcs_info:git:*' formats ' (%F{yellow}%b%f)'
zstyle ':vcs_info:git:*' actionformats ' (%b|%a)'
setopt PROMPT_SUBST
PROMPT=$'\n''%F{blue}%n%f@%F{cyan}%m%f %F{green}%~%f${vcs_info_msg_0_}'$'\n''%# '
