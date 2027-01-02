# cli/row

Graft structural CLI helpers built on `graft-contrib/cli` for row/struct parsing, typed handler dispatch, and config override merging.

## Features

- Derives `Command` definitions, help output, and parsers directly from named rows (`#(...)`) and record structs (`Bool` -> flag, `T?` -> optional option, `Array[T]` -> repeatable option, `T` -> required option).
- Dispatches parsed arguments directly into multi-parameter functions via `run_with`, `run_with_named`, `run_with_struct`, and `run_with_struct_fields`.
- Merges CLI and environment overrides onto flat or nested config structs with negatable `--[no-]<flag>` support via `merge_cli_overrides` and `merge_deep_struct_overrides`.
- Threads environment lookups and help themes via `using`/`given` (`CliEnv`, `parse_row_with_env`, `parse_struct_with_env`, `merge_cli_overrides_with_env`, `help_for_struct_themed`).

## Usage

```gmbt
#derive(Eq, Debug)
pub(all) struct ServeCfg {
  host : String
  port : Int32
  verbose : Bool
  tags : Array[String]
}

let cfg = @row.parse_struct[ServeCfg](
  ["--host", "127.0.0.1", "--port", "8080", "--tags", "edge"],
  name="serve",
  about="Run HTTP server",
)

let merged = @row.merge_cli_overrides(
  cfg,
  ["--port", "9090", "--no-verbose"],
  name="serve",
)
// merged.port == 9090, merged.verbose == false

let greeting = @row.run_with_named[#(who : String, shout : Bool), String](
  ["--who", "graft", "--shout"],
  fn(who, shout) { if shout { "HELLO \{who}!" } else { "hello \{who}" } },
)
// greeting == "HELLO graft!"
```
