# Rex Configuration

Configuration for [Rex](https://www.superlogical.com/rex/docs/what-is-rex), the terminal and multiplexer from Superlogical.

## Setup

1. Install Rex for Mac (https://www.superlogical.com/rex/docs).
2. If `~/.config/rex` exists, move it away first.
3. Clone the repo into `~/.config/rex`:
   ```sh
   git clone git@github.com:kanthorlabs/rex.git ~/.config/rex
   ```
   If `XDG_CONFIG_HOME` is set, clone into `$XDG_CONFIG_HOME/rex` instead.
4. Run the setup command:
   ```sh
   ~/.config/rex/bin/rex-setup
   ```
5. Make sure that `rex keymap` lists the bindings from `init.lua`.

`bin/rex-setup` does these steps. Each step changes nothing if it is already done, so you can run the command again at any time:

- If `sessions.conf` does not exist, it copies `sessions.conf.example` to `sessions.conf`.
- If `~/.zshrc` does not source `shell/rex.zsh`, it adds the line.
- It installs and restarts the `launchd` agent for the pinned sessions.
- It runs `rex config check`, then `rex config reload`.

The shell hook shows the git repo, branch, commit email, and AWS profile in the pane label, and the shortcut hints below the prompt. The hook runs only inside Rex. Outside Rex, `REX_BLOCK` is not set and the hook does nothing.

## App settings

Rex keeps appearance settings in the app, not in `init.lua`. Use the theme that Rex ships. Set these values by hand in Rex › Settings:

| Setting | Value |
| --- | --- |
| Interface › Override Window Appearance › Window transparency | 95% |
| Interface › Override Window Appearance › Background blur | 30 |
| Terminal › Selection › Copy on selection | On |

## Agent skill

The skill lets Claude Code, Codex, OpenCode and Pi control Rex with the `rex` CLI.

1. Install the skill for every agent on the machine:
   ```sh
   rex skill setup
   ```
2. Make sure that the skill and the hook show `current`:
   ```sh
   rex skill status
   ```
3. Start a new agent session inside a Rex pane.

Rex follows `CLAUDE_CONFIG_DIR` and `CODEX_HOME` if they are set. To remove the skill and the hooks, run `rex skill remove`.

## Shortcuts

| Action | Shortcut |
| --- | --- |
| Move cursor one word left / right | `Opt+Left` / `Opt+Right` |
| Move cursor to line start / end | `Cmd+Left` / `Cmd+Right` |
| Insert a newline without submit | `Shift+Enter` |
| Move tab left / right | `Cmd+Shift+Left` / `Cmd+Shift+Right` |
| Go to split on the left / right / above / below | `Ctrl+Shift+Arrow` |
| Split pane side by side (left / right) | `Cmd+D` |
| Split pane stacked (top / bottom) | `Cmd+Shift+D` |
| Go to tab N | `Cmd+1` to `Cmd+9` (Rex default) |
| Close current pane | `Cmd+W` |
| New tab (in a pinned session, it opens in the session directory, else in the directory of the current pane) | `Cmd+T` |
| New session in the directory of the current pane | `Cmd+N` |

`shell/rex.zsh` shows these shortcuts below the prompt in a Rex pane. It uses `zle -M`, so the hints do not stay in the scrollback and do not trigger the Powerlevel10k instant prompt warning.

## Pane label

`shell/rex.zsh` sets the pane label at each prompt with `rex block rename`:

| Location | Label |
| --- | --- |
| Git repo with an AWS profile | `repo:branch · email · aws:profile` |
| Git repo without an AWS profile | `repo:branch · email` |
| AWS profile only | `aws:profile` |
| Neither | `shell` |

The email is the value of `git config user.email`, the email for the next commit. If it is empty, the label leaves it out. The AWS profile comes from `AWS_PROFILE`, else from `AWS_DEFAULT_PROFILE`. The hook calls `rex` only when the label changes, and runs it in the background.

## Change the config

1. Edit `init.lua`.
2. Run `rex config check`.
3. Run `rex config reload`.

Rex runs Lua 5.1. Write bytes with decimal escapes, for example `"\27b"` for `ESC b`. Lua 5.1 does not support `\x` escapes.

The `rex` CLI loads `init.lua` on the server machine. Rex does not watch the file, so reload after each change.

## Pinned sessions

The sessions in `sessions.conf` always exist on the Rex server. The file is local to each machine, and git ignores it. Write one session on each line, the label and then the directory:

```text
notes ~/Documents/notes
dotfiles ~/Projects/dotfiles
```

A leading `~/` expands to the home directory. Rex ignores empty lines and lines that start with `#`.

`bin/rex-keep-sessions` creates a missing session with one tab in the session directory. It checks when the server starts and after each `session_destroyed` event. It does not start the server. A `launchd` agent keeps the script running. `bin/rex-setup` installs the agent.

Remove the agent:

```sh
launchctl bootout gui/$(id -u)/com.kanthorlabs.rex-keep-sessions
rm ~/Library/LaunchAgents/com.kanthorlabs.rex-keep-sessions.plist
```

In these sessions, `Cmd+T` opens the new tab in the session directory, not in the directory of the current pane. In other sessions, `Cmd+T` opens the new tab in the directory of the current pane.

To change the list, edit `sessions.conf`, then run `bin/rex-setup`.
