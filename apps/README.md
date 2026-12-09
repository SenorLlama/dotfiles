# App settings

`bootstrap.sh` restores what is in these folders. To refresh them from your current Mac, run:

```sh
./scripts/export-app-settings.sh
```

| App | What's stored | How it's restored |
| --- | --- | --- |
| iTerm2 | `iterm2/com.googlecode.iterm2.plist` | iTerm2 is told to load its settings from this folder, so changes save back here |
| Sublime Text | `sublime/User/` (settings, key bindings, Package Control list) | `Packages/User` is symlinked to this folder, and Package Control reinstalls your packages on first launch |
| Raycast | `raycast/*.rayconfig` (password protected export) | bootstrap opens the file and Raycast asks for the password |
| GoLand | `goland/settings.zip` | manual: File > Manage IDE Settings > Import Settings |

**This repo is public.** Don't commit tokens or license keys. Raycast exports are encrypted with your password. Look over Sublime's `User` folder before you commit it, because some plugins save API keys there.
