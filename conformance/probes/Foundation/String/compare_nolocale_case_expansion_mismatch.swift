// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_nolocale_case_expansion_mismatch(_ r: Recorder) {
    func c(_ a: String, _ b: String, _ o: String.CompareOptions) -> Int {
        a.compare(b, options: o, range: nil, locale: nil).rawValue
    }
    r.record("sTvsSharpAB", c("sT", "\u{DF}", .caseInsensitive))
    r.record("sTvsSharpBA", c("\u{DF}", "sT", .caseInsensitive))
    r.record("ssvsSharpAB", c("SS", "\u{DF}", .caseInsensitive))
    r.record("ssvsSharpBA", c("\u{DF}", "SS", .caseInsensitive))
    r.record("ligvsFFIAB", c("FFI", "\u{FB03}", .caseInsensitive))
    r.record("ligvsFFOBA", c("\u{FB03}", "FFO", .caseInsensitive))
}
