# Haxe Plus — development rules

- Use standard Haxe first: libraries, abstracts, externs and macros before compiler changes. A compiler fork requires an explicit decision backed by a minimal reproducible limitation.
- Prefer small, independent modules, static types, clear APIs and explicit behavior. Avoid frameworks, unnecessary dependencies and speculative abstractions.
- Implement only the agreed capability. Keep unrelated refactors out of a task.
- Add a minimal executable example or regression test for every new capability. Preserve existing behavior unless a change is agreed.
- Keep documentation close to the capability. Do not duplicate specifications across README, issues and source files.
- Run `haxe test.hxml` before proposing a change; report any verification that could not be performed. Do not merge if CI fails.
- Keep changes reviewable: concise commits, precise issue scope and short summaries of decisions and trade-offs.
