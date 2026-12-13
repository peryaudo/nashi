// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_regex_turkic_dotted_i_marks_word_boundary(_ r: Recorder) {
    // UTF-16: I 3, U+0307 4, U+0323 5, x 6, space 7, İ 8, U+0323 9, U+0301 10, x 11, - 12.
    let base = "zz-I\u{307}\u{323}x \u{130}\u{323}\u{301}x-"
    let slice = base.dropFirst(2)
    func at(_ n: Int) -> String.Index { base.utf16.index(base.startIndex, offsetBy: n) }
    func off(_ range: Range<String.Index>?) -> [Int]? {
        guard let range else { return nil }
        return [range.lowerBound.utf16Offset(in: base), range.upperBound.utf16Offset(in: base)]
    }
    let locales: [(String, Locale)] = [
        ("tr_TR", Locale(identifier: "tr_TR")),
        ("az_AZ", Locale(identifier: "az_AZ")),
        ("en_US", Locale(identifier: "en_US")),
    ]
    // name, pattern, range start, range end
    var cases: [(String, String, Int, Int)] = []
    // The range starts on the base, on the first mark or on the second mark.
    for lower in [3, 4, 5] {
        cases += [
            ("boundaryDotBelow", "\\b\u{323}", lower, 7),
            ("nonBoundaryDotBelow", "\\B\u{323}", lower, 7),
            ("dotBelowBoundary", "\u{323}\\b", lower, 7),
            ("dotBelowNonBoundary", "\u{323}\\B", lower, 7),
            ("boundaryMarks", "\\b\u{307}\u{323}", lower, 7),
            ("nonBoundaryMarks", "\\B\u{307}\u{323}", lower, 7),
            ("marksBoundary", "\u{307}\u{323}\\b", lower, 7),
            ("marksNonBoundary", "\u{307}\u{323}\\B", lower, 7),
            ("boundaryLetter", "\\bX", lower, 7),
            ("nonBoundaryLetter", "\\BX", lower, 7),
        ]
    }
    for lower in [8, 9, 10] {
        cases += [
            ("boundaryAcute", "\\b\u{301}", lower, 12),
            ("nonBoundaryAcute", "\\B\u{301}", lower, 12),
            ("acuteBoundary", "\u{301}\\b", lower, 12),
            ("acuteNonBoundary", "\u{301}\\B", lower, 12),
            ("boundaryMarks", "\\b\u{323}\u{301}", lower, 12),
            ("nonBoundaryMarks", "\\B\u{323}\u{301}", lower, 12),
            ("marksBoundary", "\u{323}\u{301}\\b", lower, 12),
            ("marksNonBoundary", "\u{323}\u{301}\\B", lower, 12),
            ("boundaryLetter", "\\bX", lower, 12),
            ("nonBoundaryLetter", "\\BX", lower, 12),
        ]
    }
    // The dotted I itself, spelled both ways, with each kind of boundary.
    cases += [
        ("boundarySmallI", "\\bi", 3, 7),
        ("smallIBoundary", "i\\b", 3, 7),
        ("smallINonBoundary", "i\\B", 3, 7),
        ("boundaryDottedI", "\\b\u{130}", 3, 7),
        ("dottedINonBoundary", "\u{130}\\B", 3, 7),
        ("precomposedBoundarySmallI", "\\bi", 8, 12),
        ("precomposedSmallINonBoundary", "i\\B", 8, 12),
        ("precomposedBoundaryDottedI", "\\b\u{130}", 8, 12),
        ("precomposedDottedINonBoundary", "\u{130}\\B", 8, 12),
    ]
    for (localeName, locale) in locales {
        for (name, pattern, lower, upper) in cases {
            let found = slice.range(
                of: pattern, options: [.regularExpression, .caseInsensitive],
                range: at(lower)..<at(upper), locale: locale)
            r.record("\(localeName) from\(lower) \(name)", off(found))
        }
    }
}
