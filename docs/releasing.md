# Releasing Input Monitor

## Update Addon Gazette notes

When changing the TOC version, append a matching `release` in [GazetteProvider.lua](../InputMonitor/GazetteProvider.lua). Use the next numeric ID and keep previous records unchanged. Supply the headline and each change in English, German, French and Spanish, in that order. Use `new`, `improved`, `fixed` or `important`. The provider generates plain text for older receivers.

Run the [Gazette validator](https://github.com/simonjacknine/addongazette/blob/main/docs/VALIDATION.md) from the repository root with `gazette validate InputMonitor/GazetteProvider.lua --toc InputMonitor/InputMonitor.toc --locale enUS`. Repeat for `deDE`, `frFR`, `esES` and `esMX`. Use `--previous` to compare against the last published provider once available.

## GitHub release

1. Merge the changes for the new version into `main`, including the version in `InputMonitor/InputMonitor.toc`.
2. Save an unpublished GitHub release draft for a new tag such as `v1.1.2`, with the player-facing notes. Do not publish it yet.
3. Push that tag to GitHub at the same commit, after saving the draft. The tag must contain `.github/workflows/release-assets.yml`.
4. Wait for **Build GitHub release assets** and check the draft has both `InputMonitor-<version>.zip` and `SHA256SUMS.txt`. Then publish the draft manually.

The workflow accepts `vX.Y.Z` and `vX.Y.Z-hotfix`, and the numeric part must match the TOC. On a failed run, inspect the draft and assets before retrying; the workflow never replaces uploaded assets. GitHub's built-in source archives are not the addon ZIP.

## Automatic CurseForge upload

In **this repository** under **Settings → Secrets and variables → Actions**:

- Add a repository **secret** named `CF_API_TOKEN` containing a [CurseForge Upload API token](https://support.curseforge.com/support/solutions/articles/9000197321) authorized for Input Monitor (project 1849454).
- Add the repository **variable** `CURSEFORGE_ENABLED` with value `true` when you are ready to enable live uploads. Set it to `false` to pause them.

Publishing a stable GitHub release manually triggers **Publish GitHub release to CurseForge**. The GitHub release notes become the CurseForge changelog. The workflow uploads the same verified ZIP once for Classic Era, TBC, MoP Classic, Forever, and Retail. Update `tools/client-versions.json` when a supported game version changes; it is checked against the archive and the live CurseForge version list. Drafts and prereleases are not uploaded. The Actions **Run workflow** button only validates an already published release and never uploads.

A successful upload logs the file ID, but CurseForge may still be processing the file. If an attempted upload fails after reserving the tag, check the CurseForge project for the exact file before doing anything else. Never blindly retry or remove the reservation: the server may have received the ZIP. Existing releases are not backfilled automatically.
