use config-utils.nu *
use internal-utils.nu *

# Get is nuprm enabled
export def nuprm-enabled []: nothing -> bool {
    let is_enabled = is-config-enable $.enabled false
    return $is_enabled
}

# Get is full name enabled
export def is-full-name-enabled []: nothing -> bool {
    let is_enabled = is-config-enable $.elements.name.full_name.enabled false
    return $is_enabled
}

# Init path string
def abbr-rep-map []: string -> string {
    let path = $in
    let path_list = $path | path split
    let rep_enabled = is-config-enable $.elements.path.abbreviation.replace.enabled true
    let rep_config = get-config $.elements.path.abbreviation.replace { }
    let rep_map = $rep_config | get -o "map" | default { "~": "~" }
    let rep_map_kv = $rep_map | transpose key value | update key {|r| $r.key | path expand --no-symlink } | transpose -rd
    let rep_map_k = $rep_map_kv | columns
    
    if not $rep_enabled {
        return $path
    }

    mut new_path_list = []
    for i in ($path_list | length)..1 {
        let test_path = $path_list | take $i | path join
        if $test_path in $rep_map_k {
            let abbr = $rep_map_kv | get -o $test_path | default ""
            $new_path_list ++= [$abbr]
            break
        } else {
            $new_path_list ++= $path_list | get -o ($i - 1) | default "" | [$in]
        }
    }
    let new_path = $new_path_list | reverse | path join
    return $new_path
}

# Get git branch information
def get-git-branch []: nothing -> string {
    let get_branch = {
        ^git symbolic-ref --short HEAD
            | complete
            | get -o "stdout"
            | str trim
    }

    let branch = try { do $get_branch } catch { "" }
    return $branch
}

# Check if git working directory is dirty
def get-is-git-dirty []: nothing -> bool {
    let is_show_git_dirty = is-config-enable $.elements.git.dirty true

    if not $is_show_git_dirty {
        return false
    }

    let get_dirty = {
        ^git status --porcelain
            | complete
            | get -o "stdout"
            | str trim
            | is-empty
            | not $in
    }

    let dirty = try { do $get_dirty } catch { false }
    return $dirty
}

# Check if git has staged changes
def git-has-staged []: nothing -> bool {
    let is_show_git_staged = is-config-enable $.elements.git.staged true

    if not $is_show_git_staged {
        return false
    }

    let get_staged = {
        ^git diff --cached --quiet
            | complete
            | get exit_code
            | $in != 0
    }

    let staged = try { do $get_staged } catch { false }
    return $staged
}

# Retrieves current git branch information with optional formatting
export def get-git-info [
    --dirty-char (-d) = "*"     # Character to display when working directory is dirty
    --staged-char (-s) = "+"    # Character to display when there are staged changes
]: nothing -> string {
    let is_show_git = is-config-enable $.display_elements.git true
    let is_git_dir = git rev-parse --git-dir | complete | get "exit_code" | $in == 0
    let is_git_installed = which git | length | $in > 0

    if not ($is_show_git and $is_git_dir and $is_git_installed) {
        return ""
    }

    let git_branch = get-git-branch
    let is_git_dirty = get-is-git-dirty
    let git_has_staged = git-has-staged

    let show_string = [
        $git_branch,
        " ",
        (if $is_git_dirty { $dirty_char } else { "" }),
        (if $git_has_staged { $staged_char } else { "" })
    ] | str join | str trim

    return $show_string
}

# Gets current shells index from directory stack with display options
export def get-where-shells [
    --dont-display-shells-if-not-used-shells (-d)  # Suppress output when only 1 shell exists
]: nothing -> string {
    let is_show_shells = is-config-enable $.display_elements.shells true

    if not $is_show_shells {
        return ""
    }

    try {
        if (((which "dirs") ++ (which "shells")) | length) > 0 {
            let shells_data = if (which "dirs" | length) > 0 { dirs } else { shells }

            if $dont_display_shells_if_not_used_shells and ($shells_data | length) == 1 {
                return ""
            } else {
                let shells_index = $shells_data
                    | enumerate
                    | where $it.item.active == true
                    | get -o 0.index
                    | into string
                    | default ""

                return $shells_index
            }
        } else {
            return ""
        }
    } catch {
        return ""
    }
}

# Get user name
export def get-user-name []: nothing -> string {
    if (is-config-enable $.elements.name.full_name.enabled false) {
        return ($env | get "FULLNAME" -o | default "")
    } else {
        let username = get-username
        return $username
    }
}

# Retrieves current username from environment variables
def get-username []: nothing -> string {
    let username = $env.USERNAME?
        | default $env.USER?
        | default (whoami)
    return $username
}

# Get full name
export def get-full-name []: nothing -> string {
    let username = get-username
    let custom = is-config-enable $.elements.name.full_name.custom.enabled false

    mut full_name = ""

    if $custom {
        $full_name = get-config $.elements.name.full_name.custom.name ""
    } else {
        try {
            if (is-os "android") {
                # Not supported
                $full_name = $username
            } else if (is-os "macos") {
                $full_name = ^id -F
            } else if (is-os "windows") {
                $full_name = ^powershell -c "(Get-LocalUser -Name $env:USERNAME).FullName"
            } else if (is-os "freebsd") {
                $full_name = ^id -P
                    | split column ":"
                    | get "column8"
                    | first
                    | split column ","
                    | get "column0"
                    | first
            } else {
                $full_name = open "/etc/passwd"
                    | lines
                    | split column ":"
                    | where "column0" == $username
                    | get "column4"
                    | first
                    | split column ","
                    | get "column0"
                    | first
            }
        } catch {
            return $username
        }
    }

    if not ($full_name | is-empty) {
        return $full_name
    } else {
        return $username
    }
}

# Get host name
export def get-host []: nothing -> string {
    let is_show_host = is-config-enable $.display_elements.hostname true
    if $is_show_host {
        let host_name = sys host | get hostname
        return $host_name
    } else {
        return ""
    }
}

def get-pwd []: nothing -> string {
    return $env.PWD
}

# Formats path
def format-path [
    new_separators: string          # Custom separator
    --keep-root (-k)                # Keep root directory ( on: / > aaa > bbb | off: > aaa > bbb)
    --dir-style: string (-d) = ""   # Directory styling (ANSI codes)
    --sep-style: string (-s) = ""   # Separator styling (ANSI codes)
    --file-url (-u)                 # Format as clickable terminal hyperlink
]: string -> string {
    let path = $in
    let input_path = $path | abbr-rep-map
    let input_separators = $sep_style + $new_separators

    mut path_list = $input_path | path split
    mut unix_root_start = false

    if not $keep_root {
        match (get-path-mode) {
            "UNIX" => {
                if $path_list.0 == "/" {
                    $unix_root_start = true
                    $path_list = $path_list | skip 1
                }
            }
            "DOS" => {
                if "\\" in $path_list.0 {
                    $path_list.0 = $path_list.0 | split row "\\" | first
                }
            }
        }
    }

    mut new_path = $path_list | abbr-truncate-path | each {|it| $dir_style + $it } | str join $input_separators
    if $unix_root_start {
        $new_path = $input_separators + $new_path
    }

    let new_path_str = $new_path
    
    if $file_url {
        return ($new_path_str | make-file-url $path)
    } else {
        return $new_path_str
    }
}

export def format-pwd [
    new_separators: string          # Custom separator
    --keep-root (-k)                # Keep root directory ( on: / > aaa > bbb | off: > aaa > bbb) in `path` info
    --dir-style: string (-d) = ""   # Directory styling (ANSI codes) in `path` info
    --sep-style: string (-s) = ""   # Separator styling (ANSI codes) in `path` info
    --file-url (-u)                 # Format as clickable terminal hyperlink in `path` or `last-path` info
]: nothing -> string {
    let out = get-pwd | format-path $new_separators --keep-root=$keep_root --dir-style=$dir_style --sep-style=$sep_style --file-url=$file_url
    return $out
}

# Abbreviate the path list
def abbr-truncate-path []: list -> list {
    let path_list = $in
    let truncate_enabled = is-config-enable $.elements.path.abbreviation.truncate.enabled true

    let abbr_truncate_path_list = if $truncate_enabled {
        let start_from_end = get-config $.elements.path.abbreviation.truncate.start_from_end 3
        let display_chars = get-config $.elements.path.abbreviation.truncate.display_chars 1
        let symbol = get-config $.elements.path.abbreviation.truncate.symbol "…"
        let symbol_len = $symbol | str length -g
        let path_len = $path_list | length

        let get_each_of_abbr_display_chars = {|item|
            let item_len = $item.item | str length -g
            let dot_offset = if ($item.item | str starts-with ".") { 1 } else { 0 }
            let display_len = $display_chars + $dot_offset
            let substring_range = $display_len - 1 | [0, $in] | math max | 0..$in

            if ($path_len - $item.index >= $start_from_end) and ($start_from_end > 0) {
                if not ($display_len + $symbol_len >= $item_len) {
                    $item.item | str substring -g $substring_range | $in + $symbol
                } else { $item.item }
            } else { $item.item }
        }

        $path_list | enumerate | each $get_each_of_abbr_display_chars
    } else { $path_list }

    return $abbr_truncate_path_list
}

# Get last directory of path
def get-path-last [
    --file-url (-u) # Format as clickable terminal hyperlink
]: string -> string {
    let path = $in
    let last_path = $path | abbr-rep-map | path split | last

    if $file_url {
        return ($last_path | make-file-url $path)
    }

    return $last_path
}

export def get-pwd-last [
    --file-url (-u) # Format as clickable terminal hyperlink in `path` or `last-path` info
]: nothing -> string {
    let out = get-pwd | get-path-last --file-url=$file_url
    return $out
}

# Get path mode, DOS (?:\???\???\???), UNIX (/???/???/???)
export def get-path-mode []: nothing -> string {
    if (is-os "windows") {
        return "DOS"
    } else {
        return "UNIX"
    }
}

# Get execution time (ms)
def get-time-ms []: nothing -> number {
    let execution_time_enabled = is-config-enable $.display_elements.execution_time true
    let startup_time_enabled = is-config-enable $.display_elements.startup_time true
    let execution_time = $env.CMD_DURATION_MS? | default 0
    let startup_time = $nu.startup-time

    if not $execution_time_enabled and not $startup_time_enabled {
        return (-1)
    }

    # A newly started Nushell will display the string "0823" at startup
    if $execution_time != "0823" {
        return ($execution_time | into int)
    } else {
        if $startup_time_enabled {
            return (($startup_time / 1ms) | into int)
        } else {
            return 0
        }
    }
}

# Get execution time (s)
export def get-time-s []: nothing -> number {
    let time_s = get-time-ms
        | $in / 1000
        | math round --precision 2

    return $time_s
}

# Check whether timing information should be displayed
export def display-time []: nothing -> bool {
    let execution_time_enabled = is-config-enable $.display_elements.execution_time true
    let startup_time_enabled = is-config-enable $.display_elements.startup_time true
    let startup_threshold = get-config $.elements.time.startup_threshold 0.5sec | into duration
    let execution_threshold = get-config $.elements.time.execution_threshold 0.5sec | into duration
    let execution_time = $env.CMD_DURATION_MS? | default 0
    let time_nu_type = $execution_time | into duration --unit ms
    let startup_time = $nu.startup-time

    if not $execution_time_enabled and not $startup_time_enabled {
        return false
    }

    if $execution_time == "0823" {
        if $startup_time_enabled {
            let show = $startup_time >= $startup_threshold
            return $show
        }
    } else {
        if $execution_time_enabled {
            let show = $time_nu_type >= $execution_threshold
            return $show
        }
    }

    return false
}

# Get exit code
export def get-exit-code []: nothing -> number {
    let is_show_exit = is-config-enable $.display_elements.exit_code true
    if not $is_show_exit {
        return 0
    }

    return ($env.LAST_EXIT_CODE? | default "0" | into int)
}

# Get system icon (Nerd Font)
export def get-system-icon []: nothing -> string {
    let system_icon = is-config-enable $.display_elements.system_icon false

    let linux_distro_icons = {
        "alma"               : (icon-with-space "")
        "almalinux"          : (icon-with-space "")
        "almalinux9"         : (icon-with-space "")
        "alpine"             : (icon-with-space "")
        "aosc os"            : (icon-with-space "") # Tested
        "arch linux"         : (icon-with-space "") # Tested
        "artix linux"        : (icon-with-space "") # Tested
        "centos"             : (icon-with-space "")
        "coreos"             : (icon-with-space "")
        "debian"             : (icon-with-space "")
        "deepin"             : (icon-with-space "") # Tested
        "devuan"             : (icon-with-space "")
        "elementary"         : (icon-with-space "")
        "endeavouros"        : (icon-with-space "")
        "fedora linux"       : (icon-with-space "") # Tested
        "gentoo"             : (icon-with-space "")
        "mageia"             : (icon-with-space "")
        "manjaro"            : (icon-with-space "")
        "mint"               : (icon-with-space "")
        "nixos"              : (icon-with-space "") # Tested
        "opensuse"           : (icon-with-space "")
        "opensuse tumbleweed": (icon-with-space "") # Tested
        "raspbian"           : (icon-with-space "")
        "redhat"             : (icon-with-space "")
        "rocky"              : (icon-with-space "")
        "sabayon"            : (icon-with-space "")
        "slackware"          : (icon-with-space "")
        "ubuntu"             : (icon-with-space "") # Tested
        "void"               : (icon-with-space "") # Tested
    }

    if $system_icon {
        let system_type = $nu.os-info.name
        let system_name = sys host | get name

        let icon = match $system_type {
            "windows"   => (icon-with-space "")
            "linux"     => {
                $linux_distro_icons
                    | get -o --ignore-case $system_name
                    | default (icon-with-space "")
                }
            "android"   => (icon-with-space "")
            "macos"     => (icon-with-space "")
            "freebsd"   => (icon-with-space "")
            _           => ""
        }

        return $icon
    } else {
        ""
    }
}
