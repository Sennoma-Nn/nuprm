<h1>
  <img src="./images/icon.svg" alt="icon" width="48px" height="48px" style="vertical-align: middle; margin-right: 10px;" />
  <b>Nu</b>shell <b>Pr</b>ompt <b>M</b>anager
</h1>

## Introduction

**NuPrm** is a Nushell theme framework and theme management script that allows you to easily switch between different prompt themes, customize the appearance of your Nushell prompt, and manage prompt configurations through environment variables. It is written using Nushell scripts and integrates with Nushell functionality, while providing common interfaces to make it easier to build prompts

> A key design **difference** between NuPrm and projects like Oh-My-Posh is that NuPrm lets you configure detailed prompt formatting without modifying the theme files

## Installation
### Nupm Package Manager
1. Install the NuPrm package:
    ```nushell
    nupm install --git https://github.com/Sennoma-Nn/nuprm.git --branch stable
    ```

2. Add the following to your Nushell configuration file (`config nu`):
    ```nushell
    const nuprm_root = ...
    const nuprm_theme = $"($nuprm_root)/themes/simple-minimal.nu"
    use $nuprm_root
    nuprm load
    ```
    > The `nuprm_root` constant should be obtained by running `$env.NUPM_HOME | path join "modules" "nuprm"`. You need to manually replace the `...` in `const nuprm_root = ...` with that path

3. Restart your Nushell session:
    ```nushell
    exec $nu.current-exe
    ```

### Direct Git Clone
1. Clone this repository into your `.config` directory:
    ```nushell
    git clone -b stable https://github.com/Sennoma-Nn/nuprm.git ~/.config/nuprm
    ```

2. Add the following to your Nushell configuration file (`config nu`):
    ```nushell
    const nuprm_root = "~/.config/nuprm/nuprm"
    const nuprm_theme = $"($nuprm_root)/themes/simple-minimal.nu"
    use $nuprm_root
    nuprm load
    ```
    > You can `git clone` to any directory, as long as your `$nuprm_root` constant correctly points to where you cloned the repository + `/nuprm`. For example, if you `git clone` to `/tmp/aaa`, then it would be `/tmp/aaa/nuprm`

3. Restart your Nushell session:
    ```nushell
    exec $nu.current-exe
    ```

## Configuration

Add the following to your Nushell environment variables file (`config env`):

```nushell
$env.NUPRMCONFIG = {
    enabled: true,
    compatibility: {
        url: true,
        true_color: true,
        icon_with_space: true
    },
    display_elements: {
        system_icon: false,
        hostname: true,
        git: true,
        shells: true,
        startup_time: true,
        execution_time: true,
        exit_code: true
    },
    elements: {
        name: {
            full_name: {
                enabled: false,
                custom: {
                    enabled: false,
                    name: ""
                }
            }
        },
        path: {
            abbreviation: {
                truncate: {
                    enabled: true,
                    symbol: "…",
                    start_from_end: 3,
                    display_chars: 2
                },
                replace: {
                    enabled: true,
                    map: {
                      "~": "~"
                    }
                }
            }
        },
        git: {
            dirty: true,
            staged: true
        },
        time: {
            startup_threshold: 0.5sec,
            execution_threshold: 0.5sec
        }
    }
}
```

---

## Detailed Configuration

<details>
  <summary>(Click here for detailed configuration)</summary>

## Enable nuprm
- `enabled: true` - Enable nuprm
- `enabled: false` - Disable nuprm

## Compatibility configuration
### True color support
- `compatibility.true_color: true` - Enable true color support
- `compatibility.true_color: false` - Disable true color support

### Path URL support
- `compatibility.url: true` - Enable path URL support
- `compatibility.url: false` - Disable path URL support

### Power Line icon space
- `compatibility.icon_with_space: true` - Add space after the Power Line icon
- `compatibility.icon_with_space: false` - Do not add space after the Power Line icon
  > `compatibility.icon_with_space` is needed because the display width of Power Line icons isn't always 1 character, even though the actual space the icon occupies is 1 character. Without it, this could cause visual overlapping. If you are using the Mono variant of a Nerd Font, where the display width of each icon is exactly 1, this option is not needed

## Display elements configuration
- `display_elements.system_icon: true` - Display system icon
- `display_elements.system_icon: false` - Do not display system icon

- `display_elements.hostname: true` - Display hostname
- `display_elements.hostname: false` - Do not display hostname

- `display_elements.git: true` - Display Git repository information
- `display_elements.git: false` - Do not display Git repository information

- `display_elements.shells: true` - Display Shells information
- `display_elements.shells: false` - Do not display Shells information

- `display_elements.startup_time: true` - Display startup time (in place of execution time information)
- `display_elements.startup_time: false` - Do not display startup time (in place of execution time information)

- `display_elements.execution_time: true` - Display execution time information
- `display_elements.execution_time: false` - Do not display execution time information

- `display_elements.exit_code: true` - Display exit code information
- `display_elements.exit_code: false` - Do not display exit code information

## Elements configuration  
### Username configuration  
#### Display full name
- `elements.name.full_name.enabled: true` - Use the user's full name
- `elements.name.full_name.enabled: false` - Do not use the user's full name

- `elements.name.full_name.custom.enabled: true` - Use a custom user full name
- `elements.name.full_name.custom.enabled: false` - Do not use a custom user full name

- `elements.name.full_name.custom.name: ""` - Custom user full name to display

### Directory abbreviation configuration  
nuprm supports directory abbreviation, which consists of two parts: **truncation** makes long paths shorter; **replacement** displays specific directories as specific characters, similar to the default abbreviation of the home directory to the `~` character

#### Truncate
- `elements.path.abbreviation.truncate.enabled: true` - Enable directory truncation abbreviation
- `elements.path.abbreviation.truncate.enabled: false` - Disable directory truncation abbreviation

- `elements.path.abbreviation.truncate.symbol: "…"` - Set the symbol shown for abbreviated directories
  - For example, when the directory is `~/aaaaaa/bbbbbb/cccccc/dddddd`, with `symbol` = "…", `start_from_end` = 3, and `display_chars` = 2, it will be abbreviated as `~/aa…/bb…/cccccc/dddddd`
  > `symbol` can contain multiple characters, and its length is not counted toward `display_chars`. If the length of `display_chars` + `symbol` is greater than or equal to the directory name's length, the full directory name will be displayed directly. This avoids the abbreviated form being longer than the original.

- `elements.path.abbreviation.truncate.start_from_end: 3` - Start abbreviating from the Nth directory from the end
  - Set to `0` to disable abbreviation from the end and show the full path
  - Example: `~/.test/aaa/bbb/ccc/ddd/eee/fff/ggg` displays as follows under different settings:
    - 0: `~/.test/aaa/bbb/ccc/ddd/eee/fff/ggg`
    - 1: `~/.t/a/b/c/d/e/f/g`
    - 2: `~/.t/a/b/c/d/e/f/ggg`
    - 3: `~/.t/a/b/c/d/e/fff/ggg`
    - 4: `~/.t/a/b/c/d/eee/fff/ggg`
    - 5: `~/.t/a/b/c/ddd/eee/fff/ggg`

- `elements.path.abbreviation.truncate.display_chars: 2` - Number of characters to display after abbreviation
  - For example, set to 3: `/home/username/.test/123456/demo/path` will display as `~/.te/12/demo/path`

#### Replace
- `elements.path.abbreviation.replace.enabled: true` - Enable directory replacement abbreviation
- `elements.path.abbreviation.replace.enabled: false` - Disable directory replacement abbreviation

- `elements.path.abbreviation.replace.map: {}` - Custom directory replacement abbreviations
  - For example, set `~/Documents` to `📄`, and set the home directory to `~` or the Emoji `🏠`

### Git configuration  
- `elements.git.dirty: true` - Appends the `*` indicator after the Git branch name if unstaged changes are detected
- `elements.git.dirty: false` - Does not append the `*` indicator after the Git branch name, even if unstaged changes are detected

- `elements.git.staged: true` - Appends the `+` indicator after the branch name if staged changes are detected
- `elements.git.staged: false` - Does not append the `+` indicator after the branch name, even if staged changes are detected

### Time configuration  
- `elements.time.startup_threshold: 0.5sec` - Display time information when the startup time is greater than or equal to the specified time
- `elements.time.execution_threshold: 0.5sec` - Display time information when the execution time is greater than or equal to the specified time

## Theme Management
You can use the `nuprm theme list` command to view available themes:
> Using `nuprm theme list --preview` allows you to preview the prompt

```nushell
❯ nuprm theme list
# => ╭────┬───────────────────╮
# => │ #  │       name        │
# => ├────┼───────────────────┤
# => │ 0  │ azure.nu          │
# => │ 1  │ bubble.nu         │
# => │ 2  │ circuit.nu        │
# => │ 3  │ galaxy-dream.nu   │
# => │ 4  │ gxy.nu            │
# => │ 5  │ neon-night.nu     │
# => │ 6  │ power-blocks.nu   │
# => │ 7  │ retro-console.nu  │
# => │ 8  │ simple-minimal.nu │
# => │ 9  │ sunset-ocean.nu   │
# => │ 10 │ violet-line.nu    │
# => ╰────┴───────────────────╯
```

To set a theme, configure the `nuprm_theme` constant in your environment file:

```nushell
# Set theme
const nuprm_theme = $"($nuprm_root)/themes/theme-name.nu"
```

After modifying the configuration, restart your Nushell session or re-enter to apply changes:

```nushell
exec $nu.current-exe
```

</details>

---

## Script Errors?

<details>
  <summary>(Click here if you encounter script errors)</summary>

```nushell
# => Error: nu::parser::unknown_flag
# => 
# =>   × The get command doesn't have flag -o.
# =>    ╭─[/home/username/.config/nuprm/utils/config-utils.nu:8:39]
# =>  7 │     let user_config = $env.NUPRMCONFIG
# =>  8 │     return ($user_config | get $item -o | default $default)
# =>    ·                                       ┬
# =>    ·                                       ╰── unknown flag
# =>  9 │ }
# =>    ╰────
# =>   help: Available flags: --help(-h), --ignore-errors(-i),
# =>         --sensitive(-s). Use --help for more information.
```

If you get the error<br>``The `get` command doesn't have flag `-o`.``<br>then your Nushell version is below 0.105.0, you need to upgrade Nushell

---

```nushell
# => Error: nu::parser::variable_not_found
# => 
# =>   × Variable not found.
# =>     ╭─[/home/username/.config/nuprm/nuprm.nu:14:17]
# =>  13 │         if $is_enable {
# =>  14 │             use $nuprm_theme nuprm-theme
# =>     ·                 ──────┬─────
# =>     ·                       ╰── variable not found. 
# =>  15 │ 
# =>     ╰────
```

If you get the error<br>``Variable not found.``<br>then you haven't set the `nuprm_theme` constant

---

```nushell
# => Error: nu::parser::error
# => 
# =>   × Error: nu::shell::not_a_constant
# =>   │ 
# =>   │   × Not a constant.
# =>   │     ╭─[/home/username/.config/nuprm/nuprm.nu:14:17]
# =>   │  13 │         if $is_enable {
# =>   │  14 │             use $nuprm_theme nuprm-theme
# =>   │     ·                 ──────┬─────
# =>   │     ·                       ╰── Value is not a parse-time constant
# =>   │  15 │
# =>   │     ╰────
# =>   │   help: Only a subset of expressions are allowed constants during parsing.
# =>   │ Try
# =>   │         using the 'const' command or typing the value literally.
# =>   │ 
# =>     ╭─[/home/username/.config/nuprm/nuprm.nu:14:17]
# =>  13 │         if $is_enable {
# =>  14 │             use $nuprm_theme nuprm-theme
# =>     ·                 ────────────┬───────────
# =>     ·                             ╰── Encountered error during parse-time evaluation
# =>  15 │ 
# =>     ╰────
```

If you get the error<br>``Encountered error during parse-time evaluation``<br>then you set the `nuprm_theme` constant as a variable

---

```nushell
# => Error: nu::parser::module_not_found
# => 
# =>   × Module not found.
# =>     ╭─[/home/username/.config/nuprm/nuprm.nu:14:17]
# =>  13 │         if $is_enable {
# =>  14 │             use $nuprm_theme nuprm-theme
# =>     ·                 ──────┬─────
# =>     ·                       ╰── module ~/.config/nuprm/themes/never-gonna-give-you-up.nu not found
# =>  15 │ 
# =>     ╰────
# =>   help: module files and their paths must be available before your script is
# =>         run as parsing occurs before anything is evaluated
```

If you get the error<br>``module ... not found``<br>then the file pointed to by your `nuprm_theme` constant doesn't exist

</details>
