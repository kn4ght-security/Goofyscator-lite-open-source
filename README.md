# goofuscator-lite (remake)

Inspired by goofyscator v14.1 samples. Not the official product.

## Requirements
- Lua 5.1+ or Lua 5.4 (`lua` on PATH)

## Usage
```bash
lua goofuscator.lua input.lua [output.lua] [--tier=cat|fox|tiger] [--seed=N]
```

Tiers (approx size for tiny scripts):
- cat  ~80–120 KB baseline
- fox  ~100–150 KB
- tiger ~120–200 KB

Output is always **2 lines** (header + body).

## Notes
- Luau-only syntax in the *payload* (e.g. `continue`) is fine when run under Roblox Luau.
- Stdlib anti-tamper is embedded by default (runtime error-1501 style checks).
- This is a remake VM + encoder, not a byte-identical goofyscator compiler.
