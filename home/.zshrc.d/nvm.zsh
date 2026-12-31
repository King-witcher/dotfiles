export NVM_DIR=~/.nvm

if [ -s /opt/homebrew/opt/nvm/nvm.sh ]; then
  # Homebrew
  . /opt/homebrew/opt/nvm/nvm.sh
  . /opt/homebrew/opt/nvm/etc/bash_completion.d/nvm
elif [ -s "$NVM_DIR/nvm.sh" ]; then
  # user.sh
  . "$NVM_DIR/nvm.sh"
  . "$NVM_DIR/bash_completion"
fi
