// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_t9_replacingOccurrences_options_range_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    let whole = NSRange(location: 0, length: 4)
    r.record("caseInsensitive", ns("bBaB").replacingOccurrences(of: "B", with: "y", options: .caseInsensitive, range: whole))
    r.record("backwards_overlap", ns("ccccc").replacingOccurrences(of: "cc", with: "d", options: .backwards, range: NSRange(location: 0, length: 5)))
    r.record("anchored", ns("zzzy").replacingOccurrences(of: "z", with: "w", options: .anchored, range: whole))
    r.record("anchored_backwards", ns("yzzz").replacingOccurrences(of: "z", with: "w", options: [.anchored, .backwards], range: whole))
    r.record("partial_range", ns("b.b.b.b").replacingOccurrences(of: "b", with: "c", options: [], range: NSRange(location: 2, length: 4)))
    r.record("crossing_end", ns("xyzxyz").replacingOccurrences(of: "xyz", with: "_", options: [], range: NSRange(location: 0, length: 5)))
    r.record("empty_range", ns("bbbb").replacingOccurrences(of: "b", with: "c", options: [], range: NSRange(location: 0, length: 0)))
    r.record("literal_spellings", [u16(ns("ni\u{F1}o").replacingOccurrences(of: "n\u{303}", with: "E", options: .literal, range: whole)), u16(ns("ni\u{F1}o").replacingOccurrences(of: "n\u{303}", with: "E", options: [], range: whole))])
}
