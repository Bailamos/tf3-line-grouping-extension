# Transport Fever 3 mods

This repository contains `bailando_line_group_manager_extension`, a mod that adds line group management to the original line manager.

## Requirements

- Transport Fever 3, including its API and base-game Teal definitions, for type checking and in-game testing.
- Lua and LuaRocks. The current test setup has been verified with Lua 5.1 in Linux/WSL.
- Teal (`tl`) to load and type-check `.tl` source files.
- Busted to run the Lua unit tests. It installs `luassert`, which provides deep table assertions.

On Debian/Ubuntu or WSL with Ubuntu, install the system tools:

```bash
sudo apt update
sudo apt install lua5.1 liblua5.1-0-dev luarocks build-essential
```

## Install project dependencies

Run these commands from the repository root:

```bash
luarocks --lua-version=5.1 --tree=./.rocks install tl
luarocks --lua-version=5.1 --tree=./.rocks install busted
```

These commands install dependencies into this repository's `.rocks/` directory, which is ignored by Git. They do not install them globally.

## Run unit tests

From the repository root:

```bash
.rocks/bin/busted \
  --helper=bailando_line_group_manager_extension/tests/helper.lua \
  bailando_line_group_manager_extension/tests
```

The helper enables Teal's module loader so Lua tests can `require()` the mod's `.tl` utilities. Test files use Busted's default naming convention, `*_spec.lua`.

To run only one test suite:

```bash
.rocks/bin/busted \
  --helper=bailando_line_group_manager_extension/tests/helper.lua \
  bailando_line_group_manager_extension/tests/balance_chart_spec.lua
```

## Check Teal types

Edit `tlconfig.lua` so its first two `include_dir` entries point to your installation's:

```text
Transport Fever 3/api/tealdef
Transport Fever 3/base/tealdef
```

Then run, for example:

```bash
.rocks/bin/tl check \
  bailando_line_group_manager_extension/content/gui/utils/balance_chart_util.tl \
  bailando_line_group_manager_extension/content/gui/recipies/line_group_stats_chart.recipe.tl
```

Type checking is separate from Busted: the runtime Teal loader does not replace `tl check`.
