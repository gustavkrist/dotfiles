from xonsh.platform import ON_WINDOWS, ON_DARWIN, ON_LINUX

if $XONSH_INTERACTIVE:
    aliases |= {
        "cd": "z",
        "ls": "eza --icons=always --hyperlink=always",
        "la": "eza -a --icons=always --hyperlink=always",
        "ll": "eza -l --hyperlink=always",
        "py": "python3",
        "ipy": "ipython3",
        "rg": "rg --hyperlink-format=kitty",
        "tree": "tree --hyperlink",
        "lg": "lazygit",
        "cm": "chezmoi",
        "lgcm": 'lg -g $(chezmoi source-path)/.git -w $(chezmoi source-path)',
        "icat": "kitty +kitten icat",
        "psbx": "sbx -- pi",
        "psbxr": "sbx --rex -- pi",
        "hsbx": "sbx -- hax",
        "hsbxr": "sbx --rex -- hax",
        "..": lambda x: $[cd @("/".join([".."] * int(1 if not x else x[0])))],
        "richer": lambda x: $[rich @(x) --force-terminal | less -R],
    }

    if ON_WINDOWS:
        win_cmd_aliases = [
            "cls", "copy", "del", "dir", "erase", "md", "mkdir", "mklink",
            "move", "rd", "ren", "rename", "rmdir", "time", "type", "vol",
        ]
        for alias in win_cmd_aliases:
            aliases.pop(alias, None)
