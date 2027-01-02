# cli

English | [简体中文](README.zh-CN.md)

Declarative CLI builder, argument parser, help and man page renderer, shell completions, and ANSI styling for Graft and MoonBit. Pure MoonBit consumers get a strict zero-overhead core, while Graft users can derive parsers from structs or rows.

## Contents

- [Install](#install)
- [Packages](#packages)
- [Usage](#usage)
  - [Macro Parsing](#macro-parsing)
  - [Row Parsing](#row-parsing)
  - [ANSI Styling](#ansi-styling)
- [Pure MoonBit](#pure-moonbit)

## Install

```bash
graft add graft-contrib/cli
```

Importing `graft-contrib/cli` automatically exports `#@cli.args` via `export_macros = "./macros"`. To bind a custom alias in `graft.pkg`:

```moonbit nocheck
uses {
  "graft-contrib/cli/macros" @cli,
}
```

For pure MoonBit projects without Graft:

```bash
moon add graft-contrib/cli
```

## Packages

| Package | Purpose |
| --- | --- |
| `graft-contrib/cli` | Pure MoonBit command builder, parser, help/man/Markdown rendering, suggestions, and shell completions. |
| `graft-contrib/cli/ansi` | ANSI color level detection, styles, hyperlinks, and escape sequence parsing/stripping. |
| `graft-contrib/cli/macros` | Compile-time `#@cli.args` macro generating CLI parsers from struct definitions. |
| `graft-contrib/cli/row` | Graft structural CLI parsing, typed handler dispatch, and config override merging. |

## Usage

### Macro Parsing

Annotate a struct with `#@cli.args` to generate `::command()`, `::from_matches(...)`, `::parse_result(...)`, and `::parse(...)`:

```gmbt
#@cli.args(name="serve", about="Run HTTP server", version="0.1.0")
#derive(Eq, Debug)
struct ServeArgs {
  #@cli.opt(short="p", long="port", default="8080", env="PORT", help="Listen port")
  port : Int
  #@cli.flag(short="v", long="verbose", help="Verbose logging")
  verbose : Bool
  #@cli.arg(help="Document root", required=true)
  root : String
}

let args = ServeArgs::parse(["-v", "-p", "9090", "./public"])
// args == { port: 9090, verbose: true, root: "./public" }

let outcome = ServeArgs::parse_result(["--version"])
// outcome is Version("serve 0.1.0")
```

### Row Parsing

With `graft-contrib/cli/row`, parse structs or named rows directly without defining a manual `Command`, dispatch into typed handlers, or merge CLI overrides onto a base config:

```gmbt
#derive(Eq, Debug)
pub(all) struct ServeCfg {
  host : String
  port : Int32
  verbose : Bool
  tags : Array[String]
}

let cfg = @row.parse_struct[ServeCfg](
  ["--host", "127.0.0.1", "--port", "8080", "--tags", "api", "--tags", "v2"],
  name="serve",
  about="Run HTTP server",
)
// cfg == { host: "127.0.0.1", port: 8080, verbose: false, tags: ["api", "v2"] }

let updated = @row.merge_cli_overrides(
  cfg,
  ["--port", "9090", "--no-verbose"],
  name="serve",
)
// updated.port == 9090, updated.verbose == false
```

Thread environment lookups through `using`/`given` with `@row.CliEnv`:

```gmbt
given env : @row.CliEnv = @row.CliEnv::from_map(
  { "SVC_HOST": "0.0.0.0", "SVC_PORT": "8443" },
  prefix="SVC",
)

let from_env = @row.parse_struct_with_env[ServeCfg](["--verbose"], "serve")
// from_env.host == "0.0.0.0", from_env.port == 8443, from_env.verbose == true
```

### ANSI Styling

Extract a global `--color` flag before parsing subcommands, resolve the effective color level, and style terminal output:

```mbt nocheck
let (mode, rest) = @cli.extract_color_arg([
  "--color=always", "status", "--", "--color=never",
])
// mode == Always, rest == ["status", "--", "--color=never"]

let level = @ansi.resolve_color_level(mode, true)
let badge = @ansi.Style::new()
  .bold()
  .fg(@ansi.AnsiColor::Green)
  .paint_for("OK", level)
```

## Pure MoonBit

`graft-contrib/cli` enforces `mbt_compat = "strict"` and works directly in standard MoonBit projects without Graft:

```mbt nocheck
let app = @cli.Command::new("hello", "Greet someone", version="0.1.0")
  .opt(@cli.Opt::flag("loud", "Shout", short="l"))
  .arg(@cli.Arg::new("name", "Recipient", required=true))

match app.parse(["-l", "world"]) {
  Matched(m) => {
    let loud = m.has_flag("loud") // true
    let name = m.arg("name")      // Some("world")
    ignore((loud, name))
  }
  Help(cmd) => println(cmd.render_help())
  Version(v) => println(v)
}

let man = app.man_page()
let docs = app.markdown()
let comp = app.completions(@cli.Shell::Nushell)
```
