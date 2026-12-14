// SPDX-License-Identifier: Apache-2.0

// Nashi's Combine (PROMPT.md §9.1, M3). Every public symbol arrives with its area, after its
// entry in api-docs/Combine.json (PROMPT.md §7.5).

@_cdecl("_NashiBundleMetadata_Combine")
@usableFromInline
func nashiCombineBundleMetadata() -> UnsafePointer<UInt8> {
    let metadata: StaticString = "Combine\ncom.apple.combine"
    return metadata.utf8Start
}
