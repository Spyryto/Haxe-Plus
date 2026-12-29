# Haxe Plus

Haxe Plus is an experimental collection of tools and extensions for standard Haxe. The aim is to make Haxe projects easier to understand, develop and maintain without introducing a framework or modifying the compiler.

## Try it

You need Haxe 4.x and Git on your PATH. No Haxelib packages are required.

```sh
git clone https://github.com/Spyryto/Haxe-Plus.git
cd Haxe-Plus
haxe docs.hxml
```

Open `build/docs/index.html` in your browser. The documentation, search and repository index work offline.

## Explore the code

From the repository root:

```sh
haxe -cp tools --run RepoTool index
haxe -cp tools --run RepoTool find RepoTool
```

These commands return JSON. Shortcuts: `hp.bat` on Windows, `./hp` on Unix.

## Contribute

Run `haxe test.hxml` before submitting changes. Read [AGENTS.md](AGENTS.md) for development rules and [Preview setup](docs/preview-setup.md) if you administer the preview site.

Haxe Plus is at an early stage. The documentation and repository discovery tools are implemented; language extensions are not yet part of the project.
