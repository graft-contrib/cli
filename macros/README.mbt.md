# cli/macros

Compile-time `#@cli.args` macro plugin for `graft-contrib/cli` generating `::command()`, `::from_matches(...)`, `::parse_result(...)`, and `::parse(...)` from struct definitions.

## Features

- Field roles: `#@cli.opt(...)`, `#@cli.flag(...)`, and `#@cli.arg(...)` (with `Bool` defaulting to a flag and scalar/optional/array fields defaulting to options).
- Supported field types: `String`, `Int` / `Int32`, `Int64`, `Double`, `Bool`, `Option[T]`, `Array[String]`, `Array[Int]`, `Array[Int64]`, and `Array[Double]`.
- Compile-time validation for duplicate short/long names, built-in `-h`/`--help`/`-V`/`--version` collisions, default-value syntax, `possible_values` membership, and trailing multi-arg placement.
- Full option metadata: `short`, `long`, `value_name`, `default`, `default_missing_value`, `possible_values`, `value_delimiter`, `env`, `help`, `help_heading`, `required`, `negatable`, `hidden`, `global`, and `overrides_self`.

## Usage

Importing `graft-contrib/cli` automatically activates `cli/macros` via `export_macros = "./macros"`. To bind a custom alias in `graft.pkg`:

```moonbit nocheck
uses {
  "graft-contrib/cli/macros" @cli,
}
```

Annotate a struct with `#@cli.args`:

```gmbt
#@cli.args(name="deploy", about="Deploy service", version="1.0.0")
#derive(Eq, Debug)
struct DeployArgs {
  #@cli.opt(short="c", default="auto", default_missing_value="always", possible_values="auto,always,never", help="Color mode")
  color : String
  #@cli.opt(short="p", value_delimiter=",", help="Target ports")
  ports : Array[Int]
  #@cli.flag(short="v", help="Verbose logging")
  verbose : Bool
  #@cli.arg(help="Target cluster", required=true)
  cluster : String
}

let args = DeployArgs::parse(["-v", "--color", "-p", "80,443", "prod"])
```
