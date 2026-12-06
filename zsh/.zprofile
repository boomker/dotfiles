#
# Executes commands at login pre-zshrc.
#
# Authors:
#   Sorin Ionescu <sorin.ionescu@gmail.com>
#

#
# Browser
#

if [[ -z "$BROWSER" && "$OSTYPE" == darwin* ]]; then
  export BROWSER='open'
fi

#
# Editors
#

if [[ -z "$EDITOR" ]]; then
  export EDITOR='nvim'
fi
if [[ -z "$VISUAL" ]]; then
  export VISUAL='nvim'
fi
if [[ -z "$PAGER" ]]; then
  export PAGER='less'
fi

#
# Language
#

if [[ -z "$LANG" ]]; then
  export LANG='en_US.UTF-8'
fi

# Shared environment for terminal login shells and desktop apps such as Neovide.
# Keep prompt, completion, widgets and terminal integration in .zshrc.
export MAS_NO_AUTO_INDEX=1
if [[ -x /opt/homebrew/bin/zsh ]]; then
  export SHELL='/opt/homebrew/bin/zsh'
fi
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export PREZCUSMODIR="$HOME/.zprezto/contrib"
export KAKU_ZSH_DIR="$HOME/.config/kaku/zsh"
export PNPM_HOME="$HOME/.pnpm"

if [[ -d "$HOME/.nvim/runtime" ]]; then
  export VIMRUNTIME="$HOME/.nvim/runtime"
fi
if [[ -d /opt/homebrew/opt/neovim/share/nvim ]]; then
  export VIM='/opt/homebrew/opt/neovim/share/nvim'
fi

#
# Paths
#

# Ensure path arrays do not contain duplicates.
typeset -gU cdpath fpath mailpath path PATH

# Set the list of directories that cd searches.
# cdpath=(
#   $cdpath
# )

# Set the list of directories that Zsh searches for programs.
path=(
  "$KAKU_ZSH_DIR/bin"
  "$HOME/.bun/bin"
  "$PNPM_HOME/bin"
  "$HOME/go/bin"
  "$HOME/.cargo/bin"
  "$HOME/.local/bin"
  $HOME/{,s}bin(N)
  /opt/{homebrew,local}/{,s}bin(N)
  /usr/local/{,s}bin(N)
  $path
)

# Keep an activated project environment ahead of the shared tool paths.
if [[ -n "$VIRTUAL_ENV" && -d "$VIRTUAL_ENV/bin" ]]; then
  path=("$VIRTUAL_ENV/bin" $path)
fi

if [[ "$MANPATH" != /usr/local/man:/usr/local/share/man:/usr/local/opt/coreutils/share/man:* ]]; then
  export MANPATH="/usr/local/man:/usr/local/share/man:/usr/local/opt/coreutils/share/man:${MANPATH}"
fi

# CLI defaults also used by editor subprocesses. Shell key bindings stay in .zshrc.
if (( $+commands[bat] )); then
  export BATDIFF_USE_DELTA=true
  export BAT_THEME='Catppuccin Mocha'
  export MANPAGER="sh -c 'col -bx | bat -l man -p'"
  export MANROFFOPT='-c'
fi

if (( $+commands[fd] )); then
  export FD_OPTIONS='--exclude .git --exclude .idea --exclude .venv --exclude node_modules'
fi

if (( $+commands[fzf] )); then
  export FZF_DEFAULT_COMMAND="fd -H --type f ${FD_OPTIONS}"
  export FZF_DEFAULT_OPTS="
    -0 --cycle --multi --height 70% --reverse --border --tiebreak=begin
    --bind 'ctrl-y:execute-silent(echo {} | pbcopy)+abort'
    --bind 'alt-a:select-all'"
fi

#
# Less
#

# Set the default Less options.
# Mouse-wheel scrolling has been disabled by -X (disable screen clearing).
# Remove -X to enable it.
if [[ -z "$LESS" ]]; then
  export LESS='-g -i -M -R -S -w -X -z-4'
fi

# Set the Less input preprocessor.
# Try both `lesspipe` and `lesspipe.sh` as either might exist on a system.
if [[ -z "$LESSOPEN" ]] && (( $#commands[(i)lesspipe(|.sh)] )); then
  export LESSOPEN="| /usr/bin/env $commands[(i)lesspipe(|.sh)] %s 2>&-"
fi

