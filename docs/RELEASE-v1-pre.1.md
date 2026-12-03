# Release record — v1-pre.1 (experimental Windows testing pre-release)

Status: BUILD PASS — Windows acceptance PENDING. Not a stable release.

This document records the actual build of the `v1-pre.1` Windows testing
pre-release. It separates cross-build evidence from Windows runtime acceptance,
which remains a human operator gate.

## Checkout

| Item | Value |
| --- | --- |
| Branch | `release/v1-pre.1` |
| Base commit | `b419e466fb06f6e105486f4164b158752f2c3600` |
| Base commit subject | `workflow: activate OpenHands Windows prerelease task` |

The release commit is the commit that delivers this document and the packaging
metadata changes described below. The tag `v1-pre.1` targets that exact commit.

## Component provenance

Backend binaries are not included in this repository. They were built at release
time from the pinned MCS.OSJS integration revision, which is the authoritative
source for the backend contracts used by the migrated desktop application.

| Component | Source | Revision |
| --- | --- | --- |
| MMA2, MMA2 supervisor, Simulator, Replicator, composer, raw ingest | `tamzrod/MCS.OSJS` | `db9e51a71fecb04919f59b6242b6e5cd93f1af98` (main) |
| Embedded MMA2 donor baseline | `tamzrod/MMA2` | `a38687574645ada94c7a7f844152932afb09f147` |
| MMA2 `--validate-stdin` compatibility hotfix | `tamzrod/MCS.OSJS` | `8c1a805a868dfaec41c5d2d11ab0bc7ec4a53ba0` |
| NSSM | `https://nssm.cc/ci/nssm-2.24-101-g897c7ad.zip` | SHA256 `99f5045fffbffb745d67fe3a065a953c4a3d9c253b868892d9b685b0ee7d07b8` |

The MCS.OSJS checkout was used only as a build-time source. It is not a runtime
dependency of either edition.

NSSM is public domain. MMA2, Simulator, Replicator, composer, raw ingest and the
desktop application are Apache-2.0. Electron and Chromium notices are included
inside the packaged application by electron-builder.

## Toolchain

| Tool | Version / provenance |
| --- | --- |
| Linux build host | Debian GNU/Linux 13 (trixie), Linux 6.8.0-1055-gke x86_64 |
| Go | `go1.27.4 linux/amd64` (tarball SHA256 `7226736c2339719cda28fbf3a54d71aa63bcefe376e98cef00034268dab24840`) |
| Node.js | `v24.22.3` |
| npm | `12.2.2` |
| Electron | `32.3.3` |
| electron-builder | `25.1.8` |
| Wine | `wine-10.0 (Debian 10.0~repack-6)`, used only for Windows resource editing |

## Payload builds

Windows binaries were cross-built with `GOOS=windows GOARCH=amd64 CGO_ENABLED=0`:

```text
cd MMA2
go build -trimpath -o <out>/mma2.exe ./cmd/mma2
go build -trimpath -o <out>/mma2-supervisor.exe ./cmd/mma2-supervisor
cd ../simulator
go build -trimpath -o <out>/modbus-simulator-runtime.exe ./cmd/modbus-simulator-runtime
cd ../replicator
go build -trimpath -o <out>/modbus-replicator-runtime.exe ./cmd/modbus-replicator-runtime
```

The settings helper was built from this repository:

```text
cd desktop/installed/build/settings-access
GOOS=windows GOARCH=amd64 go build -trimpath -o <out>/mcs-settings-access.exe .
```

NSSM `win64/nssm.exe` was extracted from the checksum-verified archive above.

### Payload hashes

| File | Size (bytes) | SHA256 |
| --- | --- | --- |
| `mma2.exe` | 11094528 | `d855c6abc201715b4833423ce37ce6025d0f5dfeb92c31ff3f852a2a34a0cd7b` |
| `mma2-supervisor.exe` | 4213760 | `6dbe66868bccb388f8813dfa48f0820a5c584ddff1a7e0bf8860e2796a62b03a` |
| `modbus-simulator-runtime.exe` | 8534528 | `4037e27b6c1a60822a85335877d940f91e9528fa652e2748b8fd682325c26744` |
| `modbus-replicator-runtime.exe` | 8307712 | `e33e0c80a30f965030798cab113802c00674c7da516d9669c55741e385826b0e` |
| `nssm.exe` | 368640 | `eee9c44c29c2be011f1f1e43bb8c3fca888cb81053022ec5a0060035de16d848` |
| `mcs-settings-access.exe` (packaged) | 3190784 | `632bb16c56d5dda14885131a62657bd19466e4cc0a996682651553458d827ae3` |

All payload executables were verified as `PE32+` (`magic 0x020b`) AMD64
(`machine 0x8664`). Hashes were recomputed from the binaries extracted out of
the final artifacts and matched the table above.

The installed edition packages `mma2.exe`, `mma2-supervisor.exe`,
`modbus-simulator-runtime.exe`, `modbus-replicator-runtime.exe`, `nssm.exe` and
`mcs-settings-access.exe`. The portable edition packages only `mma2.exe`,
`modbus-simulator-runtime.exe` and `modbus-replicator-runtime.exe`.

## Verification results

| Check | Result | Evidence |
| --- | --- | --- |
| Checkout SHA recorded | PASS | `git rev-parse HEAD` → `b419e466...` |
| Backend source pinned and built | PASS | MCS.OSJS `db9e51a...`; four Go binaries built for Windows |
| Settings helper built for Windows | PASS | `GOOS=windows GOARCH=amd64 go build` → exit 0 |
| NSSM provenance verified | PASS | Archive SHA256 matched pinned value; `win64/nssm.exe` extracted |
| Payload PE architecture | PASS | All payload files `PE32+`/AMD64 |
| MMA2 tests | PASS | `go test -mod=readonly -count=1 ./...` → exit 0 |
| Simulator tests | PASS | `go test -mod=readonly -count=1 ./...` → exit 0 |
| Replicator tests | PASS | `go test -mod=readonly -count=1 ./...` → exit 0 |
| Composer / raw-ingest tests | PASS | both `go test` runs → exit 0 |
| MMA2 `--validate-stdin` contract | PASS | Toolkit-composed YAML piped to Linux MMA2 build → exit 0 |
| MMA2 persistence harness | PASS | `python3 test/persistence_manual/test.py` → PASS (primary restore, backup recovery) |
| Replicator runtime IPC smoke | PASS | Linux build, empty config, `load` over length-prefixed JSON → `mma2_advanced=true`; SIGTERM exit 0 |
| Simulator runtime startup smoke | PASS | Linux build, empty config, runtime socket ready; SIGTERM exit 0 |
| Installed `npm ci` | PASS | `npm ci` → exit 0 |
| Portable `npm ci` | PASS | `npm ci` → exit 0 |
| JavaScript syntax checks | PASS | `node --check` on all non-`node_modules` JS files |
| Installed node tests | PASS | 44 tests, 44 pass, 0 fail |
| Portable node tests | PASS | 51 tests, 51 pass, 0 fail |
| Version / lockfile coherence | PASS | both editions `1.0.0-pre.1`; `npm ci --dry-run` → exit 0 |
| Installed NSIS cross-build | PASS | `npm run dist:win -- --publish never` → exit 0 |
| Portable EXE cross-build | PASS | `npm run dist:win -- --publish never` → exit 0 |
| Installer payload inspection | PASS | `app-64.7z` contains x64 app plus all six required binaries |
| Portable payload inspection | PASS | `app-64.7z` contains x64 app plus exactly the three backend binaries |
| Windows GUI / runtime acceptance | PENDING | Human operator gate; not executed here |

Build logs are not committed. Commands above are the exact commands executed.

## Artifacts

| Artifact | Size (bytes) | SHA256 |
| --- | --- | --- |
| `MCS-Modbus-Toolkit-1.0.0-pre.1-Setup.exe` | 99994064 | `874dfdfb0496de86dd2ed7e45cef86e98ae32117394060aadd9d6ada68bb0042` |
| `MCS-Modbus-Toolkit-1.0.0-pre.1-Portable.exe` | 83893922 | `07a3a467fbf95927bcb8175d9679775b013248e434e69278ed5dd9d19b144a90` |

`SHA256SUMS.txt` is attached to the pre-release alongside both executables.

Both outer artifacts are 32-bit NSIS launcher stubs (`PE32`, `machine 0x014c`).
This is normal for NSIS and the portable self-extractor. The application
executables and backend payloads inside them are x64 (`PE32+`, `machine 0x8664`).

## Known limitations

- These are cross-builds from Linux. No Windows GUI launch, service control,
  Modbus exchange, installer uninstall or clean-machine behaviour was executed
  here. Windows acceptance remains PENDING.
- The artifacts are unsigned. No code-signing certificate was available.
  Windows SmartScreen may warn on first launch.
- The portable edition uses terminate-based shutdown, not a cooperative backend
  shutdown protocol. An abrupt Windows shutdown or forced close may lose state
  that MMA2 has not flushed. No persistence durability claim is made.
- The backends use fixed pipe names. Installed and portable editions, or two
  portable copies, cannot run concurrently. Simultaneous operation is not
  supported.
- The portable edition keeps configuration under `data/` next to the EXE and
  requires a writable folder.
- `npm audit` reported 21 advisories in the build toolchain (5 moderate, 14 high,
  2 critical). No dependency upgrades were made in this release packet.
- No OPC, mobile or other unrelated features were added.

## Clean Windows test instructions

Use a fresh Windows machine without Go, Node.js, Git or Docker. Use disposable
memory and a non-production network.

1. Download both executables and `SHA256SUMS.txt`. Verify with
   `Get-FileHash <file> -Algorithm SHA256` against the file.
2. Installed edition: run `MCS-Modbus-Toolkit-1.0.0-pre.1-Setup.exe`, complete
   the service configuration page, then launch from the Start menu.
3. Portable edition: copy `MCS-Modbus-Toolkit-1.0.0-pre.1-Portable.exe` to a
   writable folder and run it. Do not run it while the installed edition is
   running.
4. For each edition separately: configure a disposable memory, Save & Apply,
   write and read an FC3 holding register, and run replication.
5. Persistence check: disable State Sealing and RBE TCP, enable persistence,
   write a distinctive value, wait for flush, restart only MMA2, then read the
   value. Disable random writers first.
6. Restart the application, confirm configuration is retained, then uninstall
   the installed edition. Confirm the portable edition leaves its `data/`
   folder in place after closing.
7. Record application build/commit, ports, unit IDs, registers, values and
   PASS/FAIL for each case.

Do not mark this release stable. Stable release remains blocked until the human
operator records Windows acceptance.
