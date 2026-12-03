use info-utils.nu *

# Get prompt information
export module get-prompt-info {
    # Get is nuprm enabled
    export alias nuprm-enabled = nuprm-enabled

    # Get git branch information for prompt
    export alias git = get-git-info

    # Get shells index information for prompt
    export alias shells = get-where-shells

    # Get user name or full name information for prompt
    export alias user-name = get-user-name

    # Get host name information for prompt
    export alias host-name = get-host

    # Get full name information for prompt
    export alias full-name = get-full-name

    # Get is full name enabled
    export alias full-name-enabled = is-full-name-enabled

    # Get formatted pwd information for prompt
    export alias pwd = format-pwd

    # Get last directory of pwd information for prompt
    export alias last-pwd = get-pwd-last

    # Get execution time information for prompt
    export alias exec-time = get-time-s

    # Get has the display time condition been met
    export alias display-time = display-time

    # Get exit code information for prompt
    export alias exit-code = get-exit-code

    # Get system icon information for prompt
    export alias system-icon = get-system-icon

    # Get path mode information for prompt
    export alias path-mode = get-path-mode
}

use make-utils.nu *

# Prompt make utils
export module prompt-make-utils {
    # Converts RGB values to ANSI escape sequences for terminal colors
    export alias color-to-ansi = color-to-ansi

    # Adds prefix and suffix decorators around the given text
    export alias surround = surround

    # Power Line utils
    export module power-line {
        # Get Power Line characters for prompt styling
        export alias dividers-char = dividers-char

        # Make Power Line block
        export alias make-block = make-block

        # Add space after (or before) Power Line icon
        export alias icon-with-space = icon-with-space
    }

    export use power-line
}