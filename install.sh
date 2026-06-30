#!/bin/sh -v

# Install Homebrew
export PATH=/opt/homebrew/bin:$PATH
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/master/install.sh)"

# Install applications from Brewfile
brew bundle --global --no-lock

# Download oh-my-zsh git plugin (just the aliases, no framework)
curl -s -o ~/.dotfiles/.config/git.zsh \
  https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/plugins/git/git.plugin.zsh

# Install build dependencies for mise-managed runtimes
brew install autoconf openssl wxwidgets libxslt fop  # erlang
brew install gpg gawk                                 # nodejs
brew install gcc readline zlib curl ossp-uuid icu4c  # postgres

# Install runtimes from .tool-versions
mise install

# Install global npm packages
npm i -g elm-format elm-test @anthropic-ai/claude-code

# Source .tmux.conf to load plugins
tmux
tmux source-file ~/.tmux.conf
tmux kill-session

# Decrypt secrets if they exist and user wants to
if [ -f ~/.dotfiles/secrets.tar.age ]; then
  echo ""
  read -p "Decrypt secrets? (y/n) " -n 1 -r
  echo ""
  if [[ $REPLY =~ ^[Yy]$ ]]; then
    ~/.dotfiles/scripts/secrets-decrypt.sh
  fi
fi