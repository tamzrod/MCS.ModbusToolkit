# Handoff — MCS Modbus Toolkit

**CURRENT: REL-01 — Windows testing pre-release**
**Status: BUILD PASS — human Windows acceptance PENDING. Stable release blocked.**
**Owner: OpenHands JR DEV**
**Branch: release/v1-pre.1**
**Directive: OPERATION CWAL**

Read operation cwal.md and execute workflow/active_work/rel-01-windows-prerelease.md. The operator has authorized this branch's build, test, non-force push and conditional publication of the GitHub pre-release with both Windows x64 executables. No merge or main changes. Stop at the human Windows acceptance gate. Record blockers honestly; no stable release.

## REL-01 delivery record

- Base checkout: `b419e466fb06f6e105486f4164b158752f2c3600` on `release/v1-pre.1`.
- Backend payload built from MCS.OSJS `db9e51a71fecb04919f59b6242b6e5cd93f1af98`
  (embedded MMA2 donor `a38687574645ada94c7a7f844152932afb09f147` plus
  `--validate-stdin` hotfix `8c1a805a868dfaec41c5d2d11ab0bc7ec4a53ba0`).
- NSSM `2.24-101-g897c7ad` verified against pinned SHA256.
- Both editions versioned `1.0.0-pre.1`; lockfiles coherent.
- PASS: backend Go tests, MMA2 persistence harness, Linux backend smoke,
  toolkit-composed `mma2 --validate-stdin`, JS syntax checks, installed 44/44
  node tests, portable 51/51 node tests, both Windows cross-builds and payload
  inspection.
- Artifacts: `MCS-Modbus-Toolkit-1.0.0-pre.1-Setup.exe` and
  `MCS-Modbus-Toolkit-1.0.0-pre.1-Portable.exe`, published as an experimental
  pre-release with `SHA256SUMS.txt`.
- Full evidence, hashes, limitations and test instructions:
  `docs/RELEASE-v1-pre.1.md`.

### Next action — human Windows acceptance

On a fresh Windows machine without Go, Node.js, Git or Docker, test the installed
and portable editions separately. Launch, configure, Save & Apply, FC3 write and
read, replication, MMA2 restart with persistence (State Sealing and RBE disabled),
shutdown and relaunch, installer uninstall, and portable data retention. Disable
random writers and use disposable memory. Do not claim acceptance on the
operator's behalf. Stable release remains blocked until the operator records
the result.

---

## Historical handoff (not active routing)

# Handoff

## Current state

Repository reorganized as a multi-target MCS Modbus Toolkit product family.

The migrated Electron implementation now lives entirely under `desktop/`.

Reserved target directories:

- `mobile/` — future mobile-specific implementation
- `shared/` — future shared contracts/formats only
- `docs/` — product-level documentation

No local runtime verification has been claimed yet. Perform the desktop verification on the Windows development machine.

## OpenCode test instruction

Work only in this repository. The current implementation under test is `desktop/`.

### Goal

Verify that the migrated Electron desktop application is independently usable from `desktop/`. Do not redesign, refactor, add features, or silently repair failures.

### Checks

1. From repository root, inspect for runtime/source dependencies that point back to `MCS.OSJS`, `OSJS/`, the former root layout, or another parent repository.
2. Change directory to:
   ```powershell
   cd desktop
   ```
3. Confirm `desktop/package.json` treats `desktop/` as the Electron application root.
4. Run JavaScript syntax checks on production JavaScript files.
5. Install dependencies strictly from the lockfile:
   ```powershell
   npm ci
   ```
6. Run the existing test suite:
   ```powershell
   node --test test/*.test.js
   ```
7. Verify Electron can resolve and launch:
   ```powershell
   npm start
   ```
   Do not modify production runtime data or host services.
8. Verify build configuration references only files available to this standalone repository/deployment.
9. Inspect Windows packaging prerequisites without installing, starting, stopping, or removing Windows services.
10. Report whether runtime executables expected under `desktop/bin/` are present or absent and distinguish local-development blockers from packaged-runtime blockers.

### Required report

For every check return PASS / FAIL / BLOCKED, exact command or inspection, exit code where applicable, missing files, stale old-layout or MCS.OSJS references, external path dependencies, and required corrective changes.

### Restrictions

- No feature work.
- No UI redesign.
- No service installation or service control.
- No production data modification.
- No changes outside this repository.
- Do not silently repair failures.
- Stop after reporting verification results.
