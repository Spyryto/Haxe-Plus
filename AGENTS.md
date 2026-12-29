# Haxe Plus — development rules

- Use standard Haxe first: libraries, abstracts, externs and macros before compiler changes. A compiler fork requires an explicit decision backed by a minimal reproducible limitation.
- Prefer small independent modules, static types, clear APIs and explicit behavior. Avoid speculative abstractions and unnecessary dependencies.
- For repository discovery, start with `haxe -cp tools --run RepoTool index` and `find <literal>`. Prefer compiler-derived type information via `symbols <xml> [literal]` to guessing signatures from text.
- Never ask the programmer to repeat information already present and mechanically derivable from source, typed declarations, examples or tests. Write editorial guides for real user tasks, using concise prerequisites, runnable examples and expected results. Generated HTML and JSON are projections.
- Implement only the agreed capability. Add an executable example or regression test for new behavior.
- Run `haxe test.hxml` and `haxe docs.hxml`; report verification gaps. Do not merge if CI fails. For documentation changes, review the exact tested preview before merging.
- Keep changes reviewable and decisions concise.
