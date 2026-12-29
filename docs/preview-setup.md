# Haxe Docs previews

The trusted default-branch workflow publishes the already-tested `haxe-docs` artifact from successful same-repository CI pull-request runs to the public Haxe-Plus-Preview repository. It does not execute the artifact. Revision URLs are immutable while hosted; an alias tracks the latest successful run. Closed PRs and superseded revisions are removed. A PR comment reports the URL (Pages publication may still be pending).

## One-time setup

1. In Haxe-Plus-Preview, Settings > Pages, select Deploy from a branch, `main`, root.
2. Create a fine-grained GitHub token restricted to Haxe-Plus-Preview with Contents read/write.
3. In Haxe-Plus, Settings > Secrets and variables > Actions, add repository secret `HAXE_PLUS_PREVIEW_TOKEN`. Never paste the token into chat or source.
4. Once this trusted workflow is on main, use Actions > Publish Haxe Docs PR preview > Run workflow with a successful current PR CI run ID. Future successful PR runs trigger publication automatically.

Previews are public; do not publish secrets or untrusted code. Project Pages sites on the same github.io hostname share an origin, not a hard security boundary. Only same-repository open PRs targeting main qualify; stale runs and forks are skipped.
