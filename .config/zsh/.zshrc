setopt nobeep
setopt correct
setopt glob_dots
setopt extended_glob
setopt no_flow_control
setopt hist_ignore_all_dups
setopt interactive_comments

# (zsh -c) doesn't need completions starship etc
if [[ -z $ZSH_EXECUTION_STRING ]]; then
    if [[ ! -d $ZINIT_HOME ]]; then
        git clone https://github.com/zdharma-continuum/zinit.git $ZINIT_HOME
    fi
    source "$ZINIT_HOME/zinit.zsh"

    # Completions
    fpath+=$ZDOTDIR/completion
    ZINIT[ZCOMPDUMP_PATH]="$XDG_CACHE_HOME/zinit/.zcompdump"
    zinit lucid compile light-mode for zsh-users/zsh-completions
    autoload -Uz compinit
    [[ -r $ZINIT[ZCOMPDUMP_PATH] ]] && compinit -C -d $ZINIT[ZCOMPDUMP_PATH] || compinit -d $ZINIT[ZCOMPDUMP_PATH]
    _comps[delta]=_files

    # Syntax highlighting
    typeset -gA FAST_HIGHLIGHT_STYLES
    FAST_HIGHLIGHT_STYLES[comment]='fg=245'
    zinit lucid compile light-mode for zdharma-continuum/fast-syntax-highlighting

    # fzf tab
    # Restore syntax colors after fzf-tab exits (fixes command color loss on Esc)
    __fzf_tab_after_load() {
        typeset -g _orig_ftc=${widgets[fzf-tab-complete]#*:}
        function _wrap_ftc() {
            ${_orig_ftc} "$@"
            typeset -g _ZSH_HIGHLIGHT_PRIOR_BUFFER=
        }
        zle -N fzf-tab-complete _wrap_ftc
    }
    zinit wait lucid compile light-mode atload'__fzf_tab_after_load' for Aloxaf/fzf-tab

    # General Plugins
    zinit wait lucid compile light-mode for \
        jeffreytse/zsh-vi-mode \
        hlissner/zsh-autopair

    zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
    zstyle ':fzf-tab:*' use-fzf-default-opts yes
    zstyle ':fzf-tab:*' fzf-pad 5
    zstyle ':fzf-tab:*' fzf-min-height 20
    zstyle ':fzf-tab:complete:*:*' fzf-preview '[[ -d $realpath ]] && eza --all --oneline --group-directories-first --color=always --icons=always -- $realpath || bat --color=always -- $realpath 2>/dev/null'

    zvm_config() { ZVM_INIT_MODE=sourcing }
    zvm_after_init() {
        zvm_set_cursor "$(zvm_cursor_style "$ZVM_INSERT_MODE_CURSOR")"
        zvm_bindkey viins '^r' atuin-search
        zvm_bindkey viins '^p' atuin-up-search
        zvm_bindkey viins '^b' clear-screen
    }

    __lazy_shell_tools() {
        eval "$(starship init zsh)"; prompt_starship_precmd
        eval "$(zoxide init --cmd cd zsh)"
        exec {__bg_fd}< <(LANG=C command sleep 0.05; builtin print)
        command true
        zle -F "$__bg_fd" __defer_shell_tools
        add-zsh-hook -d precmd __lazy_shell_tools
    }
    __defer_shell_tools() {
        local fd="$1"
        zle -F "$fd"
        exec {fd}<&-
        eval "$(atuin init zsh --disable-ctrl-r --disable-up-arrow)"
        eval "$(mise activate zsh)"
    }
    autoload -Uz add-zsh-hook
    add-zsh-hook precmd __lazy_shell_tools
fi

source "$ZDOTDIR/zsh-aliases.zsh"
source "$ZDOTDIR/zsh-functions.zsh"
