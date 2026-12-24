<!-- SPDX-License-Identifier: Apache-2.0 -->
# `nashi run` runs an app that is up to date

This is Nashi's own command and no Apple behavior: PROMPT.md §8.1 as ADR-0331 reads it.

## What `run` does

On a project path `run` takes the executable published last. It builds first, in that build's
configuration (debug when there is none), when there is no executable, no record of its inputs, or
an input is not as recorded. A build that fails, whatever stops it, prints its errors, ends with
exit code 3 and starts no session. An installed app ID runs as it is. When nothing changed, `run`
starts the app and no other program.

## The record

`.build/nashi/<configuration>/<Name>.inputs.json`, beside the published bundle, under the lock of
the publication. The bundle is renamed into place only after the earlier record is removed, and the
new record follows, so a bundle never stands beside another build's record. It is written and read
by `nashi` alone; `Tests/NashiBuildTests/test_run_up_to_date.py` holds it.

`{"version": 1, "inputs": [[kind, key, state], ...]}`, each pair of kind and key once. Each state is
taken before the build reads the input, so an edit made during a build is a change. A record of
another version is out of date. One that is not of this shape, or not a regular file, stops `run`
with a diagnostic and exit code 1.

| `kind` | `key` | state |
|---|---|---|
| `path` | a path | null when nothing is there; a file's mode, size, modification and status-change times and inode; of a directory the state of every entry below it whose name does not begin with a dot; of a symbolic link its target and that target's state |
| `all` | a path | as `path`, with the hidden entries |
| `program` | a command name or path | the file it resolves to and that file's state |
| `descriptions` | the app's directory | the names of its `.xcodeproj`, `project.yml` and `Package*.swift` |
| `environment` | a variable's name | the SHA-256 of its value, or null |

A file is compared by its status and not its contents: rewriting it with the same bytes builds again.

## Inputs

- The Nashi built against: the `nashi` script, `.build/nashi-target/flags.json`, every module,
  library, resource and plugin directory the flags name, `swiftc` and `clang` of the flags, `swift`
  and `plutil` of `PATH`, and the three font directories that every build stages of `ThirdParty/`.
- A SwiftPM package: the manifests, the executable targets' directories (the default ones when the
  manifest names none), the declared resources and `Info.plist`.
- A project: the project file, or the description with its includes and configuration files and the
  environment variables they name; the source paths and synchronized groups as whole directories;
  every source, resource and copied file; the `Info.plist` the build reads; local packages and pinned
  checkouts as whole directories, and `apps/PINS.json` for a pinned one.
- A resource that is a folder counts its hidden files, since the build copies them.

## Not probed

No oracle recording applies. Not inputs: environment variables a `Package.swift` or the compiler
reads by itself, system libraries the app links, and files a manifest reads outside its package.

## Launch time when nothing changed

`nashi run` to its return on an up-to-date app, a `project.yml` project with a local package,
2026-12-24, 51 launches each of `main` (9c29dd89f5) and this command, alternating, on a 32-core
x86_64 machine under load (load average 70 to 84), so the minimum says more than the median:

| App | `main` median, min | with the check: median, min |
|---|---|---|
| 1 source | 197 ms, 114 ms | 219 ms, 138 ms |
| 301 sources and 20 MiB of resources | 410 ms, 156 ms | 429 ms, 175 ms |

The check adds about 20 ms, nearly all of it for the target's modules and libraries, and does not
read the project's files.
