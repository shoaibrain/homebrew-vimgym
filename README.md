# homebrew-vimgym

The official Homebrew tap for [vimgym](https://github.com/shoaibrain/vimgym) —
AI session memory for developers. Local, fast, no cloud.

## Install

```bash
brew tap shoaibrain/vimgym
brew install vimgym
```

`vg` will be installed at `/opt/homebrew/bin/vg` (Apple Silicon) or
`/usr/local/bin/vg` (Intel) — always available, no shell activation needed.

## Run as a background service

```bash
brew services start vimgym
```

This launches the daemon at login via `launchd` and writes logs to
`/opt/homebrew/var/log/vimgym.log` (Apple Silicon).

```bash
brew services stop vimgym
brew services list | grep vimgym
```

## What's in this repo

This repo contains **only** the Homebrew formula. Source code, issues,
and pull requests live at [shoaibrain/vimgym](https://github.com/shoaibrain/vimgym).

Formula updates are opened automatically by the release workflow in the
main repo whenever a new GitHub Release is published.

## Manual install from a specific tag (HEAD)

```bash
brew install --HEAD shoaibrain/vimgym/vimgym
```

This builds against the current `main` branch of the source repo. Useful
for testing unreleased changes.

## License

MIT — see [LICENSE](LICENSE).
