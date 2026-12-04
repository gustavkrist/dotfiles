from xonsh.platform import ON_WINDOWS, ON_DARWIN, ON_LINUX
import os

### SYSTEM ENV ################################################################

if ON_WINDOWS:
    $HOME = $USERPROFILE
$EDITOR = $(which nvim)
$PAGER = "less"
$LESS = "-R"
$LANG = "en_US.UTF-8"
$LC_CTYPE = "en_US.UTF-8"
$COLORTERM = "truecolor"
$XDG_CONFIG_HOME = fp"{$HOME}/.config"
$XDG_DATA_HOME = fp"{$HOME}/.local/share"
$XDG_CACHE_HOME = fp"{$HOME}/.cache"
$DOTNET_ROOT = fp"{$HOME}/.dotnet"
$DOTNET_CLI_TELEMETRY_OPTOUT = "1"

### PATH ######################################################################

$PATH.append(p"$HOME/.local/bin")

if ON_DARWIN or ON_LINUX:
    source-sh "$HOME/.cargo/env"
    $PATH.append("/usr/local/bin")
    $PATH.append("$HOME/.npm-global-bin")
    $PATH.append("$HOME/.dotnetup")
    $PATH.append("$HOME/go/bin")
    $PATH.append("$HOME/.dotnet")
    $PATH.append("$HOME/.dotnet/tools")
    if os.path.exists(f"{$HOME}/.dotnetup/dotnetup"):
        source-zsh $("$HOME/.dotnetup/dotnetup" env script --shell zsh --dotnet --dotnetup)
    if not os.path.exists(f"{$XDG_DATA_HOME}/yabai/padding.txt"):
        mkdir -p $XDG_DATA_HOME/yabai
        echo 8 > $XDG_DATA_HOME/yabai/padding.txt

if ON_WINDOWS:
    $PATH.append(p"$HOME/.dotnetup")
    $PATH.append(p"$HOME/.dotnet")
    $PATH.append(p"$HOME/.dotnet/tools")
    $DOTNET_ROOT = p"$HOME/AppData/Local/dotnetup/dotnet"

### COLORED MAN PAGES #########################################################

if $XONSH_INTERACTIVE:
    $LESS_TERMCAP_md = "\x1b[1m\x1b[34m"
    $LESS_TERMCAP_me = "\x1b(B\x1b[m"
    $LESS_TERMCAP_mb = "\x1b[5m"
    $LESS_TERMCAP_us = "\x1b[32m"
    $LESS_TERMCAP_ue = "\x1b(B\x1b[m"
    $LESS_TERMCAP_so = "\x1b[7m"
    $LESS_TERMCAP_se = "\x1b[27m"

### AI ENV ####################################################################

# -- AI -----------------------------------------------------------------------

if os.path.exists("$HOME/neuralwatt"):
    $NEURALWATT_API_KEY = $(cat $HOME/.neuralwatt)
    $ANTHROPIC_BASE_URL = "https://api.neuralwatt.com"
    $ANTHROPIC_AUTH_TOKEN = $NEURALWATT_API_KEY
    $ANTHROPIC_MODEL = "deepseek-v4.1-flash"
    $ANTHROPIC_DEFAULT_OPUS_MODEL = "deepseek-v4.1-flash"
    $ANTHROPIC_DEFAULT_SONNET_MODEL = "deepseek-v4.1-flash"
    $ANTHROPIC_DEFAULT_HAIKU_MODEL = "deepseek-v4.1-flash"
    $CLAUDE_CODE_SUBAGENT_MODEL = "deepseek-v4.1-flash"
    $CLAUDE_CODE_EFFORT_LEVEL = "max"
    $CLAUDE_CODE_AUTO_COMPACT_WINDOW = 786432
