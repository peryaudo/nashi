// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_t3_capitalized_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    r.record("plain", [ns("big red dog").capitalized, ns("BIG rED DOG").capitalized])
    r.record("separators", [ns("ab\tcd").capitalized, ns("ab\ncd").capitalized, ns("ab  cd").capitalized])
    r.record("punctuation", [ns("x-ray-gun").capitalized, ns("don't stop").capitalized])
    r.record("digits", [ns("2nd place").capitalized, ns("x9yz").capitalized])
    r.record("dz", u16(ns("\u{1C9}ubljana").capitalized))
    r.record("sharp_s", u16(ns("\u{DF}\u{DF}").capitalized))
    r.record("no_break_space", u16(ns("xy\u{A0}zw").capitalized))
    r.record("empty", ns("").capitalized)
}
