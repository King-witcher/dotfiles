# ~/.zshrc.d comes from the dotfiles repo.
# ~/.zshrc.local.d is specific to this machine and loads last, so it can override.
for file in ~/.zshrc.d/*.zsh(N) ~/.zshrc.local.d/*.zsh(N); do
  . "$file"
done
unset file
