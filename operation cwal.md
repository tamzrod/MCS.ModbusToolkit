# OPERATION CWAL

## Active task: WIN-REL-001 — Release Windows installer

Assigned identity: OpenHands (authorized to implement release workflow, commit to release/windows, run CI and publish the release).
Repository: tamzrod/MCS.ModbusToolkit
Branch: release/windows
Scope: desktop/installed/ only, plus release automation.

## Objective
Publish a working Windows NSIS installer to this repository's GitHub Releases. Use GitHub Actions windows-latest if running on Linux. This is one task, not a queue.

## Execute
1. Confirm repository and branch. Inspect desktop/installed README, package.json, lockfile, installer configuration and runtime acquisition/build instructions. Reuse existing release automation if present. Do not require an MCS.OSJS checkout. The old build-and-push.ps1 is not present at desktop/installed/build-and-push.ps1; do not assume it exists.
2. Check existing tags/releases and select the configured version (currently 0.1.0) if unused; never overwrite a release or silently bump a conflicting version. Report a conflict and stop.
3. Prepare a minimal Windows GitHub Actions workflow if needed. Use npm ci and the existing npm run dist:win command from desktop/installed. Ensure Go and Node versions match project requirements. Acquire/build all required Windows runtime binaries (MMA2, supervisor if required, simulator, replicator, NSSM and settings-access helper) using documented, pinned or verifiable upstream sources. Check installer resource references; do not package missing or dummy binaries. Do not invent dependency versions.
4. Run existing relevant tests and build on the Windows runner. Verify the installer exists, is nonempty and contains required runtime resources. Perform a basic install/launch/uninstall smoke test on an isolated Windows runner or test machine; do not alter production services. If smoke testing cannot be performed, stop before publishing and report the blocker.
5. After successful verification, publish the installer and SHA256 checksum to GitHub Releases with accurate release notes, tagging the exact tested commit. Use least-privilege CI permissions (contents: write only for publishing). Do not claim code signing unless verified. Never overwrite existing tags/assets/releases.
6. Report release URL, version, tested commit, CI run URL, installer filename, checksum and test result. Stop.

## Boundaries
No UI redesign, feature work, portable/mobile changes, unrelated refactoring, main merge or MCS.OSJS changes. Minimal release/build fixes are authorized on release/windows only. Do not bypass failing tests or publish incomplete packages. If credentials, runtime sources or runner access are missing, report BLOCKED with the exact missing prerequisite. Do not wait indefinitely or fabricate evidence.

Invocation: operation cwal
