function codex --wraps codex
    if status is-interactive; and set -q WEZTERM_PANE; and isatty stdin; and isatty stdout
        set -lx CODEX_WEZTERM_TTY (tty)
        command codex --no-daemon $argv
        set -l codex_status $status
        if test $codex_status -eq 0; or test $codex_status -eq 130
            printf '\033]1337;SetUserVar=CODEX_STATUS=\007'
        else
            printf '\033]1337;SetUserVar=CODEX_STATUS=ZmFpbGVk\007'
        end
        return $codex_status
    end
    command codex $argv
end
