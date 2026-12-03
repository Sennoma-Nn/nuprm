use config-utils.nu *
use internal-utils.nu icon-with-space

# Converts RGB values to ANSI escape sequences for terminal colors
export def color-to-ansi [
    r: int              # Red component (0-255)
    g: int              # Green component (0-255)
    b: int              # Blue component (0-255)
    color_type: string  # Color type: "fg" (foreground) or "bg" (background)
    ansi_color: string  # If not enabled true_color use this (ansi m's arg (\e[?m))
]: nothing -> string {
    let is_true_color = is-config-enable $.compatibility.true_color true
    if $is_true_color {
        let ansi_str = match $color_type {
            "fg" => (ansi -e $"38;2;($r);($g);($b)m")
            "bg" => (ansi -e $"48;2;($r);($g);($b)m")
            _    => ""
        }
        return $"($ansi_str)"
    } else {
        let ansi_str = ansi -e $"($ansi_color)m"
        return $ansi_str
    }
}

# Adds prefix and suffix decorators around the given text
export def surround [
    text: any                      # Info text
    --left-char: string (-l) = ""  # Left decorator for info
    --right-char: string (-r) = "" # Right decorator for info
]: nothing -> string {
    if $text == "" {
        return ""
    }

    let out = [ $left_char, $text, $right_char ] | str join ""
    return $out
}

# Get characters from Power Line
export def dividers-char [
    name: string # Char name
]: nothing -> string {
    let char = match $name {
        "left_hard_divider"                 => (icon-with-space "\u{e0b0}" 0   ) # 
        "left_soft_divider"                 => (icon-with-space "\u{e0b1}" 0   ) # 
        "right_hard_divider"                => (icon-with-space "\u{e0b2}" 0   ) # 
        "right_soft_divider"                => (icon-with-space "\u{e0b3}" 0   ) # 
        "right_half_circle_thick"           => (icon-with-space "\u{e0b4}" 0   ) # 
        "right_half_circle_thin"            => (icon-with-space "\u{e0b5}" 0   ) # 
        "left_half_circle_thick"            => (icon-with-space "\u{e0b6}" 0   ) # 
        "left_half_circle_thin"             => (icon-with-space "\u{e0b7}" 0   ) # 
        "lower_left_triangle"               => (icon-with-space "\u{e0b8}" 0   ) # 
        "backslash_separator"               => (icon-with-space "\u{e0b9}" 0   ) # 
        "lower_right_triangle"              => (icon-with-space "\u{e0ba}" 0   ) # 
        "forwardslash_separator"            => (icon-with-space "\u{e0bb}" 0   ) # 
        "upper_left_triangle"               => (icon-with-space "\u{e0bc}" 0   ) # 
        "forwardslash_separator_redundant"  => (icon-with-space "\u{e0bd}" 0   ) # 
        "upper_right_triangle"              => (icon-with-space "\u{e0be}" 0   ) # 
        "backslash_separator_redundant"     => (icon-with-space "\u{e0bf}" 0   ) # 
        "flame_thick"                       => (icon-with-space "\u{e0c0}" 1   ) # 
        "flame_thin"                        => (icon-with-space "\u{e0c1}" 1   ) # 
        "flame_thick_mirrored"              => (icon-with-space "\u{e0c2}" 1 -b) # 
        "flame_thin_mirrored"               => (icon-with-space "\u{e0c3}" 1 -b) # 
        "pixelated_squares_small"           => (icon-with-space "\u{e0c4}" 1   ) # 
        "pixelated_squares_small_mirrored"  => (icon-with-space "\u{e0c5}" 1 -b) # 
        "pixelated_squares_big"             => (icon-with-space "\u{e0c6}" 1   ) # 
        "pixelated_squares_big_mirrored"    => (icon-with-space "\u{e0c7}" 1 -b) # 
        "ice_waveform"                      => (icon-with-space "\u{e0c8}" 1   ) # 
        "ice_waveform_mirrored"             => (icon-with-space "\u{e0ca}" 1 -b) # 
        "honeycomb"                         => (icon-with-space "\u{e0cc}" 1   ) # 
        "honeycomb_outline"                 => (icon-with-space "\u{e0cd}" 1   ) # 
        "lego_block_sideways"               => (icon-with-space "\u{e0d1}" 1   ) # 
        "trapezoid_top_bottom"              => (icon-with-space "\u{e0d2}" 0   ) # 
        "trapezoid_top_bottom_mirrored"     => (icon-with-space "\u{e0d4}" 0   ) # 
        "right_hard_divider_inverse"        => (icon-with-space "\u{e0d6}" 0   ) # 
        "left_hard_divider_inverse"         => (icon-with-space "\u{e0d7}" 0   ) # 
        _                                   => ""
    }

    return $char
}

# Make Power Line block
export def make-block [
    block_fg: string
    block_bg: string
    block_text: any
    text_fg: string
    --start-dividers: string (-s) = ""
    --end-dividers: string (-e) = ""
    --icon: string (-i) = ""
    --icon-with-space (-I)
    --display-if (-d) = true
    --force-display-dividers (-f)
    --start-dividers-bg: string (-S) = ""
    --end-dividers-bg: string (-E) = ""
] {
    let icon_str = if $icon != "" and $block_text != "" and $icon_with_space {
        $icon + " "
    } else { $icon }

    let block = if $display_if {
        [
            (ansi reset)
            $start_dividers_bg
            $block_fg
            $start_dividers
            (ansi reset)
            $block_bg
            $text_fg
            $" ($icon_str)($block_text) "
            (ansi reset)
            $end_dividers_bg
            $block_fg
            $end_dividers
            (ansi reset)
        ] | str join ""
    } else if $force_display_dividers {
        [
            (ansi reset)
            $start_dividers_bg
            $block_fg
            $start_dividers
            (ansi reset)
            $end_dividers_bg
            $block_fg
            $end_dividers
            (ansi reset)
        ] | str join ""
    } else { "" }

    return $block
}

export alias icon-with-space = icon-with-space
