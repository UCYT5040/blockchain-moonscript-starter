# BlockChain MoonScript Starter

Starter template for writing ComputerCraft programs in [MoonScript](https://moonscript.org/) on BlockChain, compiling to clean Lua alongside LuaLS (LuaCATS) type definitions for the compiled Lua output and BlockChain APIs.

## Build

Requires `moonc` (MoonScript compiler) and `lua` (or `luajit`):

```bash
make build
# or:
./scripts/build.sh
```

This compiles `src/*.moon` into `dist/promises.lua` + `dist/main.lua`, and packages a single drop-in `dist/bundle.lua`. Copy `dist/bundle.lua` onto a BlockChain computer or CraftOS-PC and run `bundle`.

## MoonScript Conventions for BlockChain

- Top-level `require "client"` exports use `.` (no implicit `self`): `client.connect!`
- `ClientAPI` methods use `\` (MoonScript's method call, compiled to `:` in Lua): `api\listen!`, `api\getBalance!`, `api\sendP2P peer_id, msg`
- P2P callbacks (`onP2PMessage`, `onP2PRequest`) use thin arrows (`->`), not fat arrows (`=>`), because BlockChain invokes them without `self`.
- Async `ClientAPI` methods return TSTL `__TS__Promise` values whose `then` invokes callbacks as `(_, value)` — see `src/promises.moon` (`await_promise`).

## Editor Types

`.luarc.json` and `types/` provide LuaLS / LuaCATS definitions (`types/client.lua`, `types/crypto.lua`, `types/protocol.lua`, `types/craftos.lua`) for the compiled Lua files in `dist/`.

## Testing

```bash
make test
```
