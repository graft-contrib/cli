# cli

[English](README.md) | 简体中文

面向 Graft 与 MoonBit 的声明式 CLI 构建器、参数解析器、帮助/man 页面生成器、shell 补全以及 ANSI 终端样式库。纯 MoonBit 项目可直接使用严格兼容的零额外开销核心包，Graft 用户还可通过宏或 row 类型直接派生解析器。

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

导入 `graft-contrib/cli` 会通过 `export_macros = "./macros"` 自动导出 `#@cli.args` 宏。如需自定义别名，可在 `graft.pkg` 中声明：

```moonbit
uses {
  "graft-contrib/cli/macros" @cli,
}
```

不使用 Graft 的纯 MoonBit 项目可直接安装：

```bash
moon add graft-contrib/cli
```

## Packages

| Package | Purpose |
| --- | --- |
| `graft-contrib/cli` | 纯 MoonBit 命令构建器、参数解析、帮助/man/Markdown 渲染、拼写建议与 shell 补全。 |
| `graft-contrib/cli/ansi` | ANSI 色彩等级检测、样式构建、终端超链接及转义序列解析/剥离。 |
| `graft-contrib/cli/macros` | 编译期 `#@cli.args` 宏，从 `struct` 定义直接生成 CLI 解析器。 |
| `graft-contrib/cli/row` | Graft 结构化 CLI 解析、强类型 handler 分发以及配置覆盖合并。 |

## Usage

### Macro Parsing

为 `struct` 添加 `#@cli.args` 标注，即可自动生成 `::command()`、`::from_matches(...)`、`::parse_result(...)` 和 `::parse(...)`：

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
// outcome 为 Version("serve 0.1.0")
```

### Row Parsing

使用 `graft-contrib/cli/row`，无需手写 `Command` 即可直接从 `struct` 或 named tuple 解析参数、分发到强类型 handler，或在基础配置上叠加 CLI 覆盖项：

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

结合 `using`/`given` 与 `@row.CliEnv` 透传环境变量查询：

```gmbt
given env : @row.CliEnv = @row.CliEnv::from_map(
  { "SVC_HOST": "0.0.0.0", "SVC_PORT": "8443" },
  prefix="SVC",
)

let from_env = @row.parse_struct_with_env[ServeCfg](["--verbose"], "serve")
// from_env.host == "0.0.0.0", from_env.port == 8443, from_env.verbose == true
```

### ANSI Styling

在解析子命令前提取全局 `--color` 参数，结合终端能力解析色彩等级并着色输出：

```mbt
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

`graft-contrib/cli` 启用了 `mbt_compat = "strict"`，可在不依赖 Graft 的标准 MoonBit 项目中直接使用：

```mbt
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
