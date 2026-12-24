# Gaffer

Teaches the macOS 27 search bar to read K, M, B and T in currency conversions. (On a film set, the gaffer runs the
lights. This one works on Spotlight.)

![Typing 30K usd cny, 5B cad cny and 2T jpy usd into the search bar; each is converted](docs/demo.gif)

| You type | macOS reads |
|---|---|
| `30K usd cny` | `30000 usd cny` |
| `1.5m usd to cny` | `1500000 usd to cny` |
| `5B cad cny` | `5000000000 cad cny` |
| `2T jpy usd` | `2000000000000 jpy usd` |

Upper or lower case, with or without "to" or "in". Apple still does the conversion, with its own rates and its own card.
A letter only counts when two currency codes follow, so `300 K to C`, `5 m to ft` and `5 mb to gb` are left alone.

It can also make the empty field say "Search" instead of "Search or Ask" (English only).

## Requirements

**System Integrity Protection (SIP) must be off.** The patch loads a library into an Apple app, and macOS does not allow
that with SIP on. Turning SIP off weakens the security of the whole Mac. If yours is on, this is not a good reason to
turn it off; `gaffer on` refuses to install and changes nothing.

- Tested on macOS 27.2.1 (26B131) on one Apple silicon Mac, and nowhere else.
- Xcode or its command line tools, to build it.

It uses private parts of macOS, so an update can break it. When the method it changes is missing or different, that
feature does nothing.

## Install

```sh
git clone https://github.com/n0ah37/gaffer.git
cd gaffer
make
./gaffer on
```

Keep the folder where it is: the login item points to it.

```sh
./gaffer on                  # everything, now and at every login
./gaffer off                 # back to Apple's version, login item removed
./gaffer off search-label    # one feature
./gaffer status
```

Each change restarts the search bar once. To uninstall, run `./gaffer off` and delete the folder.

## How it works

In macOS 27.2 the search bar is an app called Siri AI, started by the launchd job `com.apple.campo`.

1. `gaffer on` writes a copy of that job into `state/` and loads it in place of Apple's, for your user only. No
   system file changes.
2. The copy starts Siri AI through `launch.sh`, which sets `DYLD_INSERT_LIBRARIES` for Siri AI and nothing else.
3. The library replaces `+[Calculate evaluate:options:resultHandler:]` with a version that writes the number out and then
   calls Apple's.
4. A login item, `~/Library/LaunchAgents/io.noahhuang.gaffer.plist`, does the swap again at login.

If Siri AI crashes with the library loaded, it starts again without it and stays that way until you run `on`.

The library sends nothing anywhere and stores nothing.

## Tests

`make test` checks the rewrite, then runs Apple's own calculator query with and without the patch and compares the
answers. It needs a network connection for the exchange rates.

## License

MIT. Not affiliated with Apple.
