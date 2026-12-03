# REL-01 — Windows testing pre-release

Status: BUILD PASS — WINDOWS ACCEPTANCE PENDING (stable release blocked)
Stage: RELEASE / OPERATOR ACCEPTANCE
Owner: OpenHands JR DEV
Branch: release/v1-pre.1
Next: Human Windows acceptance

Delivery evidence: `docs/RELEASE-v1-pre.1.md` and `handoff.md`.

## Objective
Publish an explicitly experimental GitHub pre-release v1-pre.1 of MCS Modbus Toolkit for clean Windows x64 testing, with installed and portable editions. No stable release or merge.

## Execution
1. Inspect PROJECT_IDENTITY.md, both desktop application roots, lockfiles, packaging scripts and backend contracts. Resolve current checkout and record SHA.
2. Establish reproducible matching Windows amd64 backend payload provenance. Backend source/binaries are not included here. Locate authoritative compatible source revisions and build from pinned revisions in temporary build locations, or use verifiable matching published artifacts. The prior implementation used binaries from the former integration repository; treat any donor checkout solely as a build-time source, not a runtime dependency. Verify native MMA2 persistence and the validate-stdin CLI expected by Electron, supervisor/ack protocol, Simulator and Replicator compatibility. Do not use an arbitrary old binary or silently skip missing components. Do not alter external repositories.
3. Supply the installed payload required by desktop/installed/bin/README.md and installer scripts, including mma2.exe, mma2-supervisor.exe, modbus-simulator-runtime.exe, modbus-replicator-runtime.exe, NSSM and settings-access helper as applicable; verify NSSM provenance and redistribution notices. Portable payload must contain only the three expected backend executables and require no services. Verify amd64 PE headers and payload hashes.
4. Keep both editions' npm versions and lockfiles coherent; use valid SemVer for package versioning (1.0.0-pre.1 if advancing metadata). Run npm ci, JS syntax checks, existing node tests, and actual backend build/tests. Run real isolated backend smoke tests where supported. Fix only bounded build/packaging/compatibility defects within this branch; stop on major semantic or runtime-contract changes requiring a new task. Do not add OPC, mobile or unrelated features.
5. Build actual Windows x64 NSIS installer and single portable EXE with existing scripts; on Linux use supported cross-build tooling if available, explicitly build Windows settings-access helper with GOOS=windows GOARCH=amd64 and use appropriate packaging command. Never package Linux binaries as .exe. Inspect unpacked resources and both final artifacts, validate architecture and required payloads. Do not start/stop installed services or use production config. Do not claim GUI/Windows runtime acceptance based on cross-builds.
6. Record exact source revisions, toolchain, commands, test results, SHA256 sums, artifact sizes, limitations and clean-machine test instructions in docs/RELEASE-v1-pre.1.md. Note portable abrupt Windows shutdown/flush risk, fixed-pipe coexistence limits and any unsigned artifacts; do not claim persistence durability or simultaneous installed/portable operation. Separate build PASS from Windows acceptance PENDING.
7. Commit and non-force push branch. Verify remote delivery. If both packages and required build/compatibility gates pass, create GitHub release tag v1-pre.1 targeting exact delivered branch commit, marked pre-release and not latest; attach both EXEs and SHA256SUMS.txt. Check uploaded asset names/sizes and release URL. If tag exists, do not overwrite; report conflict. If publishing tools/credentials or payloads unavailable, report BLOCKED with evidence; do not publish empty or misleading release. Do not merge main.
8. Update handoff with exact results and human Windows acceptance instructions; keep stable release blocked pending operator verification. Stop.

## Human acceptance
Fresh Windows without Go, Node, Git or Docker; test installed and portable separately, launch, configure and Save & Apply, FC3 write/read, replication, MMA2 restart and persistence with State Sealing/RBE disabled, shutdown/relaunch, installer uninstall and portable data retention. Disable random writers for persistence test; use disposable memory. Never claim this gate on behalf of operator.
