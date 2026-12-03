use config-utils.nu *

# Make hyperlink for path
export def make-file-url [
    file_path: string # Actual path for the link
]: string -> string {
    let display_path = $in
    let enable_url = is-config-enable $.compatibility.url true

    if not $enable_url {
        return $display_path
    }

    let text_with_url = "file://" + $file_path | ansi link --text $display_path

    return $text_with_url
}

# Checks system
export def is-os [
    system: string
]: nothing -> bool {
    let test = $nu.os-info.name == $system
    return $test
}

# Add space after (or before) Power Line icon
export def icon-with-space [
    icon_str: string = "" # Icon character
    icon_len: int = 1     # Icon display length
    --before (-b)         # Add space before Power Line icon
]: nothing -> string {
    let with_space = is-config-enable $.compatibility.icon_with_space true
    let icon = $icon_str | str trim

    if $with_space {
        let space_len = [0, $icon_len] | math max
        let space_str = if $space_len > 0 { 1..$space_len | each { " " } | str join } else { "" }

        if not $before {
            return $"($icon)($space_str)"
        } else {
            return $"($space_str)($icon)"
        }
    } else {
        return $icon
    }
}
