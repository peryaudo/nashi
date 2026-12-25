// SPDX-License-Identifier: Apache-2.0

internal import NashiPublicSuffixes

// Apart from SymbolSizeRule.swift, which is also compiled with the sizes alone.
extension SymbolRecordings {
    /// Whether any recording answers the name with an image: the sizes, then the names asked about
    /// (ADR-0332); nil where none knows it.
    static func answered(_ name: String) -> Bool? {
        if let sized = recorded(name) { return sized }
        if namesWithImage.contains(name[...]) { return true }
        return namesWithoutImage.contains(name[...]) || isSuffixAsked(name) ? false : nil
    }

    /// Whether `name` is an entry of ThirdParty/effective-tld-names that UIKit/SymbolNames asked about:
    /// one of runs of a to z and digits joined by periods. The other entries were not asked.
    private static func isSuffixAsked(_ name: String) -> Bool {
        let shaped = name.unicodeScalars.split(separator: ".", omittingEmptySubsequences: false).allSatisfy {
            !$0.isEmpty && $0.allSatisfy { ("a"..."z").contains($0) || ("0"..."9").contains($0) }
        }
        return shaped && suffixes.contains(name)
    }

    private static let suffixes = Set(nashiPublicSuffixes)

    private static let namesWithImage = Set(nashiSymbolNamesWithImage.split(separator: "\n"))
    private static let namesWithoutImage = Set(nashiSymbolNamesWithoutImage.split(separator: "\n"))
}
