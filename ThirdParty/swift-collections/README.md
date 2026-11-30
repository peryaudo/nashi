# swift-collections in Nashi

Apple's swift-collections at the release `VERSION` names, the one swift-foundation of the pinned
Swift release builds against (`toolchain/PINS.json`), placed here on 2026-11-30 (ADR-0041). The
license is `LICENSE.txt`, Apache 2.0 with the Runtime Library Exception.

Taken, unchanged: `LICENSE.txt`, and of `Sources/DequeModule`, `Sources/OrderedCollections`,
`Sources/RopeModule` and `Sources/InternalCollectionsUtilities` every Swift source the
`CMakeLists.txt` of the directory names, at its path. These are the sources of upstream's build
with `COLLECTIONS_FOUNDATION_TOOLCHAIN_MODULE`: the one module `_FoundationCollections`, which
only `FoundationEssentials` may import. `Sources/ObjCRuntime/build-frameworks` builds it for
`<arch>-nashi-linux-gnu` from every `*.swift` file below `Sources/`.

Not taken: the other modules, the templates the listed sources were generated from, the CMake
and SwiftPM files, documentation, tests, benchmarks.
