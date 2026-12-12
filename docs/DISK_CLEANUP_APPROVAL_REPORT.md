# Frostbound Controlled Disk Cleanup: Approval Report

**Tahap:** `AUDIT → LAPORAN`; belum ada pembersihan.  
**Mode:** read-only scan + pembuatan laporan baru ini saja.  
**Tanggal:** 2026-12-12  
**Project:** `/data/home/projects/frostbound-3d`  
**Branch:** `feature/world-10km2`  
**Baseline:** `a0c4e6e`  
**Agents created + preserved:** four Frostbound project-local agents.  
**Worktree:** none created; disk insufficient.  
**Source implementation:** not allowed / no changes.

## 1. Kondisi disk sebelum pembersihan

Actual `df` read-only at reporting time:

```text
df -h /data:
/dev/vdb  size=20G  used=20G  avail=216M  use=99%

df -B1 /data:
total=20,957,446,144 bytes
used=20,714,557,440 bytes
available=226,111,488 bytes        (~215.64 MiB)
available_inodes=1,150,832
inodes_total=1,310,720
inodes_used=159,888
inodes_use=13%
```

**Bytes, not inodes, are blocker.** `/data` mounted on `/dev/vdb`, ext4. No upgrade available.  
Earlier checkpoint ~216 MiB; current ~215.64 MiB. Current working tree before this report contained only `?? .opencode/`, no tracked changes.  
No APK/AAB, source ZIP, backup, checksum, screenshot, test evidence, `.git`, `.godot`, `android/build`, `exports`, OpenCode DB, config, `/tmp`, `Sandyakala`, or other user file was changed.

## 2. Kandidat rencana, klasifikasi, evidence, recommendation

### `SAFE`: tidak ada

No unconditional `SAFE TO CLEAN` candidate proven under all read-only checks. **No cleanup performed.**

### `PROTECTED`, wajib tidak dihapus

Full `/data` + `/tmp`, `/tmp/opencode-v2`, `/data/swapfile`, active swap + used swap; OpenCode runtime + `opencode.db` + session + snapshot + `.cache/opencode`; OpenCode binaries incl. `.opencode`, `.local/opencode2`, `.local/bin`, `.opencode/bin`, package-managed variants + matching inodes + matching checksums; `.git`, `.godot`, `android/build`, `exports`, repo `.opencode`; Frostbound source + scene + assets + tests + docs + `main.gd`, `project.godot`, `export_presets.cfg`, `extensions/`, `Cargo.lock`, `.so`, `.gdextension`; `projects`, other repositories + Sandyakala + Blender + other products + shared caches; `.config`, `.ssh`, `.gnupg`, API key, token, password, credential, secret, `.env`, provider/MCP/model config; backup + backups + `base53`, `v54-backup`, `frostbound-v5.4-pre-world10km-backup`, `/tmp/frostbound-pre-rust`, `Frostbound3D-source-v5.2.zip`, `Frostbound3D-source-v5.3.zip`, `Frostbound3D-source-v5.4.zip`, `Frostbound3D-v5.2.apk`, `Frostbound3D-v5.3.apk`, `Frostbound3D-v5.4.apk`, `Frostbound3D-v5.4.apk`, `.idsig`, `.signed`, `.aligned`, `.unsigned`, `.bak`, `.disabled`, `.tmp`, `.part`, source ZIP, AAB, checksum `SHA256SUMS`, screenshot + `docs/V54_EVIDENCE`, `docs/RUST_EVIDENCE`, `Frostbound3D-v5.4-screenshots`, `docs/WORLD10KM2_*`, `docs/V54_*`, release outputs `/data/workspace`, `/data/workspace/Frostbound3D-v5.4-out`; Frostbound `screenshots-v*`, `/data/home/Sandyakala.apk`, `Sandyakala.exe`, `Sandyakala.pck`, Godot templates, Godot `.so`, Android SDK + JDK17 + NDK + Gradle wrapper + caches *until separately proven*; matching checksum **doesn't make a file unnecessary**.

### `UNKNOWN`, bukti belum cukup

`/data/tmp/opencode/videnv`, `elfcheck`, `mine`, `refs`, `crops*`, `cand`, `mockprev`, `asset-preview`, `frostbound-previews`, `permafrost-ref-images`, `backup-r22-src`, `backup-r23-src`, `backup-c59-src`, `backup-trees`, `craft-capture-*`, `craft-strings`, `shane_test.glb`, `hey-tree.json`, `chars_tree.json`, `kenney-*`, `kenney_*`, `base53`, `uploads`, `.cache` unnamed, `.local` unnamed, `.tmp/opencode`, `.tmp` etc. **No age/name-only inference.** `/tmp` wasn't modified or recursively cleaned. No claim all other `/data` entries safe.

### `CONDITIONAL`, kandidat berikutnya perlu persetujuan eksplisit, satu per satu

Prior conditional findings aren't reclassified as `SAFE`. This report **selects only one candidate** for current approval; others, e.g. Gradle `transforms-3`, `jars-9`, `modules-2`, `wrapper`, Cargo registry/git, pip `.npm`, shader, `__pycache__`, OpenCode snapshot, Godot templates, are **not included in recoverable totals or authorized**. A prior `CONDITIONAL` scan isn't approval.

## 3. Candidate selected for explicit approval: `CONDITIONAL`, not `SAFE`

| Field | Evidence measured read-only |
|---|---|
| **Candidate classification** | `CONDITIONAL`; no `SAFE` claim |
| **Full path** | `/data/home/.cache/pip/http-v2/4/d/2/3/3/4d2337f1fe54bba747833137f440633d69873953fc9ce65e22c898bd.body` |
| **Actual apparent size** | `67,998,765 bytes` = **64.849 MiB** |
| **Actual allocated size** | `68,005,888 bytes` = **64.855 MiB** (`st_blocks * 512`); reported separately from apparent size |
| **Sidecar** | Adjacent pip cache metadata `...4d2337...bd`, `1,256 bytes`, regular, not symlink; not included in recoverable estimate |
| **Type** | Pip HTTP cache response body; **valid ZIP wheel**, `ZipFile.testzip() == None`; `METADATA`, `WHEEL`, `RECORD`/dist-info + `imageio_ffmpeg` payload |
| **Package** | `imageio-ffmpeg`, version `0.8.2`, from read-only wheel `METADATA`; no reliance on filename alone |
| **Contained artifact** | `imageio_ffmpeg/binaries/ffmpeg-linux-x86_64-v9.0.2`, embedded FFmpeg; `imageio_ffmpeg` package files + `.dist-info` |
| **`.body` SHA-256** | `4749aa8d7c46c0c194373e97d0dba0b8cee66cd1c4fcea84a91ac37d46f79dc1` |
| **Embedded FFmpeg SHA-256** | `0d709a0bed1a43f24cd2c420878c63afea4580671b6949ad19ed124572f3bc3d` |
| **Valid copy evidence** | The `.body` itself contains valid wheel + valid embedded FFmpeg. **Matching installed copy verified**: `/data/tmp/opencode/videnv/lib/python3.13/site-packages/imageio_ffmpeg/binaries/ffmpeg-linux-x86_64-v9.0.2`, size `172,692,552`, SHA-256 **matches** embedded wheel binary exactly. No extraction was performed. Frostbound repo doesn't need this cache; no Frostbound source reference. |
| **Owner + shared scope** | `user:user`, mode `0664`; parent `/data/home/.cache/pip`, not itself symlink/mount; shared per-user pip HTTP cache, **not Frostbound-specific**; cannot exclude other project/session offline use or other user/future process. No `.body` hardlink (`nlink=1`); no symlink in parents; no mount at file; realpath unchanged; path not `/tmp` target; `/data` ancestor mount doesn't change file identity. |
| **Modification time** | `2026-12-11T10:58:19.225463Z`; directory mtime `2026-12-11T10:58:18.980327Z`; **mtime alone not treated as unneeded**. |
| **Active process evidence** | `fuser -v <file>` no user; read-only `/proc` scan `cmdline`, `cwd`, `fd`, `maps`, excluding self + parent, **no hits**; no active `pip`, `python`, `Godot`, `Gradle`, `Cargo`, `OpenCode`, or other process references file; active Python + OpenCode processes don't reference it. Active check is point-in-time, not guarantee after report. |
| **Open FD / maps** | No open FD; not memory-mapped; no process `cwd` inside; no matching `argv`. |
| **Cache type + rebuild** | Pip cache `http-v2` **downloaded wheel**, not locally built wheel; `pip cache list` reports no locally built wheels. Source distribution not needed for this cache body. `imageio-ffmpeg==0.8.2` can recreate cache body by re-download; pip can revalidate/re-download if removed; no `pip cache clean`, `pip cache prune`, or `pip cache remove`. |
| **Internet required?** | **Conditional.** Existing installed apps don't need pip cache; reinstall/new environment or cache miss requires internet or another local wheel/cache + exact package. **Internet availability not verified for `imageio-ffmpeg`.** No test download performed. |
| **Runtime effect** | None on currently running apps or matching installed copy; pip **cache miss** on next install/reinstall. Frostbound unaffected. Other projects must check offline rebuild + pinned version + private packages + output + shared cache + no active install. |
| **Recoverable space estimate** | Conditional **68,005,888 bytes (~64.85 MiB; 64.849 MiB apparent)** on `/data`, *if* body removed separately and no sidecar/shared/hardlink adjustment; **actual `df` delta must be rechecked**, no extent/metadata/shared-content guarantee. Do **not** add sidecar + other caches. |
| **Risk** | Lose offline re-download acceleration; require internet or separate wheel; pip cache revalidation/re-download; possible cache-format stale sidecar recovery; shared project/session offline rebuild; no proof no future/other-user process; sidecar retained doesn't guarantee cache reuse; cannot remove just because checksum duplicate or old mtime. |
| **Safer action** | Keep. If explicitly approved later, remove **only this `.body`, not parent `.cache/pip`, not sidecar**, after all prerequisites in Tahap4 are rechecked. **Not authorized now.** |
| **Frostbound impact** | `NOT SAFE` to claim test; Frostbound currently doesn't depend on pip cache; Frostbound release/source/output/artifacts protected; no current Frostbound test requires `imageio-ffmpeg`. Frostbound test suites aren't run. |
| **Other project impact** | `videnv`, other Python video work can run installed app; **offline reinstall/rebuild + re-download scenario remains**. No Sandyakala + other project source/cache output removal. |

**Other pip cache contents:** total `.cache/pip` ~65.33 MiB apparent, but only candidate evaluated here; no `.cache/pip` whole-folder clean.  
**Checksum matching:** none used as sole basis; valid cache + valid installed + valid embedded copy verified. Conditional classification remains because offline + shared + rebuild + ownership + active/future use can't be ruled out.

## 4. Rekomendasi urutan pembersihan

No `SAFE` cleanup. If and only if user later explicitly approves **this exact `.body`, this exact measured size `67,998,765 apparent / 68,005,888 allocated`, this exact SHA-256 `4749aa8d…d46f79dc1`, conditions**, order:

1. Repeat `df -h`, `df -i`, exact `stat` apparent + `st_blocks`, mtime, size, SHA-256, type + `ZipFile.testzip`, nlink, symlink + realpath + mount + parent.
2. Confirm path still equals `/data/home/.cache/pip/http-v2/4/d/2/3/3/4d2337f1fe54bba747833137f440633d69873953fc9ce65e22c898bd.body`, no rename/move/replacement; sidecar unchanged + no hardlink; no protected path.
3. Confirm no active `pip`, Python installer, other process references; verify no active FD/map/cwd; verify ownership + no other session + shared + Frostbound + other project use.
4. Confirm **offline restriction released**, or matching `imageio-ffmpeg==0.8.2` wheel + cache retained elsewhere + internet re-download + no private packages; confirm `videnv` matching installed copy + no output reliance; confirm no test evidence change.
5. Confirm no `SOURCE`, backup, release, `.cache/pip` parent, sidecar, `.npm`, `/tmp`, `.git`, `.godot`, `android`, `exports`, OpenCode changes.
6. Display **exact operation** `remove only this one .body`, not `pip cache`, not parent `.cache/pip`, not sidecar; show `df` baseline + estimated `68,005,888 bytes`, `df` inode baseline + note one inode freed only when no hardlink.
7. **Wait explicit final per-path approval.** No previous approval + this report + `CONDITIONAL` + `Hapus file yang tidak berguna` counts.

No other `CONDITIONAL` candidate proceeds in parallel. No batch + no mass cleaning. Frostbound + other projects + offline + shared users checked per this candidate only.

## 5. Estimasi ruang + simulasi kapasitas

```text
CURRENT_AVAILABLE_BYTES       226,111,488     (~215.64 MiB)
CURRENT_AVAILABLE_INODES      1,150,832

CANDIDATE_APPARENT_BYTES       67,998,765      (~64.849 MiB)
CANDIDATE_ALLOCATED_BYTES      68,005,888      (~64.855 MiB)
CANDIDATE_SIDECAR_BYTES             1,256      NOT counted
CANDIDATE_INODES                        1      likely +1 inode if no hardlink; actual df recheck

SIMPLE_ARITHMETIC_SCENARIO:
current available + CANDIDATE_ALLOCATED_BYTES
= 226,111,488 + 68,005,888
= 294,117,376 bytes
= ~280.5 MiB

NO_ACTUAL_RECOVERY_CLAIM.
```

Only arithmetic, **not verified `df` result**; actual recovered bytes require explicit separate approval + post-clean `df`; not all `st_blocks` may return due extent/metadata/shared/system activity. Inode blocker currently absent, but **one inode potentially** recovered; not relevant to byte pressure. Candidate ~65 MiB **doesn't reach target `1–2 GB`, doesn't prove Worktree + build safety**, even if later approved. **No Worktree reconsidered now.**

## 6. Files protected + no-change verification

- Four agents: `.opencode/agents/frostbound-project-manager.md`, `.opencode/agents/frostbound-lead-programmer.md`, `.opencode/agents/frostbound-godot-qa-tester.md`, `.opencode/agents/frostbound-code-reviewer-optimizer.md`.
- Source repo baseline `a0c4e6e`, branch `feature/world-10km2`, no tracked source changes; `git diff --check` **PASS**; only `.opencode/`, plus **this new untracked report** in `git status`, not source.
- `docs/DISK_CLEANUP_APPROVAL_REPORT.md`, created new; **no existing file overwritten**; no other repo file created/modified/deleted.
- Git `.git`, `.godot`, `android/build`, `exports`, source backups, release + `/data/workspace`, `docs/RUST_EVIDENCE`, `docs/V54_EVIDENCE`, screenshots + checksums + test evidence unchanged.
- OpenCode config + provider + MCP + model + keys + `.config`, `.ssh`, `.opencode`, `.local`, `.cargo`, `.gradle`, `.cache`, `.npm`, `/tmp`, `/data/swapfile`, `/tmp/opencode-v2`, Sandyakala unchanged.
- No `git clean`, `git gc`, `git prune`, `git reset`, `git checkout`, `git stash`, `git merge`, `git push`, `cargo clean`, `cargo cache prune`, `gradle clean`, `rm`, `rmdir`, `shred`, `mv`, `rename`, `chmod`, `chown`, `truncate`, cache prune, auto-stash, build, benchmark.
- No secret read or printed. No `.body` content dumped; only zip member names + safe package metadata + checksums.
- **No files were cleaned. No bytes have been reported as actually freed.**

## 7. Currently blocked + next candidate

- `/data` available ~215.64 MiB; target `1–2 GB+` not met; `df -h` ~99%; inodes sufficient.
- No `SAFE`, no `Frostbound-World-Improvement`, no source implementation, no build, no `Worktree`.
- `CONDITIONAL` candidate awaiting **explicit approval of full path + measured size + conditions + final verification**.
- Next approval message, if accepted, must name only `/data/home/.cache/pip/http-v2/4/d/2/3/3/4d2337f1fe54bba747833137f440633d69873953fc9ce65e22c898bd.body`, measured `67,998,765` apparent / `68,005,888` allocated bytes, SHA-256 `4749aa8d7c46c0c194373e97d0dba0b8cee66cd1c4fcea84a91ac37d46f79dc1`, `CONDITIONAL`, remove `.body` only.
- **If insufficient proof or disk remains insufficient, stop.**

**STOP. Waiting for explicit per-path approval; no cleanup.**
