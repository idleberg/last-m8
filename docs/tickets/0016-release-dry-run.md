# 0016: Release dry run

**What to build:** The release workflow can be started by hand to build both architectures without publishing anything. A version tag publishes both zips and their checksums from one job, so a failed build can't leave half a release behind. This follows Rinse M8's and Band M8's release workflow. The workflow has never run, so the dry run also shows whether it works at all. Builds stay ad-hoc signed until 0017.

The repository is private, and GitHub offers build provenance for private repositories only on Enterprise Cloud. The attestation is therefore skipped while the repository is private and starts once it's public.

**Blocked by:** None (can start immediately)

**Status:** ready-for-agent

- [x] A manual run builds the arm64 and x86_64 apps, keeps both zips as workflow artifacts and creates no release
- [x] The app in each zip contains only the architecture in the zip's name
- [ ] A version tag creates one release with both zips, `SHA256SUMS` and generated notes, and only after both builds succeed
- [x] The zips keep their names: `Last-M8-v<version>-<arch>.zip`
- [x] Build provenance is attested when the repository is public and skipped when it's private
- [x] Only the job that creates the release can write to the repository's contents
