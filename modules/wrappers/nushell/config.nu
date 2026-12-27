# +---------------+
# | Miscellaneous |
# +---------------+
$env.config.show_banner = false

# nushell errors are so cool but they are too large :(
$env.config.error_style = "short"
$env.config.highlight_resolved_externals = true
$env.config.cursor_shape.emacs = "blink_line"
$env.config.use_kitty_protocol = true

# we want to cache this since it's slow to call
let hst = sys host
let os_ver = $hst.long_os_version

# path is not set on macOS for some reason
if $os_ver starts-with "macOS" {
    $env.PATH = ($env.PATH | prepend '/run/current-system/sw/bin/')
}

if ("/etc/motd" | path exists) {
    let text = open /etc/motd
    print -n (ansi yellow) $text
}

# +---------------+
# |    Colours    |
# +---------------+
let host_colors = {
    juno: {start: "0x4C6FFF", end: "0xB8A1FF"}
    callisto: {start: "0xB5B9FF", end: "0x2B2C49"}
    "ashleys-macbook-pro": {start: "0xBA5370", end: "0xF4E2D8"}
}

let user_colors = {
    #ashley: {start: "0xFF407D", end: "0xEE99C2"},
    root: {start: "0xF78181", end: "0xE74848"}
    ashley: {start: "0xFAC8CD", end: "0xB9B3F5"}
    callisto: {start: "0x640D5F", end: "0xD91656"}
}

# +---------------+
# |    Aliases    |
# +---------------+
alias explode = poweroff

# ls and eza
alias ll = ls -l
alias la = ls -a
alias lt = eza --tree
alias lla = ls -la

# git
alias gs = git status
alias gc = git commit -v
alias gd = git diff
alias gds = git diff --staged
alias ga = git add -A
alias gap = git add --patch
alias gp = git push

alias tg = tangled

# nix things
alias nrp = nix repl

alias nr = match $os_ver {
    $x if $x =~ '^Linux' => {
        if $hst.hostname starts-with "callisto" {
            nixos-rebuild switch --sudo --flake ~/sysflake
        } else { nh os switch }
    }
    $x if $x =~ '^macOS' => { nh darwin switch }
    _ => {
        error make {
            msg: "Cannot create rebuild alias"
            labels: [{text: "Not any recognized system" span: (metadata $os_ver).span}]
            help: "Try defining Nix rebuild behaviour for your current system"
        }
    }
}

# these are aliases that i made to work like fish ones.
# you type them, press enter, and can then add an arg to them!
# they're a bit more primitive than actual fish abbrevs, so depending
# on where the cursor should set, a whitespace needs to be added or not
$env.ABBREV_EXPANDABLE = {
    ns: "nix shell "
    nr: "nix run "
    nrr: "nix run nixpkgs#"
    nrt: "nix run git+https://tangled.org/"
}

$env.config.keybindings ++= [
    {
        name: abbr_expand
        modifier: none
        keycode: space
        mode: [emacs vi_insert]
        event: {
            send: executehostcommand
            cmd: "
            let line = (commandline)
            if ($line in $env.ABBREV_EXPANDABLE) {
                commandline edit --replace ($env.ABBREV_EXPANDABLE | get $line)
            } else {
                commandline edit --insert ' '
            }
        "
        }
    }
]

# +------------------+
# |     Keybinds     |
# +------------------+

$env.config.keybindings ++= [
    # rebind multiline to ctrl+enter and remove the old bind
    {
        name: multiline_ctrl_enter
        modifier: control
        keycode: enter
        mode: [emacs vi_insert]
        event: {edit: insertnewline}
    }
    {
        name: disable_alt_enter
        modifier: alt
        keycode: enter
        mode: [emacs vi_insert]
        event: null
    }
]

# +------------------+
# |     Commands     |
# +------------------+

# replacement for `command & disown`,
# spawn something and make it explode into the background instantly
def --wrapped sp [...cmd: string] {
    ^sh -c 'nohup "$@" >/dev/null 2>&1 &' sh ...$cmd
}

# +-----------------+
# |   Completions   |
# +-----------------+
# nushell does not do completions of other commands by itself
$env.CARAPACE_BRIDGES = 'bash'
let carapace_completer = {|place|
    let spans = $place.command
    let expanded = scope aliases | where name == $spans.0 | get -o 0.expansion

    let spans = if $expanded != null and not ($expanded starts-with "if ") {
        $spans | skip 1 | prepend ($expanded | split row " ")
    } else {
        $spans
    }

    carapace $spans.0 nushell ...$spans | from json
}

$env.config.completions.external = {
    enable: true
    max_results: 100
    completer: $carapace_completer
}

# +----------------+
# |     Prompt     |
# +----------------+
let colour_secondary = ansi magenta

def create_left_prompt [] {
    let hostname = if (which scutil | is-not-empty) {
        # getting hostname via other means on macOS is
        # unreliable, since it can change based on network
        ^scutil --get LocalHostName | str trim
    } else { 
        # split prevents stuff like .local prefixes
        $hst.hostname | split row '.' | first
    };
    let username = whoami
    let cwd = match (try { $env.PWD | path relative-to $nu.home-dir } catch { null }) {
        null => $env.PWD
        '' => '~'
        # another feature borrowed from fish, the dir shortening in the prompt cwd.
        # everything is shortened to three letters, except for the last entry
        $relative_pwd => (
            [~ $relative_pwd]
            | path join
            | path split
            | do { let p = $in; ($p | drop | each { str substring 0..2 }) ++ ($p | last 1) }
            | path join
        )
    }

    let c = $host_colors | get -o $hostname | default {start: "0x595CFF", end: "0xC6F8FF"}
    let hostname_fmt = $hostname | ansi gradient --fgstart $c.start --fgend $c.end
    let c = $user_colors | get -o $username | default {start: "0x640D5F", end: "0xD91656"}
    let username_fmt = $username | ansi gradient --fgstart $c.start --fgend $c.end

    $"($username_fmt) ($colour_secondary)󰁥(ansi reset) ($hostname_fmt) (ansi yellow)($cwd)"
}

def create_right_prompt [] {
    ()
}

$env.PROMPT_COMMAND = {|| create_left_prompt }
$env.PROMPT_COMMAND_RIGHT = {|| create_right_prompt }

$env.PROMPT_INDICATOR = {|| $"($colour_secondary) 󰘧 " }

$env.TRANSIENT_PROMPT_COMMAND = ""
