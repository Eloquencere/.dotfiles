# Collapse finished commands to the Starship `transient` profile.
# Requires `[profiles] transient = ...` in starship.toml.

__starship_transient_precmd() {
    if (( ${__starship_transient_active:-0} )); then
        PROMPT=$__starship_full_prompt
        RPROMPT=$__starship_full_rprompt
        __starship_transient_active=0
    fi

    __starship_transient_prompt=$(
        STARSHIP_SHELL=zsh starship prompt --profile transient \
            --terminal-width="$COLUMNS" \
            --status="${STARSHIP_CMD_STATUS:-0}" \
            --pipestatus="${STARSHIP_PIPE_STATUS[*]:-}" \
            --cmd-duration="${STARSHIP_DURATION:-0}" \
            --jobs="${STARSHIP_JOBS_COUNT:-0}" \
            --keymap="${KEYMAP:-}" 2>/dev/null
    )
    __starship_transient_prompt=${__starship_transient_prompt#$'\n'}
}

__starship_transient_line_finish() {
    [[ -n $BUFFER && -n $__starship_transient_prompt ]] || return 0
    __starship_transient_active=1
    PROMPT=$__starship_transient_prompt
    RPROMPT=''
    zle reset-prompt
    return 0
}

__starship_transient_init() {
    __starship_full_prompt=$PROMPT
    __starship_full_rprompt=$RPROMPT
    __starship_transient_precmd
    autoload -Uz add-zsh-hook add-zle-hook-widget
    add-zle-hook-widget zle-line-finish __starship_transient_line_finish
    add-zsh-hook precmd __starship_transient_precmd
}
