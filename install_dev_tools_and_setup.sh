#!/usr/bin/env bash

set -e

IS_MACOS=false
if [ "$(uname)" == 'Darwin' ]; then
    IS_MACOS=true
fi

if $IS_MACOS; then
    # Install commandline tools
    if ! [ -x "$(command -v gcc)" ]; then
        sudo xcode-select --install
    fi

    # Install homebrew
    if ! [ -x "$(command -v brew)" ]; then
        bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    fi

    # Make brew available in the current shell
    eval "$(/opt/homebrew/bin/brew shellenv)"

    export HOMEBREW_NO_AUTO_UPDATE=1
    brew install --no-ask git
    brew install --no-ask git-lfs
    brew install --no-ask bash
    brew install --no-ask bash-completion
    brew install --no-ask vim
    brew install --no-ask nodenv
    brew install --no-ask jenv
    brew install --no-ask pyenv
    brew install --no-ask shellcheck
    brew install --no-ask diff-so-fancy
    brew trust --formula gdubw/gng/gng && brew tap gdubw/gng && brew install --no-ask gng

    sudo chsh -s "$(brew --prefix)/bin/bash" "$USER"

    # Fast key repeat
    defaults write -g InitialKeyRepeat -int 0
    defaults write -g KeyRepeat -int 1
elif [ -x "$(command -v apt-get)" ]; then
    sudo add-apt-repository -y ppa:aos1/diff-so-fancy
    sudo apt-get update -y
    sudo apt-get install -y \
        git \
        git-lfs \
        bash \
        bash-completion \
        vim \
        shellcheck \
        diff-so-fancy

    # Install nodenv
    if ! [ -d "$HOME/.nodenv" ]; then
        git clone https://github.com/nodenv/nodenv.git ~/.nodenv
    else
        git -C ~/.nodenv pull
    fi

    # Install jenv
    if ! [ -d "$HOME/.jenv" ]; then
        git clone https://github.com/jenv/jenv.git ~/.jenv
    else
        git -C ~/.jenv pull
    fi

    # Install pyenv
    if ! [ -d "$HOME/.pyenv" ]; then
        git clone https://github.com/pyenv/pyenv.git ~/.pyenv
    else
        git -C ~/.pyenv pull
    fi

    # Install gng
    curl -L https://github.com/gdubw/gng/releases/latest/download/gng-installer.sh -o gng-installer.sh
    sudo bash ./gng-installer.sh
    sudo rm -rf ./gng-installer.sh ./tmp
fi

# Install vim plugins
if ! [ -d "$HOME/.vim/bundle/Vundle.vim" ]; then
    git clone https://github.com/VundleVim/Vundle.vim.git ~/.vim/bundle/Vundle.vim
fi
vim +PluginInstall +qall

# Install shell integration
curl -L https://iterm2.com/shell_integration/bash -o ~/.iterm2_shell_integration.bash

# Keyboard (may require restart to take effect)
if $IS_MACOS; then
    defaults write -g InitialKeyRepeat -int 10
    defaults write -g KeyRepeat -int 1
    defaults write -g ApplePressAndHoldEnabled -bool false
fi

# Move dotfiles into place
touch ~/.bash_profile
./myenv.py --copy

# Silence last login message
touch ~/.hushlogin
