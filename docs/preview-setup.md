# Set up automatic pull request previews

This is a one-time setup for the repository owner. It allows you to open a live copy of Haxe Docs from a pull request before merging it.

**You should finish with a clickable preview link in the PR conversation, not just a ZIP artifact.**

## 1. Enable the preview website

1. Open [Haxe-Plus-Preview → Settings → Pages](https://github.com/Spyryto/Haxe-Plus-Preview/settings/pages).
2. Under **Build and deployment**, choose **Deploy from a branch**.
3. Select branch **main** and folder **/ (root)**, then save.
4. Wait for the initial Pages deployment. Check that [the preview homepage](https://spyryto.github.io/Haxe-Plus-Preview/) opens.

The preview repository contains generated website files only. Do not put project source code there.

## 2. Give the workflow permission to publish

The workflow runs in Haxe-Plus but needs to write to Haxe-Plus-Preview. A dedicated, narrowly scoped token is needed because the standard workflow token does not have write access to the second repository.

1. Open [GitHub → Fine-grained personal access tokens](https://github.com/settings/personal-access-tokens/new).
2. Name the token something recognizable, for example `Haxe Plus preview deployment`. Choose an appropriate expiration.
3. Set the resource owner to **Spyryto**. Under **Repository access**, choose **Only select repositories** and select **Haxe-Plus-Preview** only.
4. Under repository permissions, grant **Contents: Read and write**. Leave other optional permissions unset.
5. Generate and copy the token. Treat it as a password; do not paste it in chat, issues, or source files.

Now open [Haxe-Plus → Settings → Secrets and variables → Actions](https://github.com/Spyryto/Haxe-Plus/settings/secrets/actions).

1. Choose **New repository secret**.
2. Enter the name `HAXE_PLUS_PREVIEW_TOKEN`.
3. Paste the token into the secret value and save.

## 3. Publish the first preview

The workflow is already committed to the trusted `main` branch. Future successful PR CI runs trigger it automatically.

For a pull request that was already green before you configured the secret:

1. Open the PR and follow its successful **CI** check to the Actions run. Its URL ends in `/actions/runs/<number>`.
2. Copy the run number, not the PR number. Make sure that run is for the latest commit in the open PR and was triggered by a pull request (not a push).
3. Open [Actions → Publish Haxe Docs PR preview](https://github.com/Spyryto/Haxe-Plus/actions/workflows/docs-preview.yml).
4. Select **Run workflow**, choose branch **main**, paste the run number into `run_id` and start it.

When the workflow finishes, find the comment it added to the PR. Open its revision-specific preview link after Pages has deployed.

## Everyday use

Make a change in a PR. Once CI passes, the trusted workflow publishes the exact tested HTML artifact and updates the PR comment. The revision-specific link points to that published build; the stable alias `pr-N/` points to the latest successful preview for that PR. Closing the PR removes its hosted preview, and superseded revisions may disappear.

Review the preview before merging. No credential is given to the PR build, and the trusted publisher does not execute the downloaded artifact.

## If the preview does not appear

| Symptom | What to check |
| --- | --- |
| Preview hosting is not configured | The secret exists in **Haxe-Plus**, has the exact name above and is a repository secret. |
| Push fails with a permission error | The token has Contents read/write for **Haxe-Plus-Preview** and has not expired. |
| Stale or closed PR | Use the latest successful **pull_request** CI run for an open same-repository PR targeting main. |
| Preview comment exists but the link gives 404 | Wait for the preview repository's Pages deployment and check its Actions tab. Closing the PR also removes its preview. |

Previews are public. Do not publish private content or secrets. GitHub project Pages sites on the same hostname share a browser origin, so this is not a hard isolation boundary for untrusted code.
