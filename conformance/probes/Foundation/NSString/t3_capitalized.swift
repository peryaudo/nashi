// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_t3_capitalized(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    r.record("plain", [ns("hello world").capitalized, ns("HELLO WORLD").capitalized])
    r.record("separators", [ns("one\ttwo").capitalized, ns("one\ntwo").capitalized, ns("one   two").capitalized])
    r.record("punctuation", [ns("hello-world").capitalized, ns("o'neil").capitalized])
    r.record("digits", [ns("3d view").capitalized, ns("a1b").capitalized])
    r.record("dz", u16(ns("\u{1C6}ungla").capitalized))
    r.record("sharp_s", u16(ns("\u{DF}a").capitalized))
    r.record("no_break_space", u16(ns("ab\u{A0}cd").capitalized))
    r.record("empty", ns("").capitalized)
}
