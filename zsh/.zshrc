# Executes commands at the start of an interactive session.

if [[ $- =~ i ]]; then

    # Apps can start a non-login interactive shell without a login environment.
    if [[ ! -o LOGIN && -s "${ZDOTDIR:-$HOME}/.zprofile" ]]; then
        source "${ZDOTDIR:-$HOME}/.zprofile"
    fi

    # Source Prezto.
    if [[ -s "${ZDOTDIR:-$HOME}/.zprezto/init.zsh" ]]; then
        source "${ZDOTDIR:-$HOME}/.zprezto/init.zsh"
    fi

    ## --------------User configuration--------------
    WORDCHARS='*?[]~&;!#$%^(){}<>'

    # Include hidden files
    setopt globdots
    setopt auto_menu
    setopt SHARE_HISTORY
    setopt always_to_end
    setopt complete_in_word
    unsetopt flowcontrol # use c-s/c-q

    export ZSH_AUTOSUGGEST_ACCEPT_WIDGETS=(
        end-of-line
    )

    export ZSH_AUTOSUGGEST_PARTIAL_ACCEPT_WIDGETS=(
        forward-char
        forward-word
        emacs-forward-word
    )

    # Shared environment and tool paths are configured in .zprofile.
    export LS_COLORS="$(vivid generate catppuccin-macchiato)"

    # Load zsh-completions into fpath before compinit
    fpath=("$PREZCUSMODIR/completions" $fpath)
    if [[ -d "$KAKU_ZSH_DIR/plugins/zsh-completions/src" ]]; then
        fpath=("$KAKU_ZSH_DIR/plugins/zsh-completions/src" $fpath)
    fi

    # OpenCode
    export Z_OC_TAB_OPENCODE_MODEL="minimax/MiniMax-M2.7"
    export Z_OC_TAB_EXPLAIN_PRINT_CMD='bat --plain --color=always --decorations=always --language=markdown --paging=never {}'

    ## ------ Interactive fzf key bindings ---------- {
    if [[ -n $(command -v fzf) ]]; then
        export FZF_CTRL_T_COMMAND="${FZF_DEFAULT_COMMAND}"
        export FZF_CTRL_R_OPTS="
            --color header:italic
            --wrap --wrap-sign $'\t↳ '
            --bind 'ctrl-x:track+clear-query'
            --bind 'ctrl-y:execute-silent(echo -n {2..} | pbcopy)+abort'
            --header '[CTRL-y: copy into clipboard] [CTRL-x: clear-query]'"

        export FZF_CTRL_T_OPTS="
            --bind 'ctrl-y:execute-silent(printf {} | cut -f 2- |pbcopy)+accept'
            --bind 'alt-e:become(nvim {} > /dev/tty)+abort'
            --preview-window=right:70%:wrap --preview
             '(bat --style=numbers --color=always --line-range=:100 {} ) 2>/dev/null'"
    fi
    ## }

    ## bindings {
    bindkey -e

    bindkey -e '^x^e' edit-command-line

    # ------ Ctrl-x ctrl-s, sudo
    sudo-command-line() {
        [[ -z $BUFFER ]] && zle up-history
        [[ $BUFFER != sudo\ * ]] && BUFFER="sudo $BUFFER"
        zle end-of-line
    }
    zle -N sudo-command-line
    bindkey -e '^x^s' sudo-command-line

    # Use Ctrl-x Ctrl-v to get the output of the last command
    copy-last-command-output() {
        LBUFFER+="$(eval ${history[$((HISTCMD - 1))]})"
        /bin/echo "$LBUFFER" | pbcopy
    }
    zle -N copy-last-command-output
    bindkey -e "^x^v" copy-last-command-output

    # Ctrl-x Ctrl-d copies line to global pasteboard
    pb-kill-buffer-line() {
        zle kill-buffer
        /bin/echo $CUTBUFFER | pbcopy
    }
    zle -N pb-kill-buffer-line
    bindkey -e '^x^d' pb-kill-buffer-line

    # ------ Ctrl-u
    pb-backward-kill-line() {
        zle backward-kill-line
        /bin/echo $CUTBUFFER | pbcopy
    }
    zle -N pb-backward-kill-line
    bindkey -e '^u' pb-backward-kill-line

    # ------ Ctrl-k
    pb-forward-kill-line() {
        zle kill-line
        /bin/echo "${CUTBUFFER}" | pbcopy
    }
    zle -N pb-forward-kill-line
    bindkey -e '^k' pb-forward-kill-line
    ## }

    autoload -Uz add-zsh-hook
    _tmux_restore_beam_cursor() {
        [[ -n "$TMUX" ]] || return
        printf "\033[6 q\033[5 q" > /dev/tty 2>/dev/null
    }
    add-zsh-hook precmd _tmux_restore_beam_cursor

    # zsh-defer
    [[ -f "${PREZCUSMODIR}/zsh-defer/zsh-defer.plugin.zsh" ]] && {
        source "${PREZCUSMODIR}/zsh-defer/zsh-defer.plugin.zsh"
    }

    # API secret:
    [ -f ~/.secrets ] && source ~/.secrets

    # bun completions
    # [ -s "~/.bun/_bun" ] && zsh-defer source "~/.bun/_bun"

    [[ -d ${PREZCUSMODIR}/fzf-tab ]] && { compinit ; source ${PREZCUSMODIR}/fzf-tab/fzf-tab.plugin.zsh }

    ## fzf-tab config {
    zstyle ':completion:*' menu no
    zstyle ':fzf-tab:*' query-string ''
    zstyle ':fzf-tab:*' switch-group ',' '.'
    zstyle ':fzf-tab:*' fzf-min-height 10
    zstyle ':fzf-tab:*' popup-min-size 70 30
    zstyle ":fzf-tab:*" fzf-flags --color=bg+:23
    zstyle ':fzf-tab:*' fzf-command ftb-tmux-popup
    zstyle ':fzf-tab:*' show-group quiet # full, none
    zstyle ':completion:*:descriptions' format '[%d]'
    zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
    zstyle ':fzf-tab:complete:bat:argument-rest' fzf-flags --preview-window=right:75%
    zstyle ':fzf-tab:complete:bat:argument-rest' fzf-preview \
        '[[ -f $realpath ]] && bat --color=always $realpath || eza -1 --color=always $realpath'
    ## fzf-tab config }

    # carapace completion
    # [[ -e $(which carapace) ]] && source <(carapace rg)

    # Kaku Shell Integration
    # [[ -f "$HOME/.config/kaku/zsh/kaku.zsh" ]] && zsh-defer source "$HOME/.config/kaku/zsh/kaku.zsh"

    # aliases
    [ -f ~/.aliases.zsh ] && zsh-defer source ~/.aliases.zsh

    # atuin shell history search
    [[ -e $(which atuin) ]] && {
        export ATUIN_NOBIND="true"
        bindkey '^q' atuin-search
        zsh-defer source ${PREZCUSMODIR}/user_plugins/atuin.zsh
        # eval "$(atuin init zsh --disable-up-arrow --disable-ctrl-r)"
    }

    # television
    [[ -e $(which tv) ]] && zsh-defer source ${PREZCUSMODIR}/user_plugins/tv.zsh

    # fzf
    [[ -e $(which fzf) ]] && zsh-defer source ${PREZCUSMODIR}/user_plugins/fzf.zsh

    # vfox
    # [[ -e $(which vfox) ]] && zsh-defer source ${PREZCUSMODIR}/user_plugins/vfox.zsh

    # zoxide
    [[ -e $(which zoxide) ]] && zsh-defer source ${PREZCUSMODIR}/user_plugins/zoxide.zsh

    # direnv
    # [[ -e $(which direnv) ]] && zsh-defer source ${PREZCUSMODIR}/user_plugins/direnv.zsh

    # Git status
    # "$(scmpuff init --shell="zsh" --aliases=false)"
    [[ -e $(which scmpuff) ]] && zsh-defer source ${PREZCUSMODIR}/user_plugins/scmpuff.zsh

    # zsh-opencode-tab
    [[ -d ${PREZCUSMODIR}/zsh-opencode-tab ]] && zsh-defer source "${PREZCUSMODIR}/zsh-opencode-tab/zsh-opencode-tab.plugin.zsh"

    # zsh-autopair
    [[ -f "${PREZCUSMODIR}/zsh-autopair/autopair.zsh" ]] && {
        source "${PREZCUSMODIR}/zsh-autopair/autopair.zsh" && autopair-init
    }

    # starship prompt
    [[ -e $(which starship) ]] && source ${PREZCUSMODIR}/user_plugins/starship.zsh
fi
