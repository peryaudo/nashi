# NOTES_FOR_HUMAN.md

Reports for the human. No reply is awaited. Only what is still live is kept; history is in git and `DECISIONS.md`.

## Pending with you

- **Rotating the R2 token.**
- **Whether an aarch64 machine judges the project again** (hardware). aarch64 stays in the tree, but since the move to the x86_64 host no machine judges it; the last `main` recorded on aarch64 is `6f5098f4` of the old history (ADR-0060). Nothing waits for it.

## Environment

- **Installed on the Linux host:** the official Swift 6.4.3 from swift.org under `~/.local/toolchains` (signature verified), and the Ubuntu packages `make clang lld cmake ninja-build pkg-config nodejs fonts-morisawa-bizud-gothic libedit-dev systemtap-sdt-dev zip icu-devtools python3-setuptools python3-six swig` plus Swift's library prerequisites. No emulator. `~/.nashi.env` loads `~/.config/nashi/env`. apport is off. Nothing was installed or changed on the Mac.
- **Pinned environment (ADR-0003):** Xcode 26.3 (17C529), iOS 26.2 (23C54), iPhone 17. The Mac's Xcode ships Swift 6.2.4 while Linux uses 6.4.3; probe source stays within Swift 6.2.
- **Test fonts (ADR-0004):** BIZ UDGothic Regular/Bold, OFL 1.1, 9 MB in git.
- **Screenshots are uploaded on your instruction.** The R2 token gets HTTP 403 on the bucket's lifecycle configuration, so the 30-day rule is not verified from here; `tools/r2 put` uploads on your word. If the bucket has no such rule, screenshots will not expire.
- **The enforcement hook is a guard, not a sandbox.** Known ways around it are closed and tested (ADR-0008), but a shell-text hook cannot stop a determined agent. `make check` at landing and review are the second line.

## Points for legal or clean-room review (before publication, M15)

- **objc4's LLVM headers (ADR-0024).** Six `runtime/llvm-*.h` files inside `ThirdParty/objc4/` are LLVM's, five under the University of Illinois/NCSA license, which is not on the allowlist of §2.2; they were kept as part of Apple's official objc4 (§2.2 item 8), inside the isolated directory. If that is not acceptable, the port replaces them.
- **`libobjc.so.A` links dynamically to the system's libstdc++ and libgcc_s** (GPL-3.0 with the GCC Runtime Library Exception), as the Swift runtime itself does; read as toolchain dependencies under §2.2 item 8 and noted in the objc4 row of `THIRD_PARTY_NOTICES.md`.
- **Headers of the `ObjectiveC` module (ADR-0032).** The Apache-2.0 headers under `Sources/ObjCRuntime/include/objc/` were rewritten from the documentation. A reviewer still holds that three constructs rest on objc4 (APSL): the two `#define` lines of `OBJC_EXTERN`, the five values of `objc_AssociationPolicy`, and the two fields of `objc_super`. They were read as interface facts that have one form. The other way is to install those declarations from a header inside `ThirdParty/objc4/`.
- **`Published` (ADR-0026)** declares two public members no developer.apple.com page lists (an unavailable `wrappedValue` and the underscored `static subscript(_enclosingInstance:wrapped:storage:)`); both are what the open-source Swift compiler requires and were taken from Apple's official OSS.
- **Algorithms adapted from swift-corelibs-foundation (ADR-0052).** `NSString` (comparison, clusters, case mapping, hash) and `NSNumber` adapt functions of its CoreFoundation (Apache-2.0 with the Swift exception) into Nashi's files, with records in `THIRD_PARTY_NOTICES.md` and `NOTICE`.
- **xnu sources were read once (ADR-0048).** An NSError implementer read xnu's `libsyscall/mach/error_codes.c` and `mach_error_string.c` (APSL 2.0) to learn which Mach systems have text tables. None of their text is on `main`; those facts are taken from goldens only.
- **Crash logs (ADR-0035).** A memo once named a source file of Apple's Combine read from the simulator's crash log; the sentence was cut and such text is forbidden in memos. Say so if you read §2.1 item 3 otherwise.

## Decisions you may want to reverse

- **Baseline areas (ADR-0018).** An area whose probes are still answered by the official toolchain's Foundation lands its memo, probes and goldens with its failures recorded as failures (never in `PASSING.txt`) and owed by the item that implements it. To hold such areas back instead, remove the `baseline` items from `BACKLOG.md`.
- **A public golden displaces a holdout golden of the same id (ADR-0053).** The opposite direction stays refused and no agent removes a golden. The daemon does the same when the agreed outcome comes from its cache.
- **Hash-seed pin and one retraction (ADR-0056).** The probe host runs with `SWIFT_DETERMINISTIC_HASHING=1`; under the pin one listed holdout probe of `Foundation/NSDictionary` failed every run and its line was retracted by the comparator. This reads §2.3 item 4 in a new way.

## Open observations

- **The x86_64 port of the Objective-C runtime reached `main` on your order without a judge's verdict** (ADR-0060, ADR-0062); it is never reverted. One check failed once in a full run on its tree: `NotificationTests.testSendersEqualityConversionsRemovalAndThreads` ("a post loads the sender outside the lock"). Whether that is only timing or a real load under the center's lock on some path is not decided.
- **Block class names are placeholders.** No documentation page gives them; they are to be observed on the simulator (`Foundation/BlockClasses`).
- **"Output blocked by content filtering policy".** Agents about to write tables of system error texts (NSError, the Cocoa error codes) were stopped by this API error twice; the work went on when resumed. It may recur on other text tables.
