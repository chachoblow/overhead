# Overhead — Progress

Append-only. Newest entry at the bottom. 3–5 lines per session.

## 2026-10-04
- Set up the Pi coding agent for this project: web search, permission gate.
- Scaffolded AGENTS.md, docs/, and Pi prompt templates.

## 2026-10-04 (later)
- Filled in AGENTS.md (crates, verified commands); M0 complete.
- Resolved all DESIGN.md open questions; wrote decisions 0001–0004
  (on-device SGP4, Wi-Fi data + SNTP, curated catalogue, hardcoded location).
- Corrected HANDOFF.md to match actual code state (stub crates, static sim).
- Added .gitignore; untracked ~2100 build artifacts; pushed as 414e80d.

## 2026-10-04 (implementation roadmap)
- Agreed an engine-first M1–M6 roadmap; M1 is current with small research/test/implementation tasks.
- Recorded decision 0005: verified headless calculations before UI, explicit tuning inputs, separate presentation policies.
- Kept compute benchmarks and minimal display testing early; full firmware integration remains M6.
- Updated DESIGN, PLAN, HANDOFF, and planning context; no code changes or build/test runs.

## 2026-10-04 (handoff housekeeping)
- Reconciled HANDOFF with commits 7be5c0d and a39aa98: M1 research, OMM ingestion/validation, and timestamped propagation are implemented.
- Recorded the next task: Earth-fixed/geodetic transforms with reference and boundary tests, followed by observer geometry and the headless runner.
- Reviewed PLAN; its first three M1 checkboxes were already correct. No new decisions or code changes.
- Documentation-only session; builds, tests, and simulator were not rerun.

## 2026-10-04 (M1 Earth-relative coordinates)
- Implemented no_std TEME→ECEF position rotation and WGS-84 geodetic inverse/forward conversions with explicit errors and bounded iteration.
- Added independent ERFA/pymap3d fixtures, a pinned offline generator, and 12 tests including 594 round trips and geometric/time boundaries.
- Recorded decision 0007's frame/boundary clarifications; checked off M1 transforms. Observer-relative range/azimuth/elevation is next.
- Workspace check/tests (27 tests), no-default-feature core check, all-feature tests, strict Clippy, formatting, and fixture reproducibility pass; no simulator/hardware run.

## 2026-10-04 (historical notes relocation)
- Moved the three historical QRSPI notes from `.pi/qrspi/` into `docs/notes/` and removed the empty workflow directories.
- Added historical labels and links to current plans/decisions; removed the obsolete instruction to create workflow unit files.
- Updated HANDOFF; milestone status and accepted decisions are unchanged. Documentation links and diff whitespace checked; no code changes or build/test runs.

## 2026-10-04 (M1 observer geometry)
- Implemented no_std ECEF→observer range/azimuth/elevation, with explicit vertical, coincident-position, pole, and invalid-input behavior (decision 0008).
- Added 27 independent pymap3d geometry references, 12 Skyfield ISS pipeline references, a pinned offline generator, and 11 new tests.
- Workspace check/tests (38 tests), no-default-feature core check, all-feature tests, strict Clippy, formatting, and byte-for-byte fixture regeneration pass.
- Checked off M1 observer measurements; the reproducible headless runner is next. No simulator launch, hardware flashing, or toolchain changes.

## 2026-10-05 (M1 headless runner)
- Added host-only `overhead-track` for explicit single-object OMM, UTC, and WGS-84 observer inputs; reports the full pipeline with units and clear errors.
- Added seven tests, including real-executable comparisons against all 12 existing Skyfield cases; documented reproducible T0/T1/T2 commands.
- Workspace check/tests (45 tests), no-default-feature core check, all-feature tests, strict Clippy, and formatting pass; no new external crates or core changes.
- M1 complete; refine M2 catalogue work next and confirm hardware for early benchmarks. No simulator launch, flashing, or toolchain changes.

## 2026-10-05 (codebase walkthrough and pre-M2 hardening plan)
- Walked through ingestion, propagation, coordinate/observer geometry, CLI, tests, and the static simulator; no implementation changes.
- Agreed to address time-validation consistency, timestamp-bound conversion, and modest frame-type protection before M2; exact API choices remain open.
- Workspace check, 45 tests, standalone default core check, and the T0 CLI example passed during the walkthrough; no numerical CLI bug was demonstrated.
- Updated PLAN/HANDOFF; verified an ISS fixture change was formatting-only and restored its original bytes at the user's request. No simulator or hardware run.

## 2026-10-06 (pre-M2 core API hardening)
- Centralized UTC validation (1957–2100, no explicit leap seconds); a new boundary test reproduced unsupported requested-time acceptance before the fix.
- Added read-only timestamp-bound TEME state and distinct TEME/ECEF position types; migrated CLI/reference pipelines and recorded decision 0009.
- Workspace/default and all-feature tests pass: 50 tests plus 3 compile-fail doctests; standalone no_std core check, strict Clippy, formatting, and diff checks pass.
- Pre-M2 complete; catalogue configuration and merge/conflict policy are next. No dependencies, fixtures, physical models, simulator launch, flashing, or toolchain changes.

## 2026-10-06 (M1 review and validation fixes)
- Reviewed M1 against the product direction; added failing regressions for successful NaN propagation and silently ignored contradictory OMM metadata.
- Added finite-output errors and reusable checked OMM deserialization; migrated the CLI and recorded decision 0010. Serde is now an optional direct dependency, with no new library/version.
- Workspace/default and all-feature tests pass: 58 tests plus 3 compile-fail doctests; standalone core checks with/without OMM, strict Clippy, formatting, and diff checks pass.
- M2 remains next; catalogue policy and target measurements are still open. No fixture/model changes, simulator launch, hardware flashing, or toolchain changes.

## 2026-10-06 (documentation cleanup)
- Shortened handoff, roadmap, design, decision records, and usage/reference docs; corrected the stale crate map in AGENTS.md.
- Removed redundant historical notes; retained decision rationale, numerical contracts, fixture provenance, and this session history.
- Added documentation ownership guidance and a short-handoff target to limit repetition. Milestone scope and technical choices are unchanged.
- Local Markdown links and diff whitespace checked; documentation only, no code/fixture changes or build/test rerun.

## 2026-10-07 (M2 local catalogue)
- Settled catalogue merge, conflict, invalid-record, provenance, and nonempty acceptance policies in decision 0011.
- Added opt-in no_std + alloc catalogue assembly, an offline manifest-driven tool/example, and 20 policy/CLI tests; M2 catalogue slice complete.
- Workspace check/tests (78 + 3 compile-fail doctests), all-feature tests, core feature checks, strict Clippy, fmt, and the offline example passed; no new crate/version or fixture changes.
- Next: refine physical pass prediction and measure operating budgets. No simulator launch, firmware/hardware run, flashing, or toolchain changes.

## 2026-10-08 (M2 pass semantics)
- Accepted decision 0012: physical passes, configurable 10°/24-hour/5-second defaults, in-progress/window-limited results, and explicit incomplete searches; peak prediction deferred.
- Clarified above-horizon radar eligibility independently of the pass threshold and zoom; updated DESIGN and checked off product semantics in PLAN.
- Prepared HANDOFF for a new context focused on search strategy, API, and tests, including short-pass detection and boundary cases; implementation and cost measurements remain open.
- Documentation links and diff whitespace checked; no code changes, builds/tests, simulator/hardware runs, flashing, or toolchain changes.

## 2026-10-08 (M2 detection limits)
- Accepted decision 0013: explicit numerical detection limits may miss brief threshold excursions/gaps; retain detected short passes rather than imposing a duration filter.
- Kept radar eligibility and fast-transit presentation independent of prediction; linked the clarification from 0012 and PLAN and refreshed HANDOFF.
- Search algorithm, API, tests, detection resolution, and work budgets remain open; the discussed 10-second limit is not an accepted default.
- Documentation links and diff whitespace checked; no code changes, build/test runs, simulator/hardware runs, flashing, dependencies, or toolchain changes.

## 2026-10-08 (M2 pass-search baseline)
- Accepted fixed-step sampling plus crossing bisection, with no detection default.
- Settled threshold/window boundary behavior and work-exhaustion/partial-result policy in 0014; linked from 0012/0013 and updated PLAN/HANDOFF.
- Kept prediction independent of radar zoom; API, validation, tests, and numeric budgets remain open.
- Documentation links and diff whitespace checked; no implementation, build/test runs, dependencies, or hardware changes.

## 2026-10-08 (M2 synthetic pass-search kernel)
- Accepted API decision 0015; added allocation-free callback search, checked configuration, streamed pass records, and explicit local/shared evaluation budgets.
- Added 30 synthetic tests plus API doctests, including equality boundaries, detection misses, nanosecond refinement, and interruption at every evaluation point.
- Workspace check/default and all-feature tests pass (108 tests + 5 doctests); core feature checks, strict Clippy, fmt, and rustdoc checks pass.
- Next: orbital integration, catalogue reporting, representative interval evaluation, and measured budgets. No dependencies, fixture changes, toolchain changes, or hardware operations.

## 2026-10-08 (M2 orbital pass integration)
- Added allocation-free `search_satellite` in core/src/passes.rs, composing bound propagation/rotation/observer geometry while preserving typed failures, budgets, and partial records.
- Added 10 integration tests: existing Skyfield elevations, ISS/deep-space brackets against same-model fine scans, negative times, boundaries, failures, and budget interruptions; no independent pass-time oracle or detection default is claimed.
- Workspace check/default and all-feature tests pass (118 tests + 6 doctests); standalone core feature checks, strict Clippy, fmt, and rustdoc checks pass.
- Next: catalogue aggregation/reporting, then representative detection intervals and measured budgets. No dependency, fixture, toolchain, simulator, or hardware changes.

## 2026-10-08 (M2 catalogue pass reporting)
- Added alloc-enabled core catalogue aggregation and decision 0016 for uncertain earliest-arrival ordering, preserving every satellite's partial/unsearched report and retained brackets.
- Added `overhead-passes` with explicit observer/time/detection/allowance inputs and incomplete-result exit code 2; reused the extracted local catalogue loader and documented usage in tools/README.md.
- Added 17 tests; workspace check/default and all-feature tests pass (135 tests + 6 doctests), as do standalone core feature checks, strict Clippy, fmt, and rustdoc checks.
- Next: representative detection intervals and measured operating budgets. No dependency, fixture, toolchain, simulator, or hardware changes.

## 2026-10-09 (M2 detection-interval evaluation)
- Added offline `overhead-evaluate-intervals`: 15 historical/constructed orbital cases, 630 interval/phase/tolerance searches, same-model reference-grid comparisons, and evaluation counts; results in docs/evaluations/detection-intervals.md.
- Added pinned Vallado HEO/GNSS/GEO input records and six tests. Ordinary sampled cases agree; constructed ~4s excursions/gaps expose misses that tighter crossing tolerance cannot recover. No independent timing-accuracy or completeness claim.
- Workspace check/default/all-feature tests pass (141 tests + 6 doctests); core feature checks, strict Clippy, fmt, rustdoc, and repeatable release output verified.
- Next: measured operating budgets. No production detection default, numeric allowance, dependency/toolchain changes, simulator launch, or hardware operations; existing ISS fixture unchanged.

## 2026-10-09 (M2 host cost baseline)
- Added `overhead-benchmark`: 62 propagation/geometry/prediction and mixed scaling workloads, calibrated wall-time samples, explicit work accounting, and four tests; shared historical input loading without changing fixtures.
- Recorded two release runs and host/build context in docs/evaluations/host-costs.md: M1 Pro 24h/60s searches ~0.7–0.9ms per fixture, ~48.6ms for 64 repeated mixed slots; not device or catalogue-capacity evidence.
- Workspace check/default/all-feature tests pass (145 tests + 6 doctests); core feature checks, strict Clippy, fmt, rustdoc, and diff checks pass. Work counts agree across runs; timings vary.
- Next: confirm hardware, measure S3 costs and real catalogue memory/aggregation, then choose operating policy. No defaults, dependencies, toolchains, simulator, or hardware changed.

## 2026-10-09 (M2 first S3 cost baseline)
- With user approval, installed ESP tooling and flashed an isolated no_std benchmark on the S3-DevKitC-1/WROOM-1: revision v0.2, 8 MB flash, PSRAM unconfirmed/unused. UART works directly; dock path did not enumerate. Display untouched.
- Added firmware/ with generated original fixture inputs, bounded serial capture, and five offline tests; target dependencies/lock/toolchain isolated from the unchanged host workspace. Usage in firmware/README.md.
- Recorded 14 workloads × 5 samples in docs/evaluations/s3-costs.md: 24h/60s searches ~1.18–2.14s per fixture, four-slot prediction ~6.54s, full tracking ~4.77ms per four-slot tick. All work counts match host; no capacity/accuracy/worst-case claim.
- Workspace check/default/all-feature tests, core feature checks, host Clippy/fmt, new tests, and target check/build/flash/capture pass; embedded linker retains an RWX warning. Next: broaden ages/orbits, measure catalogue/peak memory, then choose scheduling and operating limits; no production defaults selected.

## 2026-10-09 (M2 expanded S3 harness and 16-slot capture)
- Added separately runnable age/search/16–64-slot suites in firmware/, host expected-work manifests, and strict V2 capture validation; all 122 workloads complete/repeat on the host. Core, fixtures, dependencies, and toolchain unchanged.
- With explicit approval, flashed/captured only scaling-16: three samples each, all host counts match. Tracking averages 19.19ms per tick; 24h prediction median 27.34s. Evidence/build hashes in docs/evaluations/s3-scaling-16.md; not catalogue capacity or a controlled same-build comparison with the old baseline.
- Workspace check/tests (145 + 6 doctests), six firmware host tests, seven Python tests, strict firmware-host Clippy, fmt/diff checks, host manifest round trips, target builds, and approved flash/capture pass; existing RWX linker warning remains.
- Next: remaining target suites/V2 baseline, broader orbit samples, numeric checks, and distinct-catalogue/peak-memory measurements before operating policy. All seven age grids remain in flash; no peak-memory measurement or production default chosen.

## 2026-10-10 UTC (M2 remaining S3 target sweeps)
- With explicit approval, flashed/captured ten V2 suites: baseline, 64-slot scaling, and all prepared age/search sweeps. All 120 workloads × three samples match host counts; all 122 prepared workloads now have target evidence including the earlier 16-slot run.
- Recorded raw captures, expected manifests, timing CSV, and artifact hashes in docs/evaluations/s3-expanded.md: 64-slot tracking averages 76.69ms/tick, 24h prediction 109.37s; HEO search rises from 2.35s near epoch to ~21s at ±30 days despite equal evaluation counts.
- Workspace check/tests (145 + 6 doctests), six firmware host tests, seven Python tests, strict firmware-host Clippy, firmware fmt, ten release builds/flashes/captures, and offline revalidation pass. Clean staged snapshot checks and evidence validation pass without local measurement artifacts; CSV line endings normalized and its checksum updated. Known RWX linker warning remains; core, harness, fixtures, dependencies, and toolchain unchanged.
- M2 stays open: distinct-catalogue/aggregation/peak-memory measurements, broader orbit samples, and target numeric checks precede operating policy. Board left with search-gnss (three samples); no monitor running, display untouched, no production default selected.

## 2026-10-10 UTC (M2 distinct-catalogue host heap slice)
- Added overhead-catalogue-benchmark with requested-heap instrumentation and eight pinned historical inputs; measures checked initialization and retained complete/partial/unsearched aggregation at common UTC. Usage in tools/README.md, provenance in tools/fixtures/README.md.
- Two release runs agree on all work/allocation counts; eight-entry catalogue retains 5,927 bytes, 24h results add 2,560, initialization peaks at 14,279 requested bytes excluding prepared input. Evidence/hashes and exclusions in docs/evaluations/catalogue-costs.md; not target peak RAM or capacity.
- Workspace check/tests (150 + 6 doctests), targeted strict Clippy, fmt, source comparison, and release runs pass. Clean staged snapshot checks/tests and evidence/link validation also pass. No hardware access or core/dependency/toolchain/firmware changes; existing fixtures unchanged.
- Next: bounded target catalogue/allocator and stack-high-water experiment, broader populations/pass density, independent target numeric checks, then operating policy. M2 remains open; no production defaults selected.

## 2026-10-10 UTC (M2 target catalogue-memory preparation)
- Added feature-gated overhead-s3-catalogue-memory: flash OMM, bounded internal esp-alloc LLFF heap, phase/requested/occupied accounting, release checks, and CPU0 written-stack probe/smoke check. Scope in decision 0017; method/commands in firmware/CATALOGUE_MEMORY.md.
- Added same-model host manifest and strict memory-capture validation; default kernel workloads remain allocation-free. Optional target dependencies/firmware lockfile changed; core, host workspace, fixtures, and toolchain unchanged.
- Workspace check/tests (150 + 6 doctests), default/feature firmware tests (6/10), strict host/target Clippy, formatting, 11 Python tests, release host manifest parsing, both target builds, and probe disassembly review pass; existing RWX warning remains.
- No port opened/reset/flash and no target memory results. Next: approved first capture/repeat, broader samples and independent target numeric checks; no capacity/cadence/scheduling defaults selected.

## 2026-10-10 UTC (M2 first S3 catalogue-memory captures)
- With explicit approval, flashed the unchanged prepared catalogue-memory binary and captured two runs of eight cases × three samples. Raw logs, host manifest, summary and hashes live under docs/evaluations/s3-catalogue-memory*.
- All work/heap counters and stack marks agree: eight-entry initialization peaks at 16,024 occupied bytes; 24h catalogue/results retain 8,088, prediction ~14.53s. Observed written-stack depth is 5,824 bytes, not maximum reserved stack or whole-device peak RAM.
- Workspace check/tests (150 + 6 doctests), ten firmware host tests, 11 Python tests, release build/manifest, capture validation and evidence/source/input cross-checks pass. No code/dependency/toolchain changes during capture; board left with catalogue-memory (three samples), no monitor.
- Both boots emit a multiple-DROM mapping diagnostic despite complete runs; retain as unresolved alongside the existing linker warning. Broader populations/density/input-memory/stack evidence and independent target numeric checks precede operating policy; M2 remains open.

## 2026-10-10 UTC (clean-session verification and packaging)
- Verified the staged source in a clean directory without ignored artifacts: workspace check/tests (150 + 6 doctests), firmware tests (6/10), 11 Python tests, strict host/target Clippy, formatting, and both target builds pass.
- Regenerated release host manifest matches the saved one; source/evidence hashes, both captured matrices, summary medians/counters, and documentation links revalidate without local measurement artifacts. Handoff points to fresh-session commands.
- Extended Git's byte-preservation rule to the new UART logs so line-ending conversion cannot invalidate recorded hashes. No hardware access or measured-source changes; M2 scope and unresolved boot diagnostic unchanged.

## 2026-10-10 UTC (M2 offline DROM investigation and next-evidence proposal)
- Reproduced the multiple-DROM cause from the hash-verified saved ELF: a 32-byte NOBITS alignment gap is skipped by espflash. A disposable section-type counterfactual yields one DROM segment; no source fix or corrected target boot claimed. Evidence in docs/evaluations/s3-drom-diagnostic.md.
- Bootloader source and image addresses explain why the captured layout maps both DROM sections through page alignment, not general safety. Original captures/costs remain unchanged; RWX warning remains.
- Proposed at most 20 targeted memory/work cases plus independent numeric and stronger stack gates in docs/evaluations/m2-next-evidence.md; not an accepted contract or operating policy. Next: source remedy/image gate, then refine/freeze evidence scope.
- Workspace check, diff checks, saved ELF hash, regenerated image checksum/hash and both boot inventories validate; counterfactual preserves original address contents except descriptor ELF SHA. No hardware, application source, dependency or toolchain changes; no fresh target build/tests.

## 2026-10-10 UTC (DROM investigation clean-snapshot verification)
- Verified the staged source without ignored artifacts: workspace check/default/all-feature tests, firmware host tests (6/10), 11 Python tests, formatting, strict host/catalogue-target Clippy and both target release builds pass; existing RWX warning remains.
- Regenerated catalogue manifest matches; checked-in source/evidence hashes, both saved capture matrices and documentation links validate. No hardware access, source/dependency/toolchain changes, or claim of a corrected target boot.
- Restored fresh-session commands in HANDOFF and documented rebuilding for structural investigation when the historical ELF is unavailable. Historical binary hashes are not promised for new build paths; scratch files are not prerequisites.

## 2026-10-10 UTC (M2 source DROM remedy and offline image gate)
- Added pinned local firmware/rodata.x remedy and ELF/image byte-verification gate; decision 0018 and firmware/IMAGE_GATE.md document rationale, pre-flash checks and reproduction.
- Both firmware binaries, their 64 KiB stress builds and four alignment fixtures pass; a source-generated NOBITS negative control reproduces two DROM segments and is rejected. Report: docs/evaluations/s3-image-gate-report.json; historical artifacts/costs unchanged.
- Workspace check/tests, firmware host tests (6/10), default/feature strict host Clippy, formatting, 23 Python tests and four full target builds pass. Historical ELF/image also rejected as expected.
- No hardware/dependency/registry/toolchain changes. Corrected normal-build target boot/capture requires approval; separate RWX warning remains. Bounded evidence proposal still unaccepted; M2 limits/cadence/scheduling remain open.

## 2026-10-10 UTC (image-gate clean-snapshot verification)
- Exported staged source to a fresh directory without ignored artifacts; workspace check/default/all-feature tests, firmware host tests (6/10), default/feature strict host Clippy, formatting and 23 Python tests pass.
- Rebuilt both firmware binaries and both 64 KiB stress variants; all eight positive image cases and the source-generated NOBITS negative control pass without historical ELFs. Existing RWX warning remains.
- Fresh-session docs link both image regression and host checks. No hardware access, dependency/toolchain change, or corrected target boot claim; historical report remains unchanged.

## 2026-10-10 UTC (approved corrected catalogue-memory boot verification)
- Fresh normal three-sample build passes the exact ELF/image gate; explicit approval obtained before flash and two reset-separated captures. Both boots map one DROM segment without the historical diagnostic; all boot segment addresses/sizes match the gated image.
- Both eight-case matrices validate (48 samples); work/heap/stack records match the historical experiment, excluding timings. Raw logs and artifact report linked from docs/evaluations/s3-drom-diagnostic.md; original captures unchanged, new UART logs byte-preserved in Git.
- Workspace check, 23 Python tests, locked target build, regenerated host manifest, input-byte/hash and compiled stack-probe checks pass. No application source/dependency/toolchain changes; separate RWX warning remains.
- Board now holds the corrected catalogue-memory build; no monitor left running. M2 remains open: refine/freeze the bounded evidence proposal before broader measurements, supported limits or scheduling decisions.

## 2026-10-10 UTC (corrected-boot fresh-context verification)
- Exported staged source without ignored artifacts: workspace check/default/all-feature tests, firmware host tests (6/10), strict default/feature firmware host Clippy, formatting and 23 Python tests pass.
- Rebuilt both normal firmware binaries and both 64 KiB stress variants; all eight positive image cases and the NOBITS negative control pass. Existing RWX warning remains; no hardware accessed during this verification.
- Fresh snapshot validates saved capture hashes/matrices/boot inventories, measured code/input hashes, regenerated host manifest and Markdown file links. HANDOFF links offline commands; historical ignored binaries are not prerequisites.

## 2026-10-10 UTC (bounded M2 evidence preparation scope)
- Accepted 0019 and refined `evaluations/m2-next-evidence.md`: ≤20 cases, explicit input/population caps, deterministic density selection, ingestion outcomes and separate numeric/stack gates.
- User chose a separately pinned real-orbit cohort while preserving historical controls; no new snapshot or exact capture manifest is claimed. Host fixture preparation/preflight and manifest freeze precede target-harness work.
- Updated PLAN/HANDOFF and the firmware guide's next step. Docs-only: workspace check, whitespace and changed-doc local file links pass; no code/dependency/toolchain/hardware change.

## 2026-10-10 UTC (preparation-contract fresh-context verification)
- Exported staged source without ignored artifacts; with cached dependencies and installed toolchain/SDL2, offline workspace check/default/all-feature tests, no_std core check, firmware host tests/strict Clippy, formatting and 23 Python tests pass.
- Rebuilt normal/stress firmware images; all eight positive image-gate cases and the NOBITS negative control pass. Regenerated host catalogue manifest matches saved evidence; Markdown file links resolve.
- HANDOFF now records reproducible verification and links the offline commands. No hardware accessed; fixture preparation and exact expanded-manifest freeze remain next.

## 2026-10-10 UTC (pinned M2 pool and initial source suitability)
- Archived four CelesTrak response bodies/provenance in `tools/fixtures/m2-pool/`; deterministic offline extraction preserves 16 distinct source objects verbatim, with all epochs within 48h of the new cohort UTC. Historical fixtures unchanged.
- Added `overhead-m2-pool-preflight` and published `evaluations/m2-pool-suitability.{md,json}`: initialized paths and all 34 growth/density searches pass; case 07 is densest at 68 stored passes. No full preflight/manifest freeze or target fit claimed.
- Workspace check/default/all-feature tests, no_std core check, strict all-target/all-feature Clippy, fmt, five Python integrity tests, exact offline regeneration and changed-doc links/whitespace pass. No dependencies/toolchain/firmware/hardware changed.
- Full diagnostic/error/partial/RAM and collection/input-memory preflight plus independent numerical references remain next, before the ≤20-case manifest freeze and target implementation.

## 2026-10-10 UTC (pinned-pool fresh-context verification)
- Exported staged source without ignored artifacts; offline workspace check/default/all-feature tests, no_std core check, strict all-target/all-feature Clippy and formatting pass using cached dependencies and the installed toolchain/SDL2.
- Offline pool hash/raw-byte regeneration, all 34 published host searches and exact report comparison pass; firmware default/feature host tests/Clippy and 28 Python tests pass. No target images rebuilt or hardware accessed.
- Clarified fresh-checkout prerequisites/commands, preserved raw-response CRLF through scoped Git attributes, ignored host-tool Python caches, and refreshed HANDOFF. Full preflight/manifest freeze remains next; no new product or preparation-contract decision.

## 2026-10-10 UTC (candidate M2 host ingestion/work/requested-memory preflight)
- Added `overhead-m2-preflight` and deterministic `tools/fixtures/m2-cases/` input archive; all 20 candidate cases pass retained diagnostic/error/partial outcomes and full-report/pass consistency checks. Historical fixtures/pool unchanged.
- Published `evaluations/m2-host-preflight.{md,json}` with capacities/per-record allocation changes, independently counted allocate-copy-free/input overlap, dropped/retained RAM endpoints, repeatability and full requested-memory release. No backend/S3-fit, timing, stack or numerical claim.
- Offline workspace check/default/all-feature tests, no_std core check, strict Clippy, fmt, eight pool/case Python tests and exact debug/release/input regeneration pass. No dependency, core API, toolchain, firmware or hardware changes.
- Numerical references/identical host-target check selection and final contract review/manifest freeze remain next; no target implementation or new policy decision.

## 2026-10-10 UTC (candidate-host fresh-context verification)
- Exported staged source without ignored artifacts; offline workspace check/default/all-feature tests, no_std core, strict Clippy and formatting pass with the installed toolchain/cached dependencies and SDL2.
- Firmware default/feature host tests/Clippy, all 31 Python tests, candidate/pool input integrity checks, and exact candidate debug/release plus pool release reports pass. No hardware accessed or target images rebuilt.
- Added fresh-context startup/check commands and refreshed HANDOFF. Numerical preparation/final manifest freeze remains next; no new policy or dependency/toolchain change.

## 2026-10-11 UTC (M2 numerical preparation and manifest freeze)
- Pinned 12 original CelesTrak TEME vectors and all existing independent coordinate/observer rows in `tools/fixtures/m2-numerical/`; one allocation-free firmware-library checker passes all 75 selected rows on host with unchanged tolerances.
- Completed target metadata/diagnostic representation review and froze all 20 unchanged cases as `m2-bounded-20-v1` under decision 0020; `evaluations/m2-frozen-manifest.md` owns the annex and next implementation block. No new matrix or production policy.
- Workspace check/default/all-feature tests, no_std core, strict Clippy/fmt, firmware host feature combinations, 39 Python tests and exact preflight/numerical regeneration pass; clean-source export verifies offline checks and reports without ignored artifacts.
- No target images built or hardware accessed; no dependency/toolchain/core API changes. Next: implement/capture the frozen suite, then choose operating limits/cadence/over-budget behavior and separately verify scheduling latency.

## 2026-10-11 UTC (frozen-manifest fresh-session verification)
- Exported the Git index without ignored artifacts; offline workspace check/default/all-feature tests, no_std core, strict Clippy/fmt, all firmware host feature combinations and 39 Python tests pass.
- Exact input/numerical/manifest regeneration and debug/release host preflight/numerical reports agree; original reference bytes survive Git staging unchanged. Existing toolchain/dependency caches and SDL2 remain documented prerequisites.
- Refreshed HANDOFF verification; preparation scope, frozen manifest and next target-implementation block are unchanged. No target images built or hardware accessed.

## 2026-10-11 UTC (frozen M2 harness implementation, offline only)
- Added lossless static case tables, the owned 20-case pipeline, timed/diagnostic examples, independent pipeline heap peaks and per-phase two-pattern stack probes; pinned preparation inputs/core/dependencies/toolchain remain unchanged.
- Added strict capture/set validation and normal-image archival/gating with source hashes, section/symbol inventories and frame review; `firmware/M2_CAPTURE.md` owns commands, timeout derivation and limits. No full private collection-capacity or safe-stack claim.
- Workspace/firmware host gates, 48 Python tests, exact preflight/freeze regeneration, clean-source smoke checks, both exact normal image gates and existing linker regression pass. Images remain local ignored artifacts, not target evidence.
- No flash, reset or monitor access. Next: obtain approval for two flashes/four reset-separated captures; operating-budget and scheduling decisions remain open.

## 2026-10-11 UTC (approved frozen M2 S3 captures)
- Flashed the two exact normal images with approval; both timed boots and both diagnostic boots pass: 120 timed samples, 75 unchanged numerical rows per diagnostic boot, 252 phase-stack observations. No failed/partial capture attempt or firmware/dependency/toolchain change.
- Work/heap/collection counters agree across boots/images with full release. Peak requested/backend occupancy is 31,993/32,124 B; slowest aggregation ~25.58 s; deepest observed phase-stack mark 9,248 B is not a safe allocation. `evaluations/s3-m2.md` owns interpretation and limits.
- Preserved raw logs/build/reset/hash provenance in `evaluations/s3-m2/`; added reproducible standard-library reporting and tests. Workspace checks/tests, 52 Python tests, frozen gates and exact table regeneration pass; all boot segments match gated images without multiple-DROM diagnostics.
- Board now holds the diagnostic image, idle with monitors closed. Next: initial operating-budget decision and separate bounded-scheduling verification; whole-device RAM/safe stack and RWX remain open.

## 2026-10-11 UTC (fresh-session verification before commit)
- Exported the exact Git index without ignored files; workspace check/default/all-feature tests, no_std core, strict Clippy/fmt, all firmware host feature combinations and 52 Python tests pass offline.
- Frozen sources/fixtures, exact host preflight/numerics and all derived capture tables reproduce; staged raw-log/sidecar hashes retain original bytes. Both normal M2 images and the complete historical image-gate regression build/pass from the fresh export.
- Updated fresh-session entry points/prerequisites in HANDOFF and harness docs. No hardware access, toolchain/dependency change or new operating-policy decision; remaining M2 scope is unchanged.

## 2026-10-11 UTC (radar-first iteration on the verified engine)
- Accepted 0021: begin the minimal real-data M3 simulator slice while M2 budgets/scheduling remain open; preserve engine correctness, prediction code/tests and frozen evidence.
- Radar quality takes priority over prediction; catalogue size and information-area contents/proportions need visual iteration. The proposed small-catalogue operating package was not accepted.
- Updated PLAN/DESIGN and cross-linked amendments to 0003/0005; HANDOFF now points to refining the M3 slice. Live retrieval remains M6; no scheduler or numeric production limits selected.
- Documentation only; no code/dependency/toolchain or hardware changes. Build/test suites were not rerun; documentation whitespace and local-link checks pass.

## 2026-10-11 UTC (radar-first fresh-session verification before commit)
- Exported staged tracked sources without ignored build/capture artifacts; offline workspace check/default/all-feature tests, no_std core, strict Clippy/fmt, simulator build and local catalogue smoke test pass.
- All 52 Python tests, frozen manifest/source checks and exact capture-table regeneration pass. No simulator window opened, target images rebuilt, hardware accessed or tools/dependencies changed.
- Refreshed HANDOFF with current static-simulator/renderer-stub state, startup links and verification. Next session refines M3 under 0021; M2 limits/scheduling remain open.

## 2026-10-12 UTC (minimal real-data ground-map simulator)
- User chose a map-like ground-track radar; implemented shared no_std + alloc app state, orthographic projection, 1-bit rendering and explicit 1× replay under 0022. Core/prediction/firmware sources and frozen data are unchanged.
- Added zoom, basic identification, typed per-object failures, local catalogue examples and deterministic PNG snapshots; inspected 16-object and 105-object replays at two layouts/zoom scales. No product capacity or cadence selected.
- Workspace check/default and all-feature tests, no-default-feature core/app/render checks, strict Clippy/fmt and diff checks pass; 21 app/render/simulator tests cover state, geometry, rendering and real CLI behavior.
- SDL dummy loop ran for two seconds; no interactive input review, hardware access, firmware build or toolchain change. Next: user feedback on moving radar/density/layout; M2 budgets/scheduling remain open.

## 2026-10-12 UTC (M3 fresh-session verification before commit)
- Exported staged tracked sources to a new directory with an empty build target; offline locked workspace check/default/all-feature tests, core/app/render no-default-feature checks and strict Clippy/fmt pass.
- Built the simulator there; documented snapshots reproduce 4/22/6 visible markers, demo works from an unrelated directory, and SDL dummy-loop smoke passes. Cached dependencies/toolchains and Homebrew SDL2 remain prerequisites; no interactive review or hardware access.
- Found the current-tree frozen Python gate rejects the new workspace lockfile; confirmed this is the only pinned-source mismatch and external locked packages are unchanged. Accepted 0023: historical evidence uses full revision ab267ae587585d1a0fa9983e49bad49537055c0d, without weakening guards or renewing the freeze.
- From that pinned Git archive, all 52 Python tests, pool/case/numerical/source/manifest/table gates, four-log validation and exact derived-table regeneration pass. Documented separate current/historical verification; no target images rebuilt or evidence changed.

## 2026-10-12 UTC (perspective-camera intent; implementation deferred)
- User liked the busier weather/GPS first pass and clarified that markers should represent actual 3D satellites viewed by a north-up camera above the observer; zoom moves the camera at fixed field of view, rather than scaling ground tracks.
- Accepted direction 0024, amending only 0022's projection/zoom intent; retain true observer-horizon eligibility, physical readouts, explicit failures and the existing shared architecture. Numeric camera parameters remain open.
- Updated DESIGN/PLAN and fresh-session HANDOFF; current code/tests/commands still use the orthographic ground map. User explicitly requested documentation only, with implementation refinement deferred to a fresh session.
- No code, dependency, fixture, hardware or toolchain changes; build/test suites not rerun. Documentation whitespace and local file links checked.

## 2026-10-12 UTC (fixed-camera lens-zoom decision)
- Reconsidered the initial camera-travel intuition; accepted 0025's fixed camera with variable FOV, superseding only 0024's moving-camera/fixed-FOV choice. Actual 3D perspective and physical-state contracts remain unchanged.
- Lens zoom favors magnifying the observer-centered scene without crossing satellite altitudes. Fixed camera distance, FOV defaults/range, clipping, Earth depiction and CLI/readout semantics remain open; no numeric proposal was accepted.
- Added the supersession note to 0024 and updated DESIGN/PLAN/HANDOFF. Current code/tests/CLI still implement the orthographic ground map; no behind-camera indicators or implementation changes included.
- Documentation only, approved after preview; whitespace and local file links checked. No build/test rerun, dependency/fixture/toolchain changes or hardware access.

## 2026-10-12 UTC (lens-zoom handoff fresh-source verification before commit)
- Exported staged tracked files to a clean directory with an empty build target; offline locked workspace check/default/all-feature tests, core/app/render no-default-feature checks, strict Clippy and formatting pass.
- Built and ran the current simulator from that export: snapshots reproduce 4/22/6 visible markers from an unrelated working directory with SDL unavailable; SDL dummy-loop smoke runs for two seconds. No ignored binaries needed; cached Rust tools/dependencies and Homebrew SDL2 remain prerequisites.
- Refreshed HANDOFF verification and run prerequisites; 0025 and open camera parameters remain the next-session direction. Results cover the existing ground map, not perspective/lens zoom; no interactive review, hardware access, firmware build or frozen-evidence rerun/change.

## 2026-10-12 UTC (fixed-camera perspective implementation)
- Accepted 0026 after user review: 50,000 km above observer, 20° default/0.1°–100° lens zoom, 1 km near plane, shared WGS-84 Earth outline and actual ECEF satellite projection. Replaced map-radius CLI/readout semantics without changing physical tracking or horizon eligibility.
- Updated shared app/renderer and simulator tests with independent ellipsoid tangency and physical-look-angle references. Inspected weather/GPS snapshots at 20°/100°/5° (4/22/4 markers, SKY 22); the unchanged small demo is empty at default zoom and shows its four eligible objects at 100°.
- Working-tree workspace check/default/all-feature tests, core/app/render no-default checks, strict Clippy/fmt, deterministic CLI snapshots and two-second SDL dummy-loop smoke pass. No fresh-export verification or interactive input/motion review; visual density/layout feedback is next in M3.
- Updated decision/status/usage/handoff docs. No dependencies, core/firmware sources, frozen fixtures/evidence or toolchains changed; no hardware access. M2 operating budgets/scheduling remain open.

## 2026-10-12 UTC (higher fixed camera after perspective feedback)
- User strongly preferred the perspective view, specifically zoom-magnified screen motion and the fuller overview, and chose a 75,000 km fixed camera for a smaller Earth. Accepted 0027, superseding only 0026's height; lens range/controls and physical-state contracts stay unchanged.
- Updated the camera constant, CLI help and geometry/render/snapshot regressions. Weather/GPS now shows 6/22/4 markers at 20°/100°/5° with unchanged SKY 22; inspected regenerated PNGs, including the roughly 15-pixel Earth at widest zoom.
- Workspace check/default/all-feature tests, core/app/render no-default checks, strict Clippy/fmt, deterministic snapshots and two-second SDL dummy-loop smoke pass at the new height. No dependencies, engine/firmware/fixture changes, hardware access or frozen-evidence renewal.
- Recorded the user feedback in DESIGN/PLAN and refreshed usage/handoff. Higher-camera and panel-layout review remain next in M3; no fresh-export verification or agent interactive input review.

## 2026-10-12 UTC (higher-camera framing approved)
- User prefers the 75,000 km view and likes the empty outer band as framing; retain the camera and margin rather than filling it through auto-fit or more objects.
- Recorded this review in 0027/DESIGN/PLAN and current usage/handoff; radar/information-area proportions remain the next visual question in M3, with no production population chosen.
- Documentation only; no code or hardware changes and no test rerun. Prior implementation verification remains applicable; documentation whitespace and local links checked.

## 2026-10-12 UTC (perspective fresh-session verification before commit)
- Exported staged tracked sources to a clean directory with an empty build target; offline locked workspace check/default/all-feature tests, core/app/render no-default checks, strict Clippy/fmt and simulator build pass.
- From an unrelated directory with SDL unavailable, fresh executable snapshots reproduce pool 0/4 markers at 20°/100° and weather/GPS 6/22/4/0 at 20°/100°/5°/0.1°. SDL dummy-loop smoke runs for two seconds; cached Rust tools/dependencies and Homebrew SDL2 remain prerequisites, with no ignored build artifacts needed.
- Refreshed HANDOFF and simulator verification notes; user explicitly deferred radar/panel review to the next session. The 75,000 km camera and empty outer framing are accepted; no further UI changes made.
- No new dependencies, fixtures, toolchains, hardware access, firmware build or frozen-evidence rerun/change. Documentation whitespace/local links checked; M2 budgets/scheduling remain open.

## 2026-10-12 UTC (viewport sizing and borderless square)
- Compared 240/200-pixel allocations and 20°/30°/40°/100° views; user retained 240×240 and provisional 20°. Added shared circular/borderless-circular/square clipping with explicit simulator comparison options, then selected borderless square as default under 0028.
- App/render/CLI tests cover lens-scale preservation, corner clipping for markers/Earth, counts/selection, unchanged physical state, deterministic snapshots and implicit-default square wiring. Weather/GPS stays 6/22/4/0 at 20°/100°/5°/0.1°; at 40° square shows 18 versus circular 17, with SKY 22 and no failures.
- Working-checkout workspace check/tests, app/render no-default checks, targeted strict Clippy and fmt pass; the default 20° PNG matches the reviewed square image byte-for-byte. No new fresh-export or agent interactive verification, dependencies, hardware access, toolchain/firmware changes or frozen-evidence renewal.
- Updated decision/design/plan/usage/handoff; next is right-panel exploration, not finalizing its existing contents. M3 continues and M2 product budgets/scheduling remain open.

## 2026-10-12 UTC (panel direction, visual iteration deferred)
- Reviewed current readouts and agreed normal/debug separation plus removal of branding/routine diagnostic fields from the normal view (0029). Retain redesigned view/sky information; range, other fields, controls and failure communication remain open.
- User supplied Are.na inspiration and the brief “alive and active, but not busy.” Produced disposable normal/debug and instrument-style mockups under `/tmp/overhead-panel-mockups/`; neither normal-panel design was accepted. Pass hills/carets were explicitly illustrative, not predictions.
- User deferred further visual iteration to another session. Recorded direction and boundaries in DESIGN/PLAN/HANDOFF; no panel split, debug toggle, graphical readouts or prediction integration implemented. M3 remains open.
- Design/docs only after the previously verified square-default change; no further application code, test rerun, dependencies, hardware/toolchain work or frozen-evidence changes.

## 2026-10-12 UTC (square-default fresh-session verification before commit)
- Exported the staged Git source tree into a fresh directory with an empty build target. Offline locked workspace check/default/all-feature tests, core/app/render no-default checks, strict workspace Clippy/fmt and simulator build pass.
- Fresh executable runs from an unrelated directory with SDL unavailable: pool 0/4 at 20°/100°, weather/GPS square 6/18/22/4/0 at 20°/40°/100°/5°/0.1°, circular modes 17 at 40°, all with zero failures. Default 20° PNG matches the reviewed square image; two-second SDL dummy-loop smoke passes.
- Updated HANDOFF and simulator verification notes. Existing Rust caches and Homebrew SDL2 are prerequisites; no ignored builds or disposable mockups are required. Normal/debug split remains direction only; panel design is deferred.
- No new application code, dependencies, hardware access, firmware/toolchain changes or frozen-evidence renewal; no agent interactive review. Documentation whitespace/local links checked.

## 2026-10-13 UTC (session orientation and automatic wrap-up)
- Added `/next` for a bounded, read-only next-task recommendation; expanded `/handoff` to verify, preserve fresh-session context, then commit and push without routine approval (0030).
- AGENTS routes equivalent natural-language requests to these prompts. Ambiguous scope, unresolved checks, unsafe Git recovery and unclear push destinations require a pause; unrelated work is preserved.
- Refreshed HANDOFF while retaining the unapproved-panel boundary and M3 next step. PLAN unchanged: no milestone work completed or product decisions altered.
- Docs/prompts only: whitespace, local paths/links and instruction consistency reviewed; no Rust checks rerun, hardware/toolchain changes or frozen-evidence renewal.

## 2026-10-13 UTC (documentation consolidation)
- Shortened the default reading path: grouped completed PLAN work, separated resume context from DESIGN intent, and linked simulator verification to dated history. M3 panel exploration and M2 budgets/scheduling remain open; no product scope changed.
- Corrected stale firmware/fixture status and separated current Python checks from pinned M2 reproduction. Accepted decisions, frozen document bytes, fixture data and evidence remain unchanged.
- Added the cleanup prompt and AGENTS routing, including a safeguard for manifest-hashed documentation; guarded completed bootstrap setup against accidental reuse. User confirmed inclusion of the pre-existing prompt/routing in the wrap-up commit.
- Docs-only verification: final diff, whitespace, local links/anchors/paths and instruction consistency checked; command contracts reviewed statically. No Rust/runtime checks, hardware/toolchain changes or evidence regeneration; older records and external sources were not exhaustively revalidated.

## 2026-10-13 UTC (retire completed bootstrap prompt)
- Deleted `.pi/prompts/bootstrap.md` at the user's request; setup is complete and `/resume`/`/next` cover ongoing orientation. Historical bootstrap mentions are retained.
- Updated HANDOFF for the next session; PLAN, DESIGN and accepted decisions remain unchanged. Next product work is still scoping M3 panel exploration with the user.
- Checked final diff, whitespace, handoff local links/anchors/paths, remaining bootstrap references and instruction consistency. No Rust checks rerun: no code/build inputs changed; no runtime/hardware checks, toolchain changes or frozen-evidence renewal.

## 2026-10-13 UTC (consolidate orientation prompts)
- Deleted `.pi/prompts/resume.md` at the user's request; `/next` remains unchanged and covers orientation plus a bounded task recommendation (0031).
- Updated HANDOFF and recorded the choice in `docs/decisions/0031-consolidate-orientation-prompts.md`; historical prompt mentions are retained. PLAN/DESIGN unchanged; next product work remains scoping M3 panel design with the user.
- Checked final diff, whitespace, changed-document local links/anchors/paths, remaining resume references and instruction consistency. No Rust checks rerun because no code/build inputs changed; no runtime/hardware checks, toolchain changes or frozen-evidence renewal.

## 2026-10-15 UTC (wide radar and selected-satellite glyph direction)
- Accepted 0032's future presentation direction: wide borderless radar, off-screen indicators, marker-adjacent bare ID/ISS exception, and right-hand category/elevation/altitude/speed/vertical-coil period glyphs; normal counts/FOV removed from the brief, not the executable.
- Retained one final schematic in `docs/mockups/0032-glyph-radar.png`; DESIGN and 0032 preserve the starting point and open contracts without requiring chat, `/tmp` scripts or the iteration history. Updated PLAN/HANDOFF and clarified current simulator usage.
- Docs/static-image changes only; square radar and diagnostic panel remain implemented. Reviewed source/tests and generated synthetic 1-bit mockups, not real-data/target validation; no Rust checks rerun because code/build inputs did not change.
- Verified final/staged whitespace, changed-document local links/anchors/paths, retained PNG dimensions/mode and instruction consistency. No interactive/hardware checks, toolchain changes or frozen-evidence renewal; M2 budgets and M3 implementation remain open.

## 2026-10-15 UTC (wide-radar comparison and visual approval)
- Implemented opt-in `--wide` under 0033 in shared app/render code and the simulator: 352×240, vertical FOV preserving pixel scale, one arrow per eligible off-screen satellite with overlaps allowed, no invalid-depth arrows, and explicit warning notices; square diagnostics remain default.
- User approved the wide layout/arrows and deferred selected-marker identification to next session. Updated DESIGN/PLAN/HANDOFF and simulator usage; label placement/collisions, glyph mappings/transitions and final normal/debug access remain open.
- Wrap-up reran fmt, workspace check and full workspace tests successfully; headless CLI regressions cover two real catalogues/times with independent geometry. Earlier snapshots show weather/GPS at 20° with 8 markers/14 arrows and at 100° with 22/0; selected PNGs visually inspected. An earlier concurrent rebuild caused CLI spawn ENOENT; serial reruns pass.
- No new dependencies, engine/fixture/lockfile changes, agent interactive/hardware validation, toolchain/firmware work or frozen-evidence renewal. M2 budgets/scheduling remain open; no device-performance claim.

## 2026-10-16 UTC (selected-marker identification and zoom visibility)
- Implemented wide-only NORAD ID / ISS labels under [0034](decisions/0034-selected-marker-identification.md): bounded placement, transparent overlaps and full-width IDs; square diagnostics, arrows, selection and warnings unchanged.
- User review of crowding led to [0035](decisions/0035-label-zoom-visibility.md): configurable 70° hide / 60° restore hysteresis in clockless app state, selected diamond retained. Dither mockups stayed exploratory; updated HANDOFF/PLAN/DESIGN and simulator reproduction/tuning commands.
- Wrap-up reran fmt, workspace check/tests, app/render no-default-feature checks and strict all-target app/render/sim Clippy successfully; fixed two new-test iterator lint warnings. Checked local Markdown links/anchors and final/staged whitespace.
- Earlier headless snapshots/pixel comparisons covered edges, ISS, six-digit IDs and zoom overrides; baseline unchanged and hiding removes only label ink. No agent interactive/hardware/performance validation, new dependencies, core/fixture/lockfile changes or frozen-M2 renewal; new zoom-behavior visual review remains pending.

## 2026-10-17 UTC (glyph wrapper direction and label-review acceptance)
- User confirmed acceptance of existing 70°/60° label behavior; recorded [0036](decisions/0036-shared-glyph-capsule.md)'s shared rounded capsule, 1px outline and one central break per long side. Glyph mappings/transitions remain unimplemented and unscoped.
- Retained `docs/mockups/0036-glyph-capsule.png` with DESIGN provenance; updated PLAN/HANDOFF and decision cross-references. Circular/info-brick, generative-field and real-data population-graph mocks stayed exploratory, not a replacement layout or approved history policy.
- Earlier session headless replays and a temporary exporter supported mock comparisons; `cargo check --workspace` passed. Wrap-up checked Markdown links/anchors, image mode/dimensions/radar provenance, instruction consistency and final/staged whitespace; no Rust checks/tests rerun for the docs/image-only diff.
- No application code, dependencies, lockfiles, source fixtures, firmware/toolchain or frozen-M2 changes; no agent interactive, physical-display or performance validation. Next: agree a bounded first glyph contract, not implement the entire stack by inference.

## 2026-10-17 UTC (static elevation glyph and visual acceptance)
- Implemented [0037](decisions/0037-static-elevation-glyph-contract.md) in `render/src/{glyphs,lib}.rs`: true-elevation fill, shortened capsule, independent warning area and absent-selection clearing. User reviewed and accepted the snapshot output; radar/arrows, selection, label hysteresis and square diagnostics remain unchanged.
- Added renderer pixel/lifecycle coverage and independent real-data glyph checks in `sim/tests/snapshot.rs`; updated simulator usage and current docs. Renderer directly uses already-locked `libm`; no new package/version, app/core runtime, fixture, firmware or frozen-M2 changes.
- Wrap-up reran workspace check/tests, fmt, app/render no-default-feature checks and strict all-target app/render/sim Clippy successfully; checked local Markdown links/anchors, instruction consistency and final/staged whitespace. Earlier headless comparisons at four zooms preserved square PNG bytes, wide radar pixels and physical/count reports.
- No interactive, physical-display or performance validation. Next: agree another bounded glyph contract (altitude recommended, not approved); other mappings, full-stack layout and transitions remain open. No new slice started or production policy selected.

## 2026-10-17 UTC (labelled borderless glyph direction)
- Accepted [0038](decisions/0038-labelled-borderless-glyph-direction.md): labelled borderless circular-data-glyph stack, padded separator, equal 10px outer padding, thin navigation cross and simple station body/wings (B); 0037 remains the executable contract.
- Retained navigation/station references in `docs/mockups/0038-labelled-glyph-*.png`; updated DESIGN/PLAN/HANDOFF and earlier decision cross-references. Synthetic glyph states are not readings or classifications of the replay's selected satellite.
- Wrap-up checked local links/paths/anchors, instruction consistency, final/staged whitespace, 1-bit PNG dimensions/padding, unchanged radar pixels and station-only substitution. Rust checks were not rerun because only docs/static images changed; no interactive, hardware, toolchain or frozen-M2 work.
- Next recommendation: review explicit warning placement displaced by the full-height stack before bounding implementation. Scales, speed/period semantics, category rules, bitmap geometry and lifecycle remain open; no new implementation slice started.

## 2026-10-17 UTC (bottom-left condition-driven notice overlay)
- Accepted [0039](decisions/0039-bottom-left-condition-driven-notices.md)'s bottom-left placement/lifecycle after mock review, then [0040](decisions/0040-white-backed-bottom-left-notice-contract.md)'s small white backing that may cover crossing graphics. Retained illustrative mocks; executable visual acceptance remains pending.
- Implemented notice-only relocation in `render/src/lib.rs`, with opaque bounds, recovery, real selected-marker/ID overlap and CLI warning tests in `sim/tests/snapshot.rs`; capsule, square diagnostics, physical state and selection remain unchanged. Updated current docs and added a self-contained [snapshot review recipe](../sim/README.md#notice-overlay-review).
- Wrap-up reran workspace check/tests, fmt, app/render no-default-feature checks and strict all-target app/render/sim Clippy successfully; verified the recipe reproduces all four earlier warning/crossing PNGs byte-for-byte, local links/anchors, retained image formats and whitespace. Earlier healthy square/wide snapshots were unchanged before/after.
- No dependencies, core/app runtime, fixtures, lockfiles, firmware/toolchain or frozen-M2 changes; no interactive, physical-display or performance validation. Next: user review of executable notices, then one bounded glyph contract; full-stack mappings/lifecycle remain open.

## 2026-10-17 UTC (circular elevation glyph and executable acceptance)
- Accepted and implemented [0041](decisions/0041-circular-elevation-only-contract.md) in `render/src/{glyphs,lib}.rs`: circular cutout, `Elev` label and retained separator without selection; user accepted executable output and confirmed prior notice acceptance. Other glyphs remain absent.
- Added exact raster/lifecycle and independent real-data coverage in renderer tests and `sim/tests/snapshot.rs`; retained illustrative references and updated simulator usage, DESIGN/PLAN/HANDOFF and decision cross-references. Earlier 12-case comparisons preserved square PNG bytes, wide radar/notices and count/diagnostic reports.
- Wrap-up freshly reran workspace check/tests, fmt, app/render no-default-feature checks and strict all-target app/render/sim Clippy successfully; checked local links/anchors, retained 1-bit images and final/staged whitespace. No dependencies, core/app runtime, fixtures, lockfiles, firmware/toolchain or frozen-M2 changes; no interactive/display/performance validation.
- Next recommendation: agree a bounded static concentric-circle altitude contract, not implement it yet. Its scale/raster/lifecycle remain open; earlier diamond/bar mapping is not approved for circles. No new implementation slice started.

## 2026-10-17 UTC (static altitude glyph and executable acceptance)
- Accepted and implemented [0042](decisions/0042-static-altitude-glyph-contract.md) in `render/src/{glyphs,lib}.rs`: fixed compressed true-altitude scale, concentric outlines, `Alt` label and immediate two-field lifecycle. User separately accepted the fresh executable output; elevation, notices, radar and square diagnostics remain unchanged.
- Added exact mapping/raster/lifecycle and independent real-data coverage in renderer tests and `sim/tests/snapshot.rs`; retained illustrative references and updated simulator recipes, DESIGN/PLAN/HANDOFF and decision cross-references. Earlier 12-case comparisons preserved square PNG bytes, wide pixels outside altitude and count/diagnostic reports.
- Wrap-up freshly reran workspace check/tests, fmt, app/render no-default-feature checks and strict all-target app/render/sim Clippy successfully; checked local links/anchors, retained 1-bit images and final/staged whitespace. No dependencies, core/app runtime, fixtures, lockfiles, firmware/toolchain or frozen-M2 changes; no interactive/display/performance validation.
- Next recommendation: propose a bounded static speed-arc contract, settling reference frame/input, scale/raster and lifecycle before coding. No speed metric or next implementation is authorized; category, period and full-stack semantics remain open.

## 2026-10-17 UTC (static speed arc and executable acceptance)
- Accepted and implemented [0043](decisions/0043-static-speed-glyph-contract.md): true TEME speed in `app/src/lib.rs`, fixed linear 0–12 km/s arc and immediate three-field lifecycle in `render/src/{glyphs,lib}.rs`. User separately accepted fresh executable output; square diagnostics, radar, prior fields, notices and selection remain unchanged.
- Extended app/render and independent `sim/tests/snapshot.rs` coverage; retained illustrative references and updated simulator recipes, DESIGN/PLAN/HANDOFF and decision cross-references. Earlier 15-case comparisons preserved square PNG bytes, wide pixels outside speed and count/diagnostic reports; all three documented review recipes ran headlessly.
- Wrap-up freshly reran workspace check/tests, fmt, app/render no-default-feature checks and strict all-target app/render/sim Clippy successfully; checked local links/anchors, retained binary images and final/staged whitespace. No new dependency, core propagation, fixture, lockfile, firmware/toolchain or frozen-M2 change; no interactive/display/performance validation or new RAM evidence.
- Next recommendation: propose a bounded static period-spiral contract, settling meaning/input, scale/raster and lifecycle before coding. No period metric or next implementation is authorized; category, transitions and full-stack semantics remain open.

## 2026-10-17 UTC (static nominal-period spiral and executable acceptance)
- Accepted and implemented [0044](decisions/0044-static-period-glyph-contract.md): selected element-set period in `app/src/lib.rs`, fixed logarithmic 2½-to-one-turn spiral and static four-field lifecycle in `render/src/{glyphs,lib}.rs`. User separately accepted fresh executable output; prior fields, radar, notices, square diagnostics and selection remain unchanged.
- Extended app/render and independent `sim/tests/snapshot.rs` coverage; retained approved illustrative references and updated usage/scope docs. Earlier 15-case captures preserved square bytes, wide pixels outside period and diagnostics; a synthetic 90-minute control matched the approved raster and documented recipes ran headlessly.
- Wrap-up freshly reran workspace check/tests, fmt, app/render no-default-feature checks and strict all-target app/render/sim Clippy successfully; checked links/anchors, retained 1-bit images and final/staged whitespace. No dependencies, core propagation, fixtures, lockfiles, firmware/toolchain or frozen-M2 changes; no interactive/display/target validation or 20 Hz budget claim.
- Next recommendation: scope one category contract covering assignment, ambiguous/unknown membership and bounded raster/lifecycle before implementation. No new slice started; category implementation, full-stack transitions and debug access remain unapproved.

## 2026-10-17 UTC (static group-derived category and executable acceptance)
- Accepted and implemented [0045](decisions/0045-static-group-category-contract.md): explicit source-group roles, Station > Navigation > Weather > Unknown priority, approved Cat/icons and immediate five-field lifecycle. User separately accepted fresh executable output; per-ID mapping and conflict-to-Unknown proposals were rejected.
- Added shared app resolution, host loader metadata, renderer masks and loader/app/render/CLI coverage; updated example manifests, usage and retained preview provenance. One local tools→app dependency/lockfile edge; no external package, orbital fixture, core propagation, firmware/toolchain or frozen-M2 change.
- Wrap-up freshly reran workspace check/tests, fmt, app/render no-default-feature checks and strict all-target app/render/sim/tools Clippy; reran the documented headless recipe and checked exact preview parity, 1-bit assets, links/anchors and whitespace. Earlier 13-case comparisons preserved square bytes, wide pixels outside Cat and count/diagnostic reports.
- Next recommendation: design a bounded selection-change transition contract covering fields, timing, interruption and selection loss before coding. No new implementation slice, interactive/display/target validation or device-budget claim; final debug access and M2 budgets/scheduling remain open.

## 2026-10-17 UTC (selected-data transitions and interactive acceptance)
- Accepted and implemented [0046](decisions/0046-selected-data-glyph-transition-contract.md): 250 ms selected-ID transitions for four data glyphs, immediate Cat; the user separately approved design, authorized implementation and accepted the interactive animation.
- Added explicit-time renderer presentation state, deterministic timeline/pixel tests and thin simulator timing; headless snapshots and square diagnostics stay static, with true physical readouts untouched.
- Wrap-up passed workspace check/tests, fmt, app/render no-default-feature checks, strict all-target app/render/sim/tools Clippy and doc/link/whitespace review. No physical-display or target timing validation; next scope M3 normal/debug access before code.

## 2026-10-18 UTC (text-first debug access contract)
- Accepted [0047](decisions/0047-text-first-debug-access-contract.md): radar-free tracking/data-health debug for interactive wide replay, `v` toggle and explicit `--wide --debug` start; the square baseline remains unchanged.
- Recorded objective fields, host-log boundaries, state-preserving toggles and snapshot/CLI constraints in 0047; updated DESIGN, PLAN and HANDOFF. No debug implementation or executable visual approval.
- Wrap-up checked local links/paths, documentation consistency and unstaged/staged whitespace; no Rust checks were rerun because the diff is documentation-only. No firmware, hardware, toolchain or frozen-M2 work.
- Next: implement 0047 and separately review executable output; preserve wide normal notices, true-state semantics and historical snapshots.

## 2026-10-18 UTC (debug layout and overflow approval)
- User approved [0047's layout/overflow reference](mockups/0047-debug-layout-proposal.md) after reviewing six native-size 1-bit illustrative pages; this closes the preimplementation renderer-review gate, not implementation authorization or executable acceptance.
- Retained geometry, numeric/absence formatting, bounded names/causes and explicit host-log guidance; updated 0047, DESIGN, PLAN and HANDOFF. No runtime code or new implementation slice.
- Preview checks covered bitmap parity, bounds, binary pixels, deterministic regeneration and text-boundary controls; wrap-up checked retained font cells/margins, local links/anchors, doc consistency and unstaged/staged whitespace. Rust checks were not rerun for this docs/reference-PNG-only diff.
- Next: obtain implementation authorization, implement 0047, then verify and seek executable review. No simulator/hardware, dependency, fixture, firmware/toolchain or frozen-M2 changes; no target-performance claim.

## 2026-10-18 UTC (debug implementation and executable acceptance)
- Separately authorized and implemented [0047](decisions/0047-text-first-debug-access-contract.md): independent text-first debug renderer, wide-only `v`/`--debug`, explicit bounded text/values and static return without hidden glyph motion. App/core truth, full host reports, normal notices and snapshot policy remain unchanged.
- Workspace check/tests, app/render no-default-feature checks, formatting and strict all-target app/render/sim/tools Clippy passed; six pre/post square/wide-normal PNGs and stderr reports were byte-identical. No new dependency or fixture/firmware/toolchain/frozen-M2 changes.
- The user subsequently said the fresh executable looks great, closing the separate visual gate; updated status docs without code changes or rerunning Rust checks. No physical-display or target-performance claim; next implementation scope remains unselected.

## 2026-10-18 UTC (debug implementation wrap-up)
- Reviewed the complete session diff and prepared a concise [handoff](HANDOFF.md); 0047 is implemented and user visually accepted. No new implementation slice or M3 closure was started.
- Freshly reran workspace check/tests, app/render no-default-feature checks, formatting and strict all-target app/render/sim/tools Clippy successfully. Earlier six-case normal PNG/stderr parity remains distinct from these fresh checks; no SDL window or hardware access by the agent.
- Next: assess M3's exit criteria and recommend closure or one specific remaining gap before new implementation. M2 operating budgets/scheduling and hardware risks remain open; frozen evidence is unchanged.

## 2026-10-18 UTC (M3 exit verification and closure)
- With user approval, verified M3's motion/zoom, engine traceability and recorded density/layout feedback; marked it complete in [PLAN](PLAN.md#m3--minimal-real-data-radar-complete). No source change or new implementation slice.
- Workspace check/tests, app/render no-default-feature check and formatting passed on source `64db11a`; existing executable visual acceptance remains separate from these host checks.
- Updated [HANDOFF](HANDOFF.md); wrap-up checks local links/anchors, instruction consistency and unstaged/staged whitespace. Rust checks are not rerun for the documentation-only wrap-up.
- Next: propose one bounded post-M3 task and obtain scope agreement. M2 budgets/scheduling and hardware risks remain open; no SDL/hardware access, frozen-evidence changes or target-performance claim.

## 2026-10-18 UTC (M4 empty-view contract approval and wrap-up)
- User chose M4 empty-view review and approved [0048](decisions/0048-refined-empty-view-notices.md): bounded off-screen/horizon/fallback wording and wider bottom-left backing; implementation still needs separate authorization.
- Retained two native-size binary illustrative comparisons and [provenance](mockups/0048-empty-view-proposal.md), based on two headless historical snapshots; no new executable notice behavior or physical-display claim.
- Updated PLAN, DESIGN, 0039/0040 cross-references and HANDOFF. Docs/images-only verification: local links/anchors, instruction consistency, image dimensions/binary pixels and whitespace; Rust checks not rerun, frozen-M2 evidence unchanged.
- Next: ask before implementing 0048; preserve square/physical truth and warning lifecycle. M2 budgets/scheduling, Sharp output, RAM/safe stack and RWX remain open.

## 2026-10-18 UTC (M4 empty-view notice implementation and acceptance)
- Separately authorized and implemented [0048](decisions/0048-refined-empty-view-notices.md) in `render/src/lib.rs`: arrow/horizon/fallback status with wider backing; independent warnings, square, selection and physical state unchanged.
- Added renderer classification/pixel/recovery and `sim/tests/snapshot.rs` headless real-data/omission tests; updated [simulator usage](../sim/README.md#wide-radar-comparison) and current status docs. User separately accepted fresh executable arrow and horizon snapshots; retained mocks remain illustrative.
- Wrap-up verified workspace check/tests, app/render no-default-feature check, strict app/render/sim Clippy, formatting, local links and whitespace. No new dependencies, fixtures, hardware/firmware/toolchain or frozen-M2 evidence; host images do not validate target legibility or costs.
- Next: scope one bounded M4 stable automatic-selection contract with user approval before implementation; M2 operating budgets/scheduling and Sharp bring-up remain open.

## 2026-10-18 UTC (M4 stable wide selection and interactive acceptance)
- Agreed, separately authorized and implemented [0049](decisions/0049-stable-wide-selection.md): wide selection persists across zoom/motion viewport exits while tracked above horizon, with current true-state strip/debug; Tab chooses in-view markers and genuine loss falls back to first in-view ID. Square/circular stay visible-only.
- Updated `app/src/lib.rs`, debug wording, app/render/sim tests, [usage](../sim/README.md#wide-radar-comparison) and scope docs; user separately confirmed accepting the code/contract and interactive behavior.
- Wrap-up freshly passed workspace check/tests, app/render no-default-feature checks, formatting, strict all-target app/render/sim Clippy and link/whitespace review. No agent-run SDL, hardware, firmware, dependency or frozen-M2 work; no target/panel claim.
- Next: scope one bounded M4 secondary-information comparison with user approval before implementation; no selected-arrow styling, new ranking/readout or production budget is approved.

## 2026-10-18 UTC (M4 range review and prediction-display deferral)
- Retained [native 1-bit range comparison and provenance](mockups/0050-range-vs-no-readout.md) from headless wide/square snapshots; off-screen selection is an illustrative same-UTC composite, not a captured interactive frame.
- User chose [0050](decisions/0050-keep-range-in-debug-and-defer-display-prediction.md): keep range in debug and defer display prediction/countdown study for now; the existing pass engine/tool, M4 notices and wide selection are unchanged.
- Updated PLAN/DESIGN/HANDOFF without closing a milestone checkbox. Next: scope an offline coastline-legibility comparison before choosing data, raster rules or implementation; no new slice started.
- Docs/image-only verification: local links, 1-bit dimensions, whitespace and final/staged diff review; no Rust checks rerun because no code/build inputs changed. No interactive/hardware/firmware/frozen-M2 or target-display validation.

## 2026-10-19 UTC (M4 offline coastline comparison and angular direction)
- Retained [source provenance/initial 1-bit comparison](mockups/0051-coastline-legibility-comparison.md), [5° local](mockups/0052-local-coastline-comparison.md), [5°–20°](mockups/0053-coastline-zoom-progression.md) and [40°–100°](mockups/0054-coastline-overview-comparison.md) native-size sheets; only the no-coast columns are executable simulator output.
- User selected [0051's angular visual direction](decisions/0051-angular-coastline-appearance-direction.md) throughout reviewed 5°–100°; provisional Natural Earth source, rank/RDP reduction, raster/occlusion, below-5° behavior and implementation remain unapproved. PLAN coastline checkbox stays open.
- Built simulator and generated headless historical source PNGs; wrap-up verified retained binary panels, provenance, links, whitespace and staged diff. No Rust code/build input changed, so workspace check/tests were not rerun; no SDL window, hardware, firmware, dependency or frozen-M2 work.
- Next: scope source/geometry/budget/raster contract for user review before separately authorizing implementation. M2 budget/scheduling and physical-panel/target validation remain open.

## 2026-10-20 UTC (M4 coastline source and offline geometry studies)
- Extended [0051](decisions/0051-angular-coastline-appearance-direction.md) with evidence-gated below-5° exploration and accepted [0052's conditional Natural Earth candidate](decisions/0052-natural-earth-coastline-candidate.md); [contract proposal](mockups/0055-coastline-contract-proposal.md) remains unapproved, no renderer/asset implementation.
- Added reproducible `tools/offline/` preflight, reduction, quantization/culling and sampling studies with [source/evidence](evaluations/m4-coastline-source-preflight.md) and [native sheets](mockups/0057-coastline-sampling-comparison.md). User chose 40 km only as a study baseline; finer sampling changes 1-bit ink without proving curve/tangent accuracy.
- Fresh workspace check/tests, eight Python tests, pinned archive/report hashes, binary images, links and whitespace passed. No interactive replay, hardware, firmware or frozen-M2 capture; offline overlays are not executable or target validation.
- Next: compare a pixel-stable clipped stroke offline against 0057 and tangent/edge controls; exact raster, budget, tight-zoom policy and implementation require separate agreement.

## 2026-10-20 UTC (M4 coastline offline evidence and no-omission review)
- Added offline stroke, precision, visibility/curvature, bounded-work, local-gap/fallback, narrow numeric-predicate and two-pass/streaming studies in `tools/offline/`, with focused evaluations, tests and 0058/0059 mockups; no coast runtime or adopted asset.
- Accepted [provisional measurement gates](evaluations/m4-coastline-budget-preflight.md), not device headroom. User rejected resolvable geography gaps/dropouts under [0053](decisions/0053-no-resolvable-coastline-omissions.md); [0060](mockups/0060-coastline-first-executable-slice-proposal.md) remains a proposal, not authorization.
- Wrap-up verified 28 offline Python tests, workspace check/tests, local links, 1-bit images and diff whitespace; no interactive SDL, firmware/hardware, Sharp/target cost or frozen-M2 capture.
- Next: review a finite numeric/commit path and exceptional-failure presentation before separate asset/renderer authorization; M4 coastline checkbox remains open.

## 2026-10-20 UTC (M4 first executable coastline comparison)
- User approved the 40 km orientation look, a bounded wide-only implementation and `COAST ERROR` for genuinely irrecoverable coast failure under [0054](decisions/0054-first-executable-coastline-comparison.md); then accepted [fresh executable images](mockups/0061-first-executable-coastline-review.md) and their simulator appearance, not device readiness.
- Added checked Natural Earth export/provenance (`tools/offline/export_coastline.py`, `render/assets/`), shared surface projection and 1-bit coast rendering in `app/src/projection.rs` / `render/src/`, preserving square/circular output and foreground truth.
- Wrap-up workspace check/tests, app/render no-default-feature check, strict app/render/sim Clippy, formatting, offline tests, export hash, 1-bit images and links/whitespace pass; no agent interactive SDL, firmware/hardware, new dependency, toolchain or frozen-M2 change.
- Next: bounded no-coast/tangent/viewport verification for [0053](decisions/0053-no-resolvable-coastline-omissions.md); 0.2° sampling may miss a narrow visible run, and target time/stack/Sharp capacity remain unmeasured. M4 coastline checkbox stays open.

## 2026-10-20 UTC (M4 coastline host verification and bounded screen-effect study)
- Added dense/no-coast and isolated-export limb/viewport controls in `render/src/coast.rs`, plus `render/src/lib.rs` foreground/notice controls and injected late-ink rollback; no production appearance change.
- Recorded ten-scene [host cost preflight](evaluations/m4-coastline-host-cost-preflight.md) and [bounded study](evaluations/m4-coastline-bounded-segment-study.md): four 2–7-cell edge runs and all 1,734 isolated segments at seven fixed scenes had no qualifying gap; unresolved visibility was not classified invisible.
- Fresh workspace check/tests, render no-default-feature check, strict all-target render Clippy, formatting, links and whitespace pass; host `f64` margins are not formally certified and no target, Sharp, firmware or frozen-M2 evidence was obtained.
- Next: investigate outward-rounded host enclosure for selected short runs; [0053](decisions/0053-no-resolvable-coastline-omissions.md) and the M4 coastline checkbox remain open, as do target resource and physical-display gates.

## 2026-10-22 UTC (M4 coastline arithmetic audit and iteration boundary)
- Added a host-only conditional outward-rounded projection/lens audit for four short runs in `render/src/coast/visibility_bound_study/rounded_projection.rs`; [study](evaluations/m4-coastline-bounded-segment-study.md) records 256 uncertified camera-input bins, not an all-view proof or renderer change.
- User reaffirmed accepting the executable 40 km appearance and chose [0055](decisions/0055-defer-all-view-coastline-proof-for-m4.md): defer all-view proof this iteration, retain known-gap-as-bug policy, and move toward device gates. PLAN coastline item remains open.
- Fresh workspace check/tests, render no-default check, all-target render Clippy, formatting, local links and whitespace pass. No target build, hardware, firmware, toolchain or frozen-M2 work; next is an authorized target measurement setup, not more proof churn.

## 2026-10-22 UTC (M4 offline Stage A coastline measurement harness)
- Added an opt-in renderer measurement seam, fixture-backed 1-bit RAM target and separate unbuilt firmware measurement entry point in `render/src/measurement.rs` and `firmware/src/coast_*.rs`; [protocol](evaluations/m4-coastline-device-measurement-protocol.md) records scope and open gates.
- Host checks/tests and strict Clippy pass for workspace/render/firmware features; no target compile/link, image-size comparison, board timing, Sharp or frozen-M2 rerun. Existing kernel baseline is unchanged by default; the evolving firmware lockfile includes optional app/render/graphics packages.
- Next: review target-only build and off/on image comparability, probe ownership and missing late-failure controls before seeking separate target-build approval. M4 coast/device acceptance remains open; no new production budget or coastline decision.

## 2026-10-23 UTC (M4 coastline Stage A S3 capture and stop)
- Fixed measurement-only allocator/controls and excluded coast code from the off ELF; two separately approved, exact-gated images were flashed and captured on the S3 using a 1-bit RAM target ([protocol](evaluations/m4-coastline-device-measurement-protocol.md); [raw logs](evaluations/m4-coastline-s3/README.md)).
- On − off `.rodata` + `.text` = 65,020 B; max observed complete coast rebuild = **9,781,141 µs** versus provisional **5 ms**: target timing fails. Frame-off outputs and four late pixel controls matched; no Sharp/whole-device validation, stack-safety proof or independent geographic pixel oracle.
- Host checks/tests, exact image gates, capture row audit, formatting and diff checks passed; frozen M2 evidence was not refreshed. Board left running the coast-on measurement image. Next: offline performance/algorithm feasibility review without weakening the visible-omission rule or starting another device run without approval.

## 2026-10-23 UTC (M4 coastline offline work review and rejection/reuse spike)
- Added [performance review](evaluations/m4-coastline-performance-review.md), test-only `render/src/coast/work_review.rs` and retained host/ELF evidence; 88,551–101,847 source-level coast-point evaluations per rebuild, not measured S3 phase attribution.
- The [host candidate spike](evaluations/m4-coastline-candidate-spike.md) reproduces exact isolated-segment and full-layer ink in eleven scenes; culling/reuse leaves 19,653 expensive polar evaluations and ~2.5× host speedup, so it is not recommended as a stand-alone device remedy. Production asset, renderer, firmware and M4 status remain unchanged.
- Workspace check/tests, render measurement-feature tests, app/render no-default check, formatting, two release runs of each probe, retained-evidence/S3 audits and links/whitespace passed; no target build, device access, toolchain change or frozen-M2 rerun. Next: scope a host-only compact-geometry/interpolation experiment, without adopting a new representation or requesting a flash.

## 2026-10-24 UTC (M4 bounded representation trial and location-preparation fallback)
- User agreed [0056](decisions/0056-bounded-coastline-architecture-trial.md): one host representation experiment, then at most one separately approved promising-candidate target check; pivot to scoping set-location/preparation/reuse if unconvincing, rather than prolonging general-renderer optimization.
- Added [test-only quadratic ECEF/f32 refinement trial](evaluations/m4-coastline-representation-spike.md), retained logs and native comparison sheets. Packed representation is 32,211 B; polar work falls to 4,146 simple transforms / 1,382 flattening nodes. Eleven-scene host medians improve ~36–65×, not a forecast from the old S3 seconds. All tested isolated raster comparisons are within 1px in both directions, including 1,810 additional tight controls; changed pixels and finite-scene limitations are recorded, not user visual acceptance.
- Recommend the single target feasibility check, not production promotion. Existing renderer/asset, firmware and hardware are unchanged; no persistence, cache, location UI or precision policy was adopted. Compiled increment, target scratch/time, Sharp and non-coast frame cost remain open.
- Workspace check/tests, renderer measurement-feature tests, app/render no-default check, formatting, two release representation runs, evidence/image/old-log audits and local links/whitespace passed. No firmware host test, target build/run, toolchain change or board access. Next: review appearance and obtain separate target-check authorization; no further host algorithm campaign.
- Subsequent user review accepted the candidate's appearance ("The candidate looks great"), closing the host appearance-review gate separately from the test results. Target-check authorization and device adoption remain open; no code or hardware action followed from this visual acceptance.

## 2026-10-24 UTC (single authorized quadratic-representation S3 feasibility check)
- The user separately authorized measurement-only implementation, target builds and exact-gated flash/run. Extracted the accepted trial behind an opt-in renderer feature and added a separate firmware image; production rendering/asset, tracking, historical firmware paths, dependencies/lockfiles, toolchain and frozen M2 evidence are unchanged. Fresh host extraction reproduced accepted review hashes, packed bytes and prior shape/work metrics exactly.
- [The single target check](evaluations/m4-coastline-representation-target.md) completed on exact-gated off/on images: maximum coast rebuild **22,489 µs** (~435× faster than the old 9,781,141 µs, still 4.50× the provisional 5 ms screen); compiled increment **58,156 B** fits 64 KiB, and measured draws allocate no heap. Candidate-specific nested frames reserve at least 1,440 B direct / 1,552 B clipped, exceeding the 1 KiB scratch screen before deeper callees.
- All **48 full RAM framebuffer dumps** match the external host oracle byte-for-byte, including four late rollback controls; all 240 sample rows match expected counts/checksums. Selected FrameOff still exceeds 50 ms. [Raw evidence, exact image identities and audit](evaluations/m4-coastline-representation-s3/README.md) are retained; no Sharp/whole-device result follows. Board left on the candidate-on measurement image after DONE.
- Workspace/render-feature/firmware host tests, formatting, image-gate unit tests and source/asset checks passed before flashing; both exact normal images gated again before flash. Capture audit and six negative-control tests pass. No further target run or tuning followed. Under 0056, stop general-renderer optimization and scope set-location/preparation/reuse, preserving the accepted appearance while separately agreeing memory, latency, zoom and invalidation contracts.

## 2026-10-24 UTC (handoff: fixed-observer scope for this version)
- User wants to preserve the accepted quadratic trial and target evidence; [0057](decisions/0057-fixed-observer-coastline-preparation-scope.md) accepts a fixed observer during use for this iteration while leaving globe scrolling/panning as a future possibility. Different-user location configuration, preparation latency/memory, zoom reuse and invalidation remain unselected; 0004 still describes the first firmware prototype.
- No new coastline implementation, target run, toolchain change, cache or full-device timing claim followed. Next session: scope set-location → prepare → reuse, without reopening the consumed 0056 experiment or losing the test-only measurement work.

## 2026-10-24 UTC (prepared coastline layer, S3 measurement, M4 review)
- [0058](decisions/0058-prepared-wide-coastline-slice.md)/[0059](decisions/0059-current-view-coastline-raster-cache.md): the wide view draws the accepted quadratic coastline from a heap-free fixed-observer `CoastLayer` with a cached current-view raster, behind a provisional `PREPARING MAP` frame; exact parity with the candidate. Host-only preparation trials preceded it.
- Approved [S3 measurement](evaluations/m4-coastline-prepared-target.md): cached coast 386–1,153 µs, zoom-step raster ≤21.2 ms, ~5 ms preparation, zero heap; outputs match host and on-target candidate checks. [0060](decisions/0060-defer-timing-to-physical-prototype.md) accepts this for now, defers timing work to the physical prototype and records button/knob control intent.
- Snapshot review led to [0061](decisions/0061-filled-arrows-id-backing-none-in-view.md): filled arrows, backed selected ID and diamond, `NONE IN VIEW`. User marked the remaining M4 items done for now. Next: M6 prototype scoping after soldering.

## 2026-10-25 UTC (Sharp physical bring-up, cache and selective-line diagnostic)
- Separately approved/gated pattern, static ISS, accelerated replay and profile images reached the #4694; user confirmed output and motion after the first replay looked static. Short S3 traces isolated ~115 ms in period drawing; opt-in exact-raster cache cut warm render to ~26 ms with host byte parity and physical visual confirmation.
- Host-only UTC/VCOM preflight and selective-line panel-memory oracle precede the separate approved/gated `sharp-lines` image. Its short UART capture shows ~5.4–8.8 ms selective transfers and ~81.9 ms periodic full update/render/transfer; user reported movement/reset/stale-row appearance looks good.
- These are 500 ms historical-fixture diagnostics, not live UTC tracking, 20 Hz, stack or sustained VCOM proof. Board remains on lines v1; M2 operating policy and M6 standalone device remain open. [Firmware guide](../firmware/README.md) owns image identities, commands and evidence limits.
- Wrap-up workspace check/tests, renderer no-default check, firmware host tests (default/replay/combined), formatting, saved lines-image gate/hash and changed-doc links pass. No flash or toolchain change during handoff.

## 2026-10-26 UTC (natural-speed historical fixture and command-side audit)
- Added host-tested full-refresh/failed-transfer scheduling policy (`firmware/src/device_timing.rs`) and opt-in natural-speed ISS fixture loop (`firmware/src/sharp_natural_main.rs`), keeping fixture time separate from trusted SNTP UTC. Separately approved/gated v1 flash and visual review looked stable; short/85/315-second UART captures crossed the 300-second fixture wrap and exposed startup and retained-refresh skipped deadlines.
- Opt-in `sharp-natural-audit` and `firmware/src/natural_audit.rs` count completed frames/commands, over-budget occupancy, issued VCOM phase alternation and full-transfer durations. Separately approved/gated v2 flash and ~115-second capture reported 2,260 frames, one startup over-50-ms frame, four skips (three startup, one refresh) and 14 retained full transfers at ~51.7 ms. User independently confirmed stable v2 appearance.
- [Firmware usage/evidence](evaluations/firmware-diagnostics.md#natural-speed-historical-diagnostic-flashed-short-uart-capture) records image/log hashes and limits. Neither fixture supplies trusted UTC, production controls/network, physical COM-edge verification or sustained 20 Hz; M2 operating policy and M6 remain open. No production crate/dependency adoption or frozen M2 refresh.
- Workspace check/tests, firmware host tests, formatting and exact offline image gate were run; wrap-up rerun details belong in [HANDOFF](HANDOFF.md#verification). Board remains on approved v2; raw UART logs and ELF/images are ignored local artifacts.

## 2026-10-26 UTC (UTC trust/loss, drift capture and live SNTP)
- Host preflights for cold boot, UTC loss and recovery ([0062](decisions/0062-no-trusted-time-display-preflight.md)) and a UTC trust gate with bounded holdover ([0063](decisions/0063-bounded-utc-holdover-direction.md)); pure SNTP reply screen and month-end leap boundary ([0064](decisions/0064-prototype-sntp-screen-and-leap-boundary.md)).
- Flashed a 3-hour UART drift capture: S3 timer ≈+1.2 ppm vs UTC (host-reference-limited); user accepted `D = 20 ppm`, `H = 3,600 s` ([0065](decisions/0065-prototype-drift-bound-and-holdover.md)).
- User approved an opt-in Wi-Fi/UDP stack and Cloudflare/NIST source ([0066](decisions/0066-prototype-live-sntp-stack-and-source.md)); a 1-hour live run accepted 59/59 replies (`U0` median 28 ms) with all consistency checks in bound. Board restored to v2; trust gate and radar not yet combined on target.

## 2026-10-26 UTC (first live-UTC radar, fixture-only)
- Under [0067](decisions/0067-opt-in-live-utc-iss-radar-scope.md), added host composition tests and a separate S3 image with a display/SPI owner and bounded SNTP-event channel; checked-in ISS elements only, no fetch or production cadence.
- With separate flash approval, gated the real-credential image and captured ~90 s: `NO FRAME` full send, two accepted syncs, nine retained-full logs, no failure marker. User saw an empty-sky notice, not a verified ISS marker/motion or COM edges; board remains on this image. [Evidence](evaluations/firmware-diagnostics.md#live-utc-iss-radar-candidate-flashed-bounded-uart-capture).
- Workspace check/tests, firmware host suites (6/55/53), formatting and exact target image gate passed; RWX warning remains. Credential-bearing ELF/image and raw UART log remain ignored local artifacts; no frozen M2 refresh.
- Next: explain the empty-sky scene headlessly with the aged fixture and recorded UTC before agreeing a fresh-element/visible-marker proof; no further flash without approval.

## 2026-10-27 UTC (dated ISS host proof and bounded live-UTC device diagnostic)
- Host preflight explains the original empty view (historical ISS ~−48.385° below horizon at captured UTC); dated CelesTrak OMM is separately pinned in `firmware/fixtures/`, with host-rendered selected/moving ISS at modelled UTC and no production freshness/fetch claim. [Methods and limits](evaluations/firmware-diagnostics.md#pinned-omm-live-utc-marker-diagnostic-flashed-no-visual-observation).
- Added a distinct opt-in image, keeping the original fixture-only image source intact. After explicit exact-image approval and MAC/gate checks, one credential-bearing image flashed; bounded UART captured ten accepted syncs and changed-line sends with no logged panic. The user **was not watching** the panel: no visible marker or motion was established.
- The almost-hour wait was not coordinated; user rejected another long wait. Do not schedule unattended visual trials or access hardware again without agreeing that the user is ready and obtaining any needed fresh approval. Board runs the dated diagnostic; expired model windows and aging elements cannot be reused as permission or accuracy evidence.
- Wrap-up workspace check/tests/fmt, firmware host tests (6/57/55)/fmt, dummy target release build and exact image gates passed; RWX warning persists. Detailed status/next step in [HANDOFF](HANDOFF.md); frozen M2 evidence unchanged.

## 2026-10-29 UTC (accepted host review; physical pass deferred)
- Four headless 5° wide frames from the pinned 2026-10-26 ISS OMM at the diagnostic's fixed observer showed one empty-horizon notice and a selected, moving marker at three historical UTCs; user accepted the host images. [Reproduction and limits](HANDOFF.md#this-session-host-only-2026-10-29).
- Host-only pass search on a separate, newly fetched 2026-10-28 OMM predicted a 2026-10-29 14:11–14:22 UTC fixed-site interval; minute snapshots showed an in-view marker. The user declined that window and deferred physical observation; no board access, capture or new approval.
- No production age/fetch policy, button behavior, or milestone completion was selected. Ignored `target/` inputs/PNGs are local only; no tracked code changes. Headless simulator/pass CLI runs succeeded; docs-only wrap-up checks recorded in HANDOFF, no workspace/firmware build or test rerun.

## 2026-10-30 UTC (user-observed ISS diagnostic pass)
- Fresh CelesTrak OMM and separately checked-in pinned OMM both predicted a ~03:25–03:34 UTC ISS horizon window for the configured fixed observer; 5° host snapshots showed in-view markers. Ignored `target/iss-next-pass/` is not committed evidence.
- User watched the already-running Sharp display on 2026-10-29 evening PDT: reported `NONE ABOVE THE HORIZON`, then ISS moving slowly through the frame, then marker exit and notice return. No board access, capture, reset or flash this session.
- This closes the missing user visual marker/motion observation for the diagnostic, not clock/image identity, actual-location accuracy, 20 Hz, long-run or COM-edge proof. M2/M6 remain open; BOOT-button cycling discussion is the next bounded step.
- Docs-only wrap-up checks and any limits are in [HANDOFF](HANDOFF.md#verification-and-remaining-risks); no Rust source, fixture, or production contract changed.

## 2026-10-30 UTC (BOOT selection and historical multi-marker target review)
- [0068](decisions/0068-boot-selection-gesture.md) records approved in-view-only cycling, one completed debounced press per event and no queued event across invalid frames; [`button_input`](../firmware/src/button_input.rs) is host-tested, with provisional active-low GPIO0/20 ms in opt-in firmware.
- Approved live-UTC BOOT diagnostic logged two user presses with valid UTC but no selected ISS. A separate fixed-historical 16-OMM diagnostic was exact-gated and flashed after separate approval; UART logged four in-view markers and selection `19548 → 21639 → 22314` on two presses. The user confirmed both changes on the Sharp panel ([usage/evidence](evaluations/firmware-diagnostics.md#historical-multi-marker-boot-cycle-diagnostic-flashed-short-uart-capture)).
- This is bounded physical control/visual evidence, not production debounce, short-press capture, COM-edge/latency, live-UTC multi-marker cycling or knob integration. Board currently runs the fixed-time diagnostic; no additional board access is approved.
- Workspace check/tests, focused firmware host tests, offline target build/gate and formatting passed during implementation; fresh wrap-up verification and limitations are in [HANDOFF](HANDOFF.md#verification). M2/M6 remain open and frozen M2 evidence unchanged.

## 2026-11-01 UTC (HTTPS element fetch: 0071 accepted, slices 1–2)
- Measured CelesTrak (TLS 1.2 only, RSA-2048, Sectigo chain; STATIONS 20 records) and the user accepted [0071](decisions/0071-https-element-fetch-first-slice.md): mbedtls-rs, STATIONS JSON, one request per boot, no retry.
- Slice 1: host-tested `firmware/src/element_fetch.rs` (request, bounded HTTP/1.0 parser, catalogue ingestion) with a pinned STATIONS fixture. Slice 2: build-only `live-fetch` TLS image; it builds on current pins with the prebuilt MbedTLS and passes the offline gate, and was not flashed ([firmware diagnostics](evaluations/firmware-diagnostics.md#https-element-fetch-slice-2-build-only-tls-image-not-flashed)).
- Found that certificate date checks need MbedTLS's wall-clock hook, which forces a clang/cmake/ninja build (toolchain change). The user's decision is pending; see [HANDOFF](HANDOFF.md).

## 2026-10-31 PDT (catch-up, appended 2026-11-01: devbox move and BOOT interrupt capture)
- Development moved to devbox (Linux); [0069](decisions/0069-flash-without-per-flash-approval.md) drops per-flash approval while keeping port/MAC checks, offline image gates and frozen M2 isolation. Devbox builds are not byte-identical to recorded Mac hashes; a devbox `sharp-boot-cycle` flash on `/dev/ttyUSB0` booted cleanly ([evidence](evaluations/firmware-diagnostics.md#historical-multi-marker-boot-cycle-diagnostic-flashed-short-uart-capture)).
- A [sampling-gap review](evaluations/boot-sampling-gaps.md) showed blocking render/SPI sets the minimum registered press; [0070](decisions/0070-boot-input-capture-independent-of-render.md) accepts a 5 ms timer-interrupt capture, implemented in `firmware/src/boot_capture.rs` for `sharp-boot-capture` (TIMG0) and `live-utc-boot` (TIMG1).
- User tap sessions: 23 presses each advanced selection on the historical image (user saw every change); 44 presses logged on live UTC with no ISS in view (capture evidence only), with one ~34 ms gap during Wi-Fi association.
- Recorded here late because those sessions committed without a PROGRESS entry; per-commit verification lives in the commits and firmware README, not rerun.

## 2026-11-01 UTC (documentation cleanup)
- Shortened the default reading path (HANDOFF+PLAN+DESIGN 1,122 → ~590 lines): PLAN status/M3/M4 coastline/M6 narratives condensed with links; DESIGN's repeated acceptance history trimmed.
- Moved DESIGN's mock provenance verbatim to [mockups/glyph-and-notice-references.md](mockups/glyph-and-notice-references.md), keeping DESIGN anchors so decision links resolve; moved devbox flash hashes from HANDOFF to the firmware README.
- User clarified knob hardware is in roadmap scope (PLAN Boundaries updated, matching 0060). Docs-only: link/anchor script and `git diff --check` clean; no Rust checks rerun.

## 2026-11-01 UTC (outcome-sized work items)
- Accepted [0072](decisions/0072-outcome-sized-work-items.md) at the user's request: work is taken on as independently verifiable work items, not session-sized slices; the agent keeps its plan and state in `docs/work/<slug>.md` and continues until verified or genuinely blocked.
- Added `.pi/prompts/work.md` (execution, stop conditions, promotion on completion); adjusted AGENTS.md, next/handoff/docs-cleanup prompts and one PLAN line; 0030 annotated as extended. No roadmap, milestone or code change.
- Docs-only: `git diff --check` and local link check clean; no Rust checks rerun.

## 2026-11-01 UTC (on-board HTTPS element fetch, 0071 slices 1–3 complete)
- User chose to run the fetch diagnostic without certificate date checks ([0073](decisions/0073-diagnostic-fetch-without-certificate-dates.md)); revisit before fetched data reaches the radar.
- One `live-fetch` boot on `/dev/ttyUSB0`: TLS 1.2 verified, 1.76 s handshake, HTTP 200, 20/20 STATIONS records ingested, heap peak 113,704 B ([evidence](evaluations/firmware-diagnostics.md#https-element-fetch-on-the-board-flashed-one-boot-uart-capture)). CelesTrak closes with a TCP reset; Content-Length establishes completeness.
- First work item run under 0072: decision, build, gate, flash, capture and recording in one pass. Firmware `element-fetch` host suite passed (32).

## 2026-11-01 UTC (live-UTC radar on fetched elements)
- Completed the 0071 slice 4 work item under [0074](decisions/0074-live-utc-radar-on-fetched-elements.md): app awaiting-catalogue state, `NO DATA` notice, Rust TLS 1.2 certificate-date check (`firmware/src/tls_dates.rs`) and the opt-in `live-fetch-radar` image.
- Board: two boots fetched STATIONS with all served certificates in date (heap peak ~111 KiB of 160 KiB, display stall ~450 ms during TLS); the user saw the CSS complex move through the predicted 16:57–17:07 UTC window and cycled all five IDs twice with BOOT.
- Verified: workspace check/tests (321), fmt, firmware host `element-fetch` (38), image build, clippy and offline gate. Not covered: failure paths, refresh, repeated runs, real location.

## 2026-11-02 UTC (fetched elements refresh and age out, 0075)
- Decision 0075: 8-hour STATIONS refresh (≥2 h), retries only before the GET (5/15/30/60 min), interval wait after it or on verification failure; `OLD DATA` after 24 h, unload after 7 days; selection kept across loads; home site from ignored `firmware/.site.env`; no persistence yet.
- App `Freshness`/`load_fetched_catalogue`, render `OLD DATA`, firmware `element_refresh` and `site` modules, and the reworked `live-fetch-radar` image (reused TLS/buffers, schedule, outcome classes, `heap_now`).
- Verified: workspace check/tests (325), firmware host suites, gate per build; on board at 2-hour refresh, seven refreshes over two runs (15 h) all succeeded with flat live heap; the user saw the CSS pass and BOOT cycling on refreshed data. Board left on the 8-hour build.

## 2026-11-03 UTC (0075 failure paths on the board)
- Opt-in `live-fetch-faults` build (`firmware/src/fault_plan.rs`, 6 host tests): build-time per-attempt DNS/TCP/handshake/verification faults at their real stages, plus `OLD DATA`, expiry and Wi-Fi-drop overrides; the default image is unchanged.
- Board, two runs (2026-11-02 18:15–23:05, 2026-11-03 00:42–03:02 UTC; four GETs, all 200): every injected fault produced its 0075 class and schedule; the catalogue kept tracking; `OLD DATA` rose and a load cleared it; expiry unloaded to `NO DATA`; a 10-min Wi-Fi drop recovered without reboot. Fixed a spurious `stale=` log on SNTP renewal (panel unaffected).
- Not shown on the board: post-GET failures, repeated-handshake rule, reload after expiry (host-tested). Board restored to the 8-hour home-site build.

## 2026-11-03 UTC (device application build, 0076)
- Decision 0076: `--features device` (`overhead-s3-device`) is the device app; its runtime moved from `live_fetch_radar_main.rs` to the shared target-only `firmware/src/live_radar.rs`, so the app and the `live-fetch-radar`/`live-fetch-faults` diagnostics differ only in log level (app: event log only). Halts on panic, never self-reboots; the fault plan cannot reach it.
- Verified: workspace check/tests (325), firmware host suites (19/53/70/60), fmt, clippy unchanged (6), dummy builds of all three images, gate per flashed build. On board (home site, 2-hour test refresh): boot to tracking in 14 s, a refresh at 2 h, 20/20 records each time, only event lines; the user saw the radar, 67688 and the glyph strip (one object in view, so BOOT had nothing to cycle).
- Board left on the 8-hour app build.

## 2026-11-03 (M2 operating budget: visual group, staggered tracking, visibility glyph)
- Device fetches CelesTrak `visual` (156 objects) into PSRAM with ≤128 KiB bodies and a 256-object limit; the selected object updates every frame, the rest within 1 s; device pass prediction deferred (0077). M2 closed.
- The category slot now shows naked-eye visibility (eye / Earth's shadow / daylight) from a new Sun model and cylindrical shadow (0078); user accepted the enlarged icons "for now".
- Board: three fetches 156/156, live heap identical after each load, staggered updates median 20 ms / p99 32 ms, all objects within 932 ms; board left on the 8-hour app. SNTP renewals still force a complete ~175 ms update (follow-up agreed).
- Workspace check/tests (337), fmt, firmware host tests per feature, dummy builds of four images, gate on flashed builds.

## 2026-11-03 (small SNTP resyncs keep tracking, 0063 note)
- A renewal within 100 ms of the old anchor's projected UTC now keeps samples and selection (`Resynced { step_us }`); first anchors, larger jumps and renewals after expiry still clear. Staggered updates accept small backward steps.
- Board (`live-fetch-radar`, 40 min): 35 renewals all `Resynced` (−25.5…+14.2 ms); no update window over 31 ms after the first load, where each renewal used to cost 173–181 ms. Board left on the 8-hour app.
- Workspace check/tests (338), fmt, firmware host tests per feature, gate on both flashed builds.

## 2026-11-03 (knob zoom on the device, 0060 note)
- Wired a 24-detent encoder directly (A→IO4, C→GND, B→IO5, switch→IO6; internal pull-ups, no caps); a `knob-test` PCNT image measured 4 counts per detent with no lost counts.
- Device runtime decodes the knob in hardware (PCNT) and zooms √1.2 per detent, clockwise in (`firmware/src/knob.rs`, `RadarApp::zoom_detents`); BOOT cycling unchanged. User judged the feel good on the board; board left on the device app with the knob.
- Workspace check/tests (338), fmt, firmware host tests per feature, gate on all three flashed builds.

## 2026-11-05 (24-hour soak, M6 extended operation)
- Added host-tested per-cause frame-cadence telemetry (`firmware/src/frame_stats.rs`; `FRAME_WINDOW`/`FRAME_BOOT` on `live-fetch-radar` V5).
- 24-hour board soak: 1.72 M frames, 0.67% skipped deadlines (idle: 1), boot + 3 refreshes 156/156, 1,345 SNTP observations, live heap flat, no panic or Wi-Fi drop; user feel pass good.
- User accepted selection (~165 ms), knob (~86 ms) and occasional SNTP frame hitches as limits (0060 note); M6 extended-operation box checked.
- Verified: workspace check, firmware host tests (30/66/82/72), release builds, image gate on both flashed images; board left on the 8-hour device app.

## 2026-11-05/06 (element persistence, 0079)
- Decision 0079 (accepted): the fetched body and fetch UTC persist in a two-slot `elements` partition; boot loads the newest valid slot, a copy younger than the interval defers the fetch; saves step one sector at a time after a 2 s settle; esp-storage (already locked).
- `element_store.rs` (13 host tests incl. every interrupted-save point), `Schedule::resume_stored`, `Cause::Store`, `partitions.csv`; runtime load/save in `live_radar.rs`.
- Board: erased/reset/refresh/corrupt-slot/reset runs on `live-fetch-radar`, then the device app (8-hour refresh saved seq 4; user reset came back without a request). Store gap ≤18.6 ms, heap flat.
- Open: the device app was found at `NO FRAME` once, unobserved; a 12-hour capture is running.

## 2026-11-06/07 (SNTP KoD recovery, 0080)
- Decision 0080 (accepted): KoD backs off per server (`RATE` doubles to 1 h and replies halve it; `DENY`/`RSTR` blocks 24 h), fallback to the other server allowed; fetches run on uptime, dated by the newest observation still trusted under 0065. Replaces 0067's stop-until-reboot.
- `firmware/src/sntp_policy.rs`, `UtcTrustPreflight::projection_trusted`, `FAULT_KOD`/`FAULT_KOD_BLOCK_MIN` in `fault_plan.rs`; network loop rewired in `live_radar.rs`.
- Board (5 h fault build): RATE back-off 128→2048 s, DENY blocks and re-blocks, two refreshes with no server answering (observations 1,280 s and 2,560 s old), `NO FRAME` at holdover lapse and recovery without reboot; heap flat. Found: NIST replies mostly fail the VN=4 screen (39/44).
- Verified: workspace check, firmware host tests (37/88/90/80), fmt, clippy (pre-existing only), release builds and gate; device app reflashed (stored copy, no request).

## 2026-11-07 (NIST SNTP fallback, 0081/0082)
- Decision 0081: the reply screen accepts VN 3 as well as 4 (NIST answers VN=3), so the NIST fallback renews UTC. Decision 0082: while an anchor is trusted, a looser in-budget reply is `NoRenewal`; fetch dating uses the same rule (`UtcTrustPreflight::tighter`).
- Board run 1 (0081 only) found a 99.9 ms NIST reply replacing a 23.9 ms anchor and a 60 s `NO FRAME`, hence 0082. Run 2 (both, Cloudflare `DENY`ed ~3 h): 174 NIST observations, 0 rejected, 92 kept anchors, no `NO FRAME`, refresh dated by NIST, heap flat. Device app reflashed (boot fetch, saved `seq=9`).
- Verified: workspace check, firmware host tests (37/88/93/83), fmt, release builds and gate on the three flashed images; clippy and workspace tests not rerun (firmware-only).

## 2026-11-07 (giftable-device proposal, docs only)
- Gifting makes signed OTA updates with rollback a core requirement. [docs/giftable-device-proposal.md](giftable-device-proposal.md) proposes the fixed foundations (flash layout, settings store, ed25519-signed manifests, custom rollback bootloader, health check), a phone setup page served by the device (no app), and a new M7.
- Found: the pinned `esp-bootloader-esp-idf` has OTA slot states; espflash's bundled S3 bootloader has no rollback; `esp-radio` supports access-point and combined access-point/station mode; Pages and raw GitHub both serve over TLS 1.2 with no redirects.
- Hosting agreed (`overhead.wesklein.com`, raw fallback); the rest awaited user review in the work file (deleted on completion, 2026-11-08). No code; no Rust checks rerun.

## 2026-11-08 (giftable-device foundations accepted, BLE spike)
- User weighed the conventional options (wired/browser/UF2 flashing, captive portal, phone app); with all recipients on iPhones, setup moved to an iOS app over BLE while updates stay device-pulled. Proposal accepted as decisions [0083](decisions/0083-flash-layout-for-updatable-devices.md)–[0087](decisions/0087-ios-setup-app-over-ble.md); 0004 superseded; notes on 0002/0075/0076; PLAN M7 added; DESIGN updated.
- BLE spike (`ble-spike` feature, `firmware/src/ble_spike.rs`, [evidence](evaluations/firmware-diagnostics.md#ble-coexistence-spike)): BLE needs ~33 KB statics + 35 KB heap; fits with the unused `dram2` region as a second internal heap; internal free ≥116 KB through a TLS fetch; an iPhone connected, wrote and read; frames, radar and knob unaffected (user).
- Verified: workspace check, firmware host tests (37), `ble-spike` and `device` release builds with gate passing, both flashed; board back on the device app (stored copy, no request).

## 2026-11-08 (M7 item 1: signed OTA with rollback)
- Implemented 0083–0086: `update/` manifests (ed25519-dalek 3.0.0), `overhead-release`, IDF v6.1 rollback bootloader (rootless Docker), OTA table, own `otadata` writer, settings record (format 2 with Wi-Fi/site; `dev-settings` for local builds, pulled in from item 2 with the user's agreement), health check, RWDT, reset on panic, streamed install with `UPDATING n%`.
- Board: update 1→2 and all six brick drills (panic, hang, no manifest, bad signature, cut download, user power cut) left it working; release 9 rolled back on a real TLS 1.3 certificate-date defect, fixed by capping OTA TLS at 1.2; user-signed release 12 installed itself from `beta` on raw GitHub. User key 1 backed up in 1Password.
- Verified: workspace check/tests (347), firmware host tests (37/107/93), fmt, new-crate clippy, gated builds; [evidence](../firmware/README.md#signed-ota-and-rollback-00830086).

## 2026-11-09 (M7 item 2, firmware half: BLE setup service)
- Implemented 0087's device side: `setup/` (`overhead-setup`, versioned framed protocol with byte vectors), setup window as a separate boot mode (`firmware/src/setup_mode.rs`, `setup_policy.rs`), passkey pairing (trouble-host `security`, no bonds), scan cache, tested join, factory reset, info page, render setup screens, `overhead-setup-client` (BlueZ) on devbox; BLE spike removed; static heap 128 → 96 KiB for pairing's stack. Contract: [0087 note](decisions/0087-ios-setup-app-over-ble.md#note--2026-11-09-setup-protocol-and-firmware), [0084 note](decisions/0084-settings-store.md#note--2026-11-09-no-bonds-setup-writes-format-2).
- Board ([evidence](../firmware/README.md#ble-setup-service-0087)): setup from empty settings, wrong passphrase, join timeout, 3 s/10 s holds and info page (user), nRF Connect on the user's iPhone (re-pair after factory reset needs no "Forget"); user-signed release 13 installed from `overhead.wesklein.com` with BLE-saved settings intact. Found: devbox's AX200 needed antennas; iOS caches an unbonded GATT table; logs printed the SSID (fixed).
- Verified: workspace check/tests (361), firmware host tests (37/114/93), fmt, clippy on `overhead-setup`/`overhead-tools`; gated builds of runs 1–8 and release 13.

## 2026-11-10 (M7 iOS setup app)
- Added `ios/`: `OverheadSetupKit` (Swift mirror of `setup/`, tested against its byte vectors; CoreBluetooth session with retries and Testing-loss recovery) and a SwiftUI app; TestFlight 0.1.0 (1) as "Overhead Setup".
- The user set the board up only through the app (pairing, wrong-passphrase report, `Saved`, tracking).
- User-signed release 14 on `beta` installed at the next 8 h refresh and went `VALID` on the app-saved settings; PLAN M7 item 3 checked off, 0087 app note added.
- Verified: `swift test` (7), simulator build, archive/upload, release-14 image gate; app reconnect during `Testing` untested on hardware.

## 2026-11-11/14 (M7 soak and release path)
- 72 h devbox UART soak of the board on iOS-app-saved settings: 9 refreshes on time, no `NO FRAME`, no unexpected reset.
- Release 15 (`0.1.15`, same firmware as 14) built on devbox, user-signed for `beta` and `stable`; first `stable` manifest on `pages` (`71303d8`). Installed over the air ~29 h into the soak, `VALID` at 13 s, settings intact.
- Release and recovery checklist in the firmware README; USB recovery flash of release 15 tried on the board after the soak (settings and channel kept). 0085 note on one image for both channels.

## 2026-11-13/14 (M6 closed: device inputs)
- [0088](decisions/0088-selection-button-and-captured-knob-switch.md): satellites cycle with a button on IO7 (gift units don't expose BOOT); the knob switch keeps setup/factory reset and its info-page press is now interrupt-captured like selection.
- User tap sessions on the board: IO7 cycled selection; a knob press during a 479 ms refresh stall was applied when the display resumed. Host tests 38, workspace tests 361.
- PLAN M6 boxes ticked; gift-unit build and check sheet written in the firmware README (not yet exercised).

## 2026-11-16 (setup app: test the password before saving)
- User request: tapping a network opens a password sheet that closes only once the Overhead joined. Setup protocol 2 adds `TestWifi`/`TestResult`, `ConfigureResult::Joined` and `Info.last_test` ([0087 note](decisions/0087-ios-setup-app-over-ble.md#note--2026-11-16-protocol-2-tests-a-password-before-saving)); firmware, setup client, Swift kit and app updated; version 1 devices fall back to the check at Save.
- Verified: workspace 363 tests, firmware host 38, `swift test` 9; dev image `0.1.15-wifitest` gated and flashed on the Mac; on the user's iPhone wrong passwords were refused, the right one joined, Save saved and the board tracked.

## 2026-11-22 (M8 item 1: full-width radar frame)
- Decision 0089 and PLAN M8: the radar lab's Favourite C replaces the strip design; M8 goes before M7's remaining gift readiness, release 16 waits for it.
- Implemented on `main`: `render/src/wide.rs` (pills, octagons, below-horizon diamonds with Earth occlusion, pulsing ring restarting per selection, haloed arrows, scale ruler), shading baked into the 400 px coast raster; strip/glyph/label code and the `sharp-profile`/`sharp-cache` diagnostics removed.
- Verified: workspace 332 tests, clippy clean, firmware host tests (default 38, `device` 172, `sharp-replay` 85, `coast-representation-on` 43), device image gated and flashed; the user accepted `0.1.15-m8b` on the panel.

## 2026-11-22/23 (M8 item 2: trails and selected orbit)
- `overhead_app::motion::Motion` (host-owned presentation state): four-step lens-scaled trails from the app's own samples and the selected one-period orbit (4 propagations a frame on the device); `render::draw_with_motion`; the simulator warms up 30 min of history.
- Measured on the S3: item 1's frame had dropped to 14 Hz (11 Hz with motion); byte-wide fills, cached occlusion and camera points, span halos and f32 line math restored 20 Hz (idle p50 41, p99.9 51 ms). Selection frames 93–98 ms, knob frames 159–163 ms; heap 504 KB, mostly PSRAM.
- Verified: workspace 343 tests, clippy clean, firmware host tests (default 38, `device` 173, `sharp-replay` 86, `coast-representation-on` 44), snapshots pixel-identical across the optimisations; the user accepted diagnostic `0.1.15-m8c-diag5` at the panel (10 presses, knob turns); device image `0.1.15-m8c` gated, flashed, booted `Valid`.

## 2026-11-23 (docs audit and cleanup)
- Audited the docs against code, builds and tests; fixed drift left by 0089 (period cache, glyph transitions, category slot and icons), a stale `test-wifi` claim, the hard-coded Mac port and the superseded 0004 location note.
- Moved the M2–M6 per-image diagnostics and the BLE spike from `firmware/README.md` (2,494 → ~960 lines) to `docs/evaluations/firmware-diagnostics.md`, rewriting links in decisions, proposals and PROGRESS (links only); summarized PLAN's finished milestones (449 → 284 lines); deleted two unlinked superseded docs.
- Verified: whitespace and local links/anchors (4 old HANDOFF anchors in PROGRESS remain broken), hash-pinned frozen docs untouched; docs only, no Rust rerun after edits.

## 2026-11-23 (release 16: M8 complete)
- Release 16 (`0.1.16`: 0088, setup protocol 2, 0089 with trails/orbit, the 2026-11-23 review fixes) built on devbox at `4af1896` and gated; the first image with the `overhead-build:` marker, signed by the marker-checking `sign` on the user's Mac for `beta` and `stable`; `pages` `8b83ddc`.
- The user's board installed it over the air at its 17:54 UTC refresh, from dev image `0.1.15-m8c`: build 16 in `ota_1`, `Valid`, `beta`. PLAN M8 checked off; M7 gift readiness resumes.
- Verified: `verify` on devbox for the signed output and for the live manifests and image; info page and a reset capture on the board. Not captured: the install's own log lines (`mac.sh read` garbled at 9600 baud: the gate's separate `stty`/`cat` opens, fixed in the gate the same day and checked with clean knob-press lines; the Mac dock didn't enumerate the board, direct USB did; both in the firmware README). No code changed, so no Rust checks rerun.

## 2026-11-29/30 (iOS app on-phone rounds; 0092 setup link fixes)
- iOS app: wesklein.com look, welcome and finish pages, cards, remembered set-up Overheads, pairing/back/cancel and refresh fixes from the user's on-phone rounds (`4d50593`, `9f5263d`, `f5f0efe`); TestFlight 0.1.0 (2) `a7410f3`.
- Firmware [0092](decisions/0092-setup-drops-failed-pairings-and-rescans-from-cache.md) (`ccbf1d2`): disconnect on `PairingFailed`; a connected phone's `Scan` is answered from the last good list.
- Verified: workspace 346 tests, firmware host tests (default 40, `device` 181), device build gated; USB-flashed to the board as build 16 `0.1.16-setup` (no `dev-settings`, `beta`, booted `Valid`, Wi-Fi joined); the user confirmed on the iPhone that Cancel returns to the list within a second or two and "Scan again" after > 2 min keeps the link. Release 17 must use build ≥ 17.
- 2026-11-30: app reconnect wait after a link loss 60 s → 80 s (device worst case ~53 s; `3032be3`, [0087 note](decisions/0087-ios-setup-app-over-ble.md#note--2026-11-30-reconnect-wait-80-s)); `swift test` 16 pass, Simulator build; TestFlight 0.1.0 (3) uploaded (`be1fe6f`). `ios/ExportOptions.plist` now in the repo (`16f7907`). Not yet tried on the board: a link loss mid-test.
