# Haxe Plus

Experimental extensions and tools built on standard Haxe, favoring simplicity, static typing and minimal dependencies.

Install Haxe 4.x and Git, then work from the repository root:

```sh
haxe test.hxml
haxe docs.hxml
```

Open `build/docs/index.html` in a browser. For programmatic discovery:

```sh
haxe -cp tools --run RepoTool index
haxe -cp tools --run RepoTool find RepoTool
haxe -cp tools --run RepoTool symbols build/tools-api.xml RepoTool
```

The same commands are available as `hp.bat` on Windows and `./hp` on Unix.
Documentation is derived where possible; see [AGENTS.md](AGENTS.md).
