// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_t9_replacingOccurrences_options_range(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    let whole = NSRange(location: 0, length: 4)
    r.record("caseInsensitive", ns("aAbA").replacingOccurrences(of: "a", with: "x", options: .caseInsensitive, range: whole))
    r.record("backwards_overlap", ns("aaa").replacingOccurrences(of: "aa", with: "b", options: .backwards, range: NSRange(location: 0, length: 3)))
    r.record("anchored", ns("aaab").replacingOccurrences(of: "a", with: "x", options: .anchored, range: whole))
    r.record("anchored_backwards", ns("baaa").replacingOccurrences(of: "a", with: "x", options: [.anchored, .backwards], range: whole))
    r.record("partial_range", ns("a-a-a").replacingOccurrences(of: "a", with: "x", options: [], range: NSRange(location: 1, length: 3)))
    r.record("crossing_end", ns("abab").replacingOccurrences(of: "ab", with: "x", options: [], range: NSRange(location: 0, length: 3)))
    r.record("empty_range", ns("aaaa").replacingOccurrences(of: "a", with: "x", options: [], range: NSRange(location: 2, length: 0)))
    r.record("literal_spellings", [u16(ns("caf\u{E9}").replacingOccurrences(of: "e\u{301}", with: "E", options: .literal, range: whole)), u16(ns("caf\u{E9}").replacingOccurrences(of: "e\u{301}", with: "E", options: [], range: whole))])
}
