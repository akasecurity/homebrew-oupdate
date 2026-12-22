# homebrew-oupdate

A [Homebrew](https://brew.sh) tap for [oUpdate](https://github.com/akasecurity/oupdate), which reviews package updates before they land and applies Homebrew formula, cask and npm updates on a Mac.

The formula installs a release tag of oUpdate and an `oupdate` command. Homebrew installs [Bun](https://bun.sh) with it. oUpdate has no runtime dependencies and nothing is built: the source tree is installed under `libexec`, and `oupdate` runs `bun` on it.

## Install

```sh
brew tap akasecurity/oupdate
brew trust --formula akasecurity/oupdate/oupdate
brew install oupdate
oupdate setup
```

Newer Homebrew asks you to trust a tap's formula before it loads it. Older versions have no `brew trust`: skip that step there.

`oupdate setup` runs once, to choose a reviewer model and store its key. See the [oUpdate README](https://github.com/akasecurity/oupdate#readme) for the rest.

## Update

The formula pins one release tag and is bumped by hand after each oUpdate release, so it can trail the newest tag. To pick up a bump:

```sh
brew update
brew upgrade oupdate
```

## Uninstall

```sh
brew uninstall oupdate
brew untrust --formula akasecurity/oupdate/oupdate
brew untap akasecurity/oupdate
```

Skip `brew untrust` on a Homebrew that has no `brew trust`.

This removes the command and the installed source tree. It does not remove your oUpdate configuration, state or logs, which live where you put them (by default under `~/.config/oupdate` and `~/.local/state/oupdate`).

## Scheduling the nightly job

`oupdate host --launchd-plist` prints a LaunchDaemon plist and writes nothing. Give it the stable paths Homebrew keeps, never a path inside `Cellar`: a versioned keg is deleted by `brew cleanup`, and the job would then fail to start.

On Apple silicon:

```sh
oupdate host --launchd-plist --label org.example.oupdate-apply --user USER --at 03:30 \
  --bun /opt/homebrew/bin/bun --app /opt/homebrew/opt/oupdate/libexec \
  --stdout /var/log/org.example.oupdate-apply.log \
  > org.example.oupdate-apply.plist
```

`--label`, `--user` and `--at` are required. `--stdout` can be left out only when you pass `--config FILE` and that file sets `apply.logFile` in a folder whose name has no `{date}` (the default sits beside it); otherwise the command stops and asks for `--stdout FILE`. `--home DIR` is needed when `--user` is not the user running the command.

On Intel, replace `/opt/homebrew` with `/usr/local`. `oupdate` refuses an `--app` inside a versioned `Cellar` keg and a `bun` inside one. See [Schedule it](https://github.com/akasecurity/oupdate#schedule-it) for installing the plist as root.

## Releasing a new version

After a new oUpdate release tag, set `url` in `Formula/oupdate.rb` to that tag's tarball and `sha256` to its checksum (the steps are in the comment at the top of the formula), run `brew style` and `brew audit --strict --online akasecurity/oupdate/oupdate`, and commit.

## License

The oUpdate source is under the MIT License. See the [oUpdate repository](https://github.com/akasecurity/oupdate/blob/main/LICENSE).
