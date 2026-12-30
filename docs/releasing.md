# Releasing Input Monitor

## Privacy checks

Before committing, check the effective Git author and committer locally with `git var GIT_AUTHOR_IDENT` and `git var GIT_COMMITTER_IDENT`. Use the no-reply address shown in your GitHub email settings, for example with `git config --local user.email "ID+LOGIN@users.noreply.github.com"`. Check both identities again after changing the setting. Do not copy identity output into public logs.

Keep [PRIVACY.md](../PRIVACY.md) and its [German translation](DATENSCHUTZ.md) aligned with the actual package. Starting with 1.6.0, the CurseForge publisher adds a short notice and links to the notice at the release tag. The preview and upload use the same text. Confirm the tagged file exists and the link appears only once. The publisher does not edit the project's general description.

Once 1.6.0 is live and the notice is available on GitHub, use this text for the general CurseForge description.

> **Privacy** · InputMonitor processes inputs locally in WoW. It does not read chat messages or transmit your inputs. Statistics are off by default. Saving a session stores totals and a timestamp on your computer. Before streaming, check **Chat or text field → Privacy mode** in each profile. Use `/inputmonitor privacy` to manage or erase local data. [Privacy notice in English and German](https://github.com/simonjacknine/inputmonitor/blob/main/PRIVACY.md)

## Update Addon Gazette notes

The [Addon Gazette generator](https://github.com/simonjacknine/addongazette/blob/f592def4ff6ef4ae81dc661616c2d2fd21907d62/tools/generate.py) reads Markdown so the ZIP can be verified while the GitHub release is still a draft.

1. Update `## Version` in [InputMonitor.toc](../InputMonitor/InputMonitor.toc). Add a new section at the top of the [English](../CHANGELOG.md), [German](../CHANGELOG.de.md), [French](../CHANGELOG.fr.md) and [Spanish](../CHANGELOG.es.md) changelogs.
2. Use the same `## [X.Y.Z] - YYYY-MM-DD` heading in all four files. Group translated bullets under `### Added`, `### Changed`, `### Fixed` or `### Important`. Keep the section names in English.
3. From the repository root, run the commands below. Use Python 3.12 with a virtual environment activated, Node.js 24 and a checkout of Addon Gazette at the revision pinned in [release-assets.yml](../.github/workflows/release-assets.yml). Adjust the CLI path for your checkout.

```sh
python3 -m pip install 'lupa==2.8'
python3 tools/update_gazette.py --cli /path/to/addongazette/tools/gazette
python3 -m unittest discover -s tests
```

Review and commit the TOC, four changelogs, generated [GazetteProvider.lua](../InputMonitor/GazetteProvider.lua) and [ID ledger](../.gazette/InputMonitor.json) together. The ledger preserves IDs 1–5 and the original translations imported from v1.1.5. These snapshots take precedence over Markdown for those releases. Keep published entries unchanged and never reinitialize the ledger. The helper maps `esMX` to `esES` after generation. Other unsupported locales use English.

The helper rejects changes to the dates, headings and bullets of imported releases in any language. Add corrections to a new release so the published history stays intact.

Pull requests, pushes to `main` and manual runs regenerate the provider, check for uncommitted differences, run the tests and verify the provider and TOC in the final ZIP. Only a tag push can attach files to a release draft.

When adding or renaming graphics, update `REQUIRED_ART` in [package_release.py](../tools/package_release.py). The package builder and CurseForge publisher both check this list.

## GitHub release

1. Merge the changes for the new version into `main`, including the version in `InputMonitor/InputMonitor.toc`.
2. Save an unpublished GitHub release draft for a new tag such as `v1.1.2`, with the player-facing notes. Do not publish it yet.
3. Push that tag to GitHub at the same commit, after saving the draft. The tag must contain `.github/workflows/release-assets.yml`.
4. Wait for **Build GitHub release assets** and check the draft has both `InputMonitor-<version>.zip` and `SHA256SUMS.txt`. Then publish the draft manually.

The workflow accepts `vX.Y.Z` and `vX.Y.Z-hotfix`, and the numeric part must match the TOC. A hotfix uses the same Gazette ID and notes as the numeric version. The ZIP filename retains the suffix. Inspect the draft and assets before retrying a failed run because the workflow never replaces uploaded assets. GitHub's built-in source archives are not the addon ZIP.

## Automatic CurseForge upload

In **this repository** under **Settings → Secrets and variables → Actions**:

- Add a repository **secret** named `CF_API_TOKEN` containing a [CurseForge Upload API token](https://support.curseforge.com/support/solutions/articles/9000197321) authorized for Input Monitor (project 1849454).
- Add the repository **variable** `CURSEFORGE_ENABLED` with value `true` when you are ready to enable live uploads. Set it to `false` to pause them.

Publishing a stable GitHub release manually triggers **Publish GitHub release to CurseForge**. The GitHub release notes become the CurseForge changelog. The workflow uploads the same verified ZIP once for Classic Era, TBC, MoP Classic, Forever, and Retail. Update `tools/client-versions.json` when a supported game version changes; it is checked against the archive and the live CurseForge version list. Drafts and prereleases are not uploaded. The Actions **Run workflow** button only validates an already published release and never uploads.

A successful upload logs the file ID, but CurseForge may still be processing the file. If an attempted upload fails after reserving the tag, check the CurseForge project for the exact file before doing anything else. Never blindly retry or remove the reservation: the server may have received the ZIP. Existing releases are not backfilled automatically.
