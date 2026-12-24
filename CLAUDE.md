# Gaffer

Changes the macOS 27 search bar. Features, each switched on its own (`./gaffer on|off <feature>`):

- `suffixes` (`src/suffixes.m`, `src/expand.h`): K, M, B and T in currency conversions.
- `search-label` (`src/search-label.m`): the empty field says "Search", not "Search or Ask".

How it works is in `README.md`. When changing it:

- `src/patch.m` is the library's entry point. Every hook goes through `SPHook`, which checks the method's type
  encoding and does nothing if it differs.
- Siri AI is sandboxed: once running, the library cannot read or write files or start programs.
- No system files, boot-args or feature flags. Never set `DYLD_INSERT_LIBRARIES` for the login session. No relaunch loop.
- Do not hook anything that runs on every key unless there is no other way.
- Never test by typing into the desktop someone is using.

`make test` checks the rewrite, then Apple's own calculator query with and without the patch (needs a network).
