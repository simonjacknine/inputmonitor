# Releasing Input Monitor

1. Merge the changes for the new version into `main`, including the version in `InputMonitor/InputMonitor.toc`.
2. Save an unpublished GitHub release draft for a new tag such as `v1.1.2`, with the player-facing notes. Do not publish it yet.
3. Push that tag to GitHub at the same commit, after saving the draft. The tag must contain `.github/workflows/release-assets.yml`.
4. Wait for **Build GitHub release assets** and check the draft has both `InputMonitor-<version>.zip` and `SHA256SUMS.txt`. Then publish the draft manually.

The workflow accepts `vX.Y.Z` and `vX.Y.Z-hotfix`, and the numeric part must match the TOC. On a failed run, inspect the draft and assets before retrying; the workflow never replaces uploaded assets. Publishing to CurseForge remains a separate manual step. GitHub's built-in source archives are not the addon ZIP.
